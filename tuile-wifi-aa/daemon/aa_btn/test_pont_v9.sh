#!/bin/bash
# Banc de test PC (WSL) du daemon v9 (v8 + curseurs d'arrivee /arrival, sensor 26) — scratch uniquement, rien a bord.
# Binaire A : anti-spam desactive (EV_SPAM_SECONDS=0, NAV_SPAM_SECONDS=0, ARRIVAL_SPAM_SECONDS=0).
# Binaire B : anti-spam par defaut (5 s EV, 1 s nav, 1 s arrival).
# Sections 1-12 : regression v7 (navprio/bootmode) ; 13-17 : /ev v8 ; 18 anti-spam ; 19 regression ; 20-25 : /arrival v9.
set -u
T=/tmp/ndgtest9
rm -rf "$T"; mkdir -p "$T/bin"
LOG=$T/aa_btn.log
SCRATCH=${SCRATCH:-/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc}
SRC="$SCRATCH/ioniq5-github/tuile-wifi-aa/daemon/aa_btn"

fail=0
say(){ echo "  $*"; }
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }
nohas(){ if echo "$2" | grep -q "$1"; then say "ECHEC $3 (interdit present [$1])"; fail=1; else say "PASS $3"; fi; }

echo "== 1. compilation v9 =="
DEFS=(-O2 -Wall -Wextra -static -DAA_BTN_PORT=18092
      -DNDG_CONF="\"$T/settings.conf\"" -DNF_LIVE="\"$T/navfocus.json\""
      -DNF_FIFO="\"$T/cmd\"" -DNF_PERSIST="\"$T/persist.conf\""
      -DAA_BTN_LOG="\"$LOG\"" -DAA_ON_PATH="\"$T/nope.sh\""
      -DAA_OFF_PATH="\"$T/nope.sh\"" -DTBT_SCRIPT="\"$T/nope.sh\""
      -DAA_BRIDGE_PID="\"$T/bridge.pid\"" -DAA_RELAY_PID="\"$T/relay.pid\""
      -DBM_PERSIST="\"$T/bootmode.conf\""
      -DEV_DISABLED="\"$T/ev-disabled\"" -DEV_ARM="\"$T/ev-arm.sh\""
      -DEV_FEED_PID="\"$T/ev-feed.pid\""
      -DEV_FIFO="\"$T/ev-cmd\"" -DEV_ARRIVAL_CONF="\"$T/ev-arrival.conf\"")
gcc "${DEFS[@]}" -DNAV_SPAM_SECONDS=0 -DEV_SPAM_SECONDS=0 -DARRIVAL_SPAM_SECONDS=0 -o "$T/daemon_v9" "$SRC/aa_btn_daemon_v9.c" 2> "$T/build_warn.log" || { echo "ECHEC compilation A"; cat "$T/build_warn.log"; exit 1; }
gcc "${DEFS[@]}" -o "$T/daemon_v9s" "$SRC/aa_btn_daemon_v9.c" 2>> "$T/build_warn.log" || { echo "ECHEC compilation B"; exit 1; }
say "compilations OK (statique $(stat -c%s "$T/daemon_v9") o, warnings totaux: $(wc -l < "$T/build_warn.log"))"
check "$(wc -l < "$T/build_warn.log")" "0" "0 warning"
gcc -O2 -o "$T/bin/AppProjection" "$SCRATCH/car-wifi/navprio/aa-tbt-ready/test/fake_app2.c" && say "faux AppProjection compile"
: > "$T/bin/ev_aa_model.so"
: > "$T/bin/ndg_aa_native.so"

B="http://127.0.0.1:18092"
CU(){ timeout 8 curl -s "$@"; }
start(){ "$1" & DPID=$!; sleep 0.4; }
stop(){ kill -9 "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null; sleep 0.3; }
start_fake(){ if [ "${1:-no}" = "armed" ]; then "$T/bin/AppProjection" "$T/bin/ev_aa_model.so" & else "$T/bin/AppProjection" & fi; FP=$!; sleep 0.3; }
kill_fake(){ kill "$FP" 2>/dev/null; sleep 0.2; }

echo "== 2. etat vierge =="
start "$T/daemon_v9"
check "$(CU $B/health)" '{"ok":true}' "GET /health"
check "$(CU $B/navprio)" '{"ok":true,"set":0,"helper":false,"live":null}' "GET /navprio vierge"
check "$(CU $B/bootmode)" '{"ok":true,"mode":"ap"}' "GET /bootmode vierge -> ap"
stop

echo "== 13. GET /ev vierge (v9 : + arrival 0/0) =="
start "$T/daemon_v9"
check "$(CU $B/ev)" '{"ok":true,"ev":"off","armed":false,"disabled":false,"feeder":false,"arrival":{"charger":0,"dest":0}}' "GET /ev vierge -> off + arrival 0/0"
stop

echo "== 14. POST /ev/on sans arm.sh -> 500 =="
start "$T/daemon_v9"
check "$(CU -o /dev/null -w '%{http_code}' -X POST $B/ev/on)" "500" "on sans arm.sh -> 500"
has 'arm.sh absent' "$(cat $LOG)" "log absent"
stop

echo "== 15. POST /ev/on avec mock arm.sh =="
cat > "$T/ev-arm.sh" << 'MOCK'
#!/bin/sh
echo "EVCALL REVERT=${EV_AA_REVERT:-0} cap=$EV_AA_CAPACITY_WH" >> "$TESTT_EV/evcalls.log"
exit 0
MOCK
chmod 755 "$T/ev-arm.sh"
export TESTT_EV="$T"
rm -f "$T/evcalls.log"
start "$T/daemon_v9"
R=$(CU -X POST $B/ev/on)
check "$(CU -o /dev/null -w '%{http_code}' -X POST $B/ev/on)" "202" "202 Accepted"
sleep 0.5
[ -e "$T/ev-disabled" ] && { say "ECHEC disabled aurait du etre retire"; fail=1; } || say "PASS opt-out retire"
has "^EVCALL REVERT=0 cap=72600" "$(cat "$T/evcalls.log")" "arm.sh appele avec capacity"
stop

echo "== 16. GET /ev arme + feeder vivant/perime =="
start_fake armed
start "$T/daemon_v9"
echo $$ > "$T/ev-feed.pid"
check "$(CU $B/ev)" '{"ok":true,"ev":"armed","armed":true,"disabled":false,"feeder":true,"arrival":{"charger":0,"dest":0}}' "armed + feeder vivant + arrival 0/0"
echo 999999 > "$T/ev-feed.pid"
R=$(CU $B/ev)
has '"feeder":false' "$R" "feeder perime -> false"
has '"armed":true' "$R" "toujours arme"
kill_fake
R=$(CU $B/ev)
has '"ev":"off"' "$R" "fake tue -> off"
stop

echo "== 17. POST /ev/off : opt-out + kill feeder + revert =="
start_fake armed
sleep 300 & KPID=$!
echo "$KPID" > "$T/ev-feed.pid"
start "$T/daemon_v9"
R=$(CU -X POST $B/ev/off)
has '"ev":"off"' "$R" "reponse ev=off"
sleep 0.5
[ -e "$T/ev-disabled" ] && say "PASS opt-out pose" || { say "ECHEC opt-out non pose"; fail=1; }
kill -0 "$KPID" 2>/dev/null && { say "ECHEC feeder non tue"; fail=1; } || say "PASS feeder tue via pidfile"
has "^EVCALL REVERT=1" "$(cat "$T/evcalls.log")" "revert appele (NDG_REVERT=1)"
check "$(CU $B/ev)" '{"ok":true,"ev":"disabled","armed":true,"disabled":true,"feeder":false,"arrival":{"charger":0,"dest":0}}' "GET -> disabled (opt-out seul)"
stop

echo "== 18. anti-spam POST /ev (binaire B, defaut 5 s) =="
rm -f "$T/ev-disabled"
start "$T/daemon_v9s"
CU -X POST $B/ev/on > /dev/null
R2=$(CU -X POST $B/ev/off)
has '"already":true' "$R2" "2e POST < 5 s -> already"
stop

echo "== 19. regression navprio/bootmode sur v9 =="
printf 'AA_NAV_FOCUS=1\n' > "$T/settings.conf"
start "$T/daemon_v9"
R=$(CU $B/navprio)
has '"set":1' "$R" "navprio lit persist"
R=$(CU -X POST "$B/bootmode?value=client")
check "$R" '{"ok":true,"mode":"client"}' "bootmode client"
check "$(cat "$T/bootmode.conf")" "BOOTMODE=client" "bootmode persiste"
check "$(CU -o /dev/null -w "%{http_code}" $B/tbt)" "200" "tbt sans script -> reponse (pas de hang)"
stop

echo "== 20. GET /ev inclut arrival vierge (0/0) =="
rm -f "$T/ev-arrival.conf"
start "$T/daemon_v9"
R=$(CU $B/ev)
has '"arrival":{"charger":0,"dest":0}' "$R" "arrival 0/0 quand non regle"
stop

echo "== 21. POST /arrival?value=20x60 =="
start "$T/daemon_v9"
R=$(CU -X POST "$B/arrival?value=20x60")
has '"charger":20,"dest":60' "$R" "POST 20x60 -> reponse"
check "$(cat "$T/ev-arrival.conf")" "20 60" "arrival.conf persiste"
has 'FIFO .* absent (shim non arme)' "$(cat $LOG)" "FIFO absent -> applied false (log)"
R=$(CU $B/ev)
has '"arrival":{"charger":20,"dest":60}' "$R" "GET /ev -> 20/60"
stop

echo "== 22. POST /arrival valeurs invalides -> 400 =="
start "$T/daemon_v9"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/arrival?value=999x60")" "400" "999 -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/arrival?value=20")" "400" "sans dest -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/arrival?value=axb")" "400" "non numerique -> 400"
stop

echo "== 23. POST /arrival?value=0x0 -> efface =="
start "$T/daemon_v9"
R=$(CU -X POST "$B/arrival?value=0x0")
has '"charger":0,"dest":0' "$R" "0x0 reponse"
[ -e "$T/ev-arrival.conf" ] && { say "ECHEC arrival.conf aurait du etre efface"; fail=1; } || say "PASS arrival.conf efface"
R=$(CU $B/ev)
has '"arrival":{"charger":0,"dest":0}' "$R" "GET /ev -> 0/0"
stop

echo "== 24. POST /arrival avec FIFO et lecteur -> applique =="
start "$T/daemon_v9"
mkfifo "$T/ev-cmd"
(cat "$T/ev-cmd" > "$T/ev-cmd.out") & RD=$!
R=$(CU -X POST "$B/arrival?value=20x60")
has '"applied":true' "$R" "applied true (lecteur present)"
stop
kill $RD 2>/dev/null
sleep 0.3
check "$(cat "$T/ev-cmd.out")" "arrival 20 60" "FIFO contient arrival 20 60"
rm -f "$T/ev-cmd" "$T/ev-cmd.out"

echo "== 25. anti-spam arrival (binaire B, defaut 1 s) =="
start "$T/daemon_v9s"
mkfifo "$T/ev-cmd"
(cat "$T/ev-cmd" > /dev/null) & RD=$!
CU -X POST "$B/arrival?value=20x60" > /dev/null
R2=$(CU -X POST "$B/arrival?value=25x65")
has '"already":true' "$R2" "2e POST < 1 s -> already"
stop
kill $RD 2>/dev/null
rm -f "$T/ev-cmd"

echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
