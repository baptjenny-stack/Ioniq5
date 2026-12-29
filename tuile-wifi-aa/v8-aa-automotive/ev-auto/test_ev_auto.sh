#!/bin/bash
# Banc PC (WSL) ev-auto-arm.sh (garde EV AA automotive) — scratch uniquement, rien a bord.
# Fake AppProjection (vraie /proc, mmap argv[1]) ; le mock arm.sh simule l'injection
# en relancant le fake AVEC mmap du faux ev_aa_model.so + creation du FIFO.
# Mock feeder : ecrit son pid (pidfile) puis dort — la garde doit le relancer s'il meurt.
set -u
SCRATCH=${SCRATCH:-/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc}
GUARD="$SCRATCH/car-wifi/ev-auto/ev-auto-arm.sh"
FAKEC="$SCRATCH/car-wifi/navprio/aa-tbt-ready/test/fake_app2.c"
T=/tmp/evauto
rm -rf "$T"; mkdir -p "$T/mod" "$T/bin"
fail=0
say(){ echo "  $*"; }
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }
narms(){ grep -c "^ARM " "$T/calls.log" 2>/dev/null; }

gcc -O2 -o "$T/bin/AppProjection" "$FAKEC" || { echo "ECHEC compilation fake"; exit 1; }
: > "$T/bin/ev_aa_model.so"
say "faux AppProjection compile"

# ---- mock arm.sh : journalise + simule l'injection (fake mmap + FIFO) ----
cat > "$T/mod/arm.sh" << 'MOCK'
#!/bin/sh
echo "ARM $(date +%s.%N)" >> "$TESTT/calls.log"
if [ "${SIMARM:-yes}" != "no" ]; then
  pkill -f "$TESTT/bin/AppProjection" 2>/dev/null
  sleep 0.2
  "$TESTT/bin/AppProjection" "$TESTT/bin/ev_aa_model.so" &
  sleep 0.3
  [ -p "$TESTT/ev_aa_model.cmd" ] || mkfifo "$TESTT/ev_aa_model.cmd"
fi
exit 0
MOCK
chmod 755 "$T/mod/arm.sh"

# ---- mock feeder : pidfile puis dort ----
cat > "$T/mod/ev-soc-feed.sh" << 'MOCK'
#!/bin/sh
echo $$ > "$TESTT/soc-feed.pid"
echo "FEED $(date +%s.%N)" >> "$TESTT/calls.log"
sleep 300
MOCK
chmod 755 "$T/mod/ev-soc-feed.sh"

APPID=""
start_fake(){ [ -n "$APPID" ] && kill "$APPID" 2>/dev/null; sleep 0.2
  if [ "${1:-no}" = "armed" ]; then "$T/bin/AppProjection" "$T/bin/ev_aa_model.so" &
  else "$T/bin/AppProjection" & fi; APPID=$!; sleep 0.3; }
start_guard(){
  : > "$T/calls.log"; : > "$T/auto-arm.log"
  export TESTT="$T" EV_SOC_PID="$T/soc-feed.pid"
  export EV_AA_DIR="$T" EV_AUTO_DISABLED="$T/disabled" EV_AUTO_LOG="$T/auto-arm.log"
  export EV_AUTO_CYCLE=1 EV_AUTO_BACKOFF=2 EV_AUTO_INITIAL=0 EV_AUTO_ARMWAIT=3
  export EV_AUTO_ARM="$T/mod/arm.sh" EV_AUTO_FEED="$T/mod/ev-soc-feed.sh"
  export EV_AUTO_FIFO="$T/ev_aa_model.cmd" EV_AUTO_FEEDPID="$T/soc-feed.pid"
  sh "$GUARD" & GPID=$!
}

echo "== 1. sans AppProjection -> aucun armement =="
rm -f "$T/disabled"
start_guard; sleep 4
check "$(narms)" "0" "aucun appel sans AppProjection"

echo "== 2. AppProjection vivant non arme -> 1 armement + feeder =="
start_fake unarmed
sleep 6
check "$(narms)" "1" "exactement 1 armement"
has "ARME" "$(cat "$T/auto-arm.log")" "log ARME"
has "feeder lance" "$(cat "$T/auto-arm.log")" "log feeder lance"
FP=$(cat "$T/soc-feed.pid" 2>/dev/null); kill -0 "$FP" 2>/dev/null && say "PASS feeder vivant (pid $FP)" || { say "ECHEC feeder non vivant"; fail=1; }

echo "== 3. feeder tue, shim vivant -> relance feeder =="
OLDP=$FP; kill "$OLDP" 2>/dev/null; sleep 0.3
sleep 4
NEWP=$(cat "$T/soc-feed.pid" 2>/dev/null)
has "relance" "$(cat "$T/auto-arm.log")" "log relance feeder"
kill -0 "$NEWP" 2>/dev/null && say "PASS nouveau feeder vivant" || { say "ECHEC nouveau feeder mort"; fail=1; }

echo "== 4. AppProjection redemarre non arme -> re-armement =="
start_fake unarmed
sleep 6
check "$(narms)" "2" "2e armement apres restart"

echo "== 5. opt-out disabled -> garde en veille =="
touch "$T/disabled"; : > "$T/calls.log"; sleep 5
check "$(narms)" "0" "aucun armement avec opt-out"
has "opt-out present" "$(cat "$T/auto-arm.log")" "log veille"

echo "== 6. opt-out retire -> re-armement =="
rm -f "$T/disabled"
start_fake unarmed
sleep 6
check "$(narms)" "1" "armement apres reactivation"

kill "$GPID" 2>/dev/null; kill "$APPID" 2>/dev/null
pkill -f "$T/bin/AppProjection" 2>/dev/null
kill "$(cat "$T/soc-feed.pid" 2>/dev/null)" 2>/dev/null
echo; if [ $fail = 0 ]; then echo "BANC EV-GARDE : TOUT PASS"; else echo "BANC EV-GARDE : ECHECS PRESENTS"; fi
exit $fail
