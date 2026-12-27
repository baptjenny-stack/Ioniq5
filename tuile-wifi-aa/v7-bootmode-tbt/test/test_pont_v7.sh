#!/bin/bash
# Banc de test PC (WSL) du daemon v7 (v5 + bootmode) navprio — scratch uniquement, rien a bord.
# Binaire A : NAV_SPAM_SECONDS=0 (sections 2-9, pas d'anti-spam).
# Binaire B : anti-spam par defaut 1 s (section 10).
set -u
T=/tmp/ndgtest
rm -rf "$T"; mkdir -p "$T/bin"
LOG=$T/aa_btn.log

fail=0
say(){ echo "  $*"; }
# convention : check <obtenu> <attendu> <libelle>
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }
nohas(){ if echo "$2" | grep -q "$1"; then say "ECHEC $3 (interdit present [$1])"; fail=1; else say "PASS $3"; fi; }

echo "== 1. compilation =="
SRC=/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio
DEFS=(-O2 -Wall -static -DAA_BTN_PORT=18092
      -DNDG_CONF="\"$T/settings.conf\"" -DNF_LIVE="\"$T/navfocus.json\""
      -DNF_FIFO="\"$T/cmd\"" -DNF_PERSIST="\"$T/persist.conf\""
      -DAA_BTN_LOG="\"$LOG\"" -DAA_ON_PATH="\"$T/nope.sh\""
      -DAA_OFF_PATH="\"$T/nope.sh\"" -DTBT_SCRIPT="\"$T/nope.sh\""
      -DAA_BRIDGE_PID="\"$T/bridge.pid\"" -DAA_RELAY_PID="\"$T/relay.pid\""
      -DBM_PERSIST="\"$T/bootmode.conf\"")
gcc "${DEFS[@]}" -DNAV_SPAM_SECONDS=0 -o "$T/daemon_v7" "$SRC/aa_btn_daemon_v7.c" 2> "$T/build_warn.log" || { echo "ECHEC compilation A"; cat "$T/build_warn.log"; exit 1; }
gcc "${DEFS[@]}" -o "$T/daemon_v7s" "$SRC/aa_btn_daemon_v7.c" 2>> "$T/build_warn.log" || { echo "ECHEC compilation B"; exit 1; }
say "compilations OK (statique $(stat -c%s "$T/daemon_v7") o, warnings totaux: $(wc -l < "$T/build_warn.log"))"
gcc -O2 -o "$T/bin/AppProjection" "$SRC/test/fake_helper.c" && say "faux helper compile"
: > "$T/bin/ndg_aa_native.so"

B="http://127.0.0.1:18092"
CU(){ timeout 8 curl -s "$@"; }
start(){ "$1" & DPID=$!; sleep 0.4; }
stop(){ kill -9 "$DPID" 2>/dev/null; wait "$DPID" 2>/dev/null; sleep 0.3; }

echo "== 2. etat vierge =="
start "$T/daemon_v7"
check "$(CU $B/health)" '{"ok":true}' "GET /health"
check "$(CU $B/navprio)" '{"ok":true,"set":0,"helper":false,"live":null}' "GET /navprio vierge"
stop

echo "== 3. POST valeur invalide =="
start "$T/daemon_v7"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/navprio?value=9")" "400" "POST value=9 -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/navprio?value=abc")" "400" "POST value=abc -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/navprio")" "400" "POST sans value -> 400"
check "$(CU $B/navprio)" '{"ok":true,"set":0,"helper":false,"live":null}' "etat toujours vierge"
stop

echo "== 4. POST value=1 (helper absent) =="
start "$T/daemon_v7"
R=$(CU -X POST "$B/navprio?value=1")
has '"set":1' "$R" "reponse set=1"
has '"applied":false' "$R" "applied=false (helper absent)"
has '"helper":false' "$R" "helper=false"
check "$(grep -c AA_NAV_FOCUS "$T/persist.conf")" "1" "persist ecrit"
check "$(grep AA_NAV_FOCUS "$T/settings.conf")" "AA_NAV_FOCUS=1" "conf assertee"
R=$(CU $B/navprio)
has '"set":1' "$R" "GET rend set=1"
has '"live":null' "$R" "live null"
stop

echo "== 5. auto-guerison (arm.sh reecrit le fichier en entier) =="
printf 'AA_CLUSTER_TBT=1\nTRY_UNTESTED=1\nAA_NAVI_MUTE=1\n' > "$T/settings.conf"
start "$T/daemon_v7"
CU "$B/navprio" > /dev/null
check "$(grep AA_NAV_FOCUS "$T/settings.conf")" "AA_NAV_FOCUS=1" "cle restauree apres effacement"
check "$(grep -c AA_CLUSTER_TBT "$T/settings.conf")" "1" "cles des autres preservees"
stop

echo "== 6. restitution au demarrage =="
rm -f "$T/settings.conf"
start "$T/daemon_v7"
check "$(grep AA_NAV_FOCUS "$T/settings.conf")" "AA_NAV_FOCUS=1" "conf recree au boot depuis persist"
has 'navprio restitue 1' "$(cat $LOG)" "log restitution"
stop

echo "== 7. helper charge + FIFO avec lecteur =="
printf 'AA_CLUSTER_TBT=1\n' > "$T/settings.conf"
mkfifo "$T/cmd"
cat "$T/cmd" >> "$T/fifo_read.log" &
RPID=$!
sleep 0.2
"$T/bin/AppProjection" &
HPID=$!
sleep 0.3
start "$T/daemon_v7"
R=$(CU $B/navprio)
has '"helper":true' "$R" "GET helper=true"
R=$(CU -X POST "$B/navprio?value=2")
has '"applied":true' "$R" "POST applied=true"
has '"set":2' "$R" "set=2"
sleep 0.4
check "$(grep -c 'navfocus 2' "$T/fifo_read.log")" "1" "navfocus 2 passe au FIFO"
check "$(grep -c 'navfocus owner' "$T/fifo_read.log")" "0" "pas de seed owner (bus absent sur PC)"

echo "== 8. FIFO sans lecteur =="
kill "$RPID" 2>/dev/null; sleep 0.2
R=$(CU -X POST "$B/navprio?value=3")
has '"applied":false' "$R" "applied=false, pas de blocage"
check "$(CU -o /dev/null -w '%{http_code}' $B/health)" "200" "daemon toujours vivant (pas de hang)"
has 'non ouvrable' "$(grep 'non ouvrable' $LOG)" "log FIFO refus"

echo "== 9. retour usine =="
R=$(CU -X POST "$B/navprio?value=0")
has '"set":0' "$R" "set=0"
check "$(grep AA_NAV_FOCUS "$T/settings.conf")" "AA_NAV_FOCUS=0" "conf mise a 0"
check "$(grep AA_NAV_FOCUS "$T/persist.conf")" "AA_NAV_FOCUS=0" "persist mise a 0"
kill "$HPID" 2>/dev/null
stop

echo "== 10. anti-spam (binaire B, defaut 1 s) =="
start "$T/daemon_v7s"
R1=$(CU -X POST "$B/navprio?value=1")
R2=$(CU -X POST "$B/navprio?value=2")
has '"already":true' "$R2" "2e POST < 1 s -> already"
stop

echo "== 11. v7 bootmode =="
rm -f "$T/bootmode.conf"
start "$T/daemon_v7"
check "$(CU $B/bootmode)" '{"ok":true,"mode":"ap"}' "GET bootmode vierge -> ap"
R=$(CU -X POST "$B/bootmode?value=client")
check "$R" '{"ok":true,"mode":"client"}' "POST value=client"
check "$(cat "$T/bootmode.conf")" "BOOTMODE=client" "persist ecrit"
check "$(CU $B/bootmode)" '{"ok":true,"mode":"client"}' "GET rend client"
R=$(CU -X POST "$B/bootmode?value=ap")
check "$R" '{"ok":true,"mode":"ap"}' "POST value=ap"
check "$(cat "$T/bootmode.conf")" "BOOTMODE=ap" "persist reecrite ap"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/bootmode?value=bidon")" "400" "POST value=bidon -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/bootmode")" "400" "POST sans value -> 400"
check "$(CU -o /dev/null -w '%{http_code}' -X POST "$B/navprio?value=1")" "200" "navprio intacte a cote"
stop
echo "== 12. bootmode persiste au redemarrage du pont =="
printf 'BOOTMODE=client\n' > "$T/bootmode.conf"
start "$T/daemon_v7"
R=$(CU $B/bootmode)
check "$R" '{"ok":true,"mode":"client"}' "apres restart : client relu du persist"
has "demarrage : bootmode=client (persiste)" "$(cat $LOG)" "log restitution bootmode"
stop

echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
