#!/bin/bash
# Banc PC (WSL) ready.sh (TBT always-ready) — scratch uniquement, rien a bord.
# Fake AppProjection (vraie /proc, comm=AppProjection) ; le mock tbt-btn.sh
# simule l'injection en relancant le fake AVEC mmap d'un fichier aa_nav.so.
set -u
T=/tmp/tbtreddy
rm -rf "$T"; mkdir -p "$T/mod" "$T/bin"
TESTT=$T
fail=0
say(){ echo "  $*"; }
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }

SRC=/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio

gcc -O2 -o "$T/bin/AppProjection" "$SRC/aa-tbt-ready/test/fake_app2.c" || { echo "ECHEC compilation fake"; exit 1; }
: > "$T/bin/aa_nav.so"
say "faux AppProjection compile"

# ---- mock tbt-btn.sh : journalise ; si ARMOR!=no, simule l'injection -------
cat > "$T/mod/tbt-btn.sh" <<'EOF'
#!/bin/sh
echo "$(date +%s.%N) START $*" >> "$TESTT/tbtcalls.log"
if [ "${ARMOR:-yes}" != "no" ]; then
  # simule l'injection : tue TOUS les fakes existants puis relance AVEC le mmap
  pkill -f "$TESTT/bin/AppProjection" 2>/dev/null
  sleep 0.2
  "$TESTT/bin/AppProjection" "$TESTT/bin/aa_nav.so" &
  echo $! > "$TESTT/appid"
  sleep 0.3   # laisse le fake faire son mmap avant le retour du mock
fi
exit 0
EOF
chmod 755 "$T/mod/tbt-btn.sh"

APPID=""
start_fake(){           # $1 : avec mmap (armed) ou sans
  [ -n "$APPID" ] && kill "$APPID" 2>/dev/null
  if [ "${1:-no}" = "armed" ]; then
    "$T/bin/AppProjection" "$T/bin/aa_nav.so" &
  else
    "$T/bin/AppProjection" &
  fi
  APPID=$!
}
start_guard(){          # $1 : optin (fichier persistant tbt-auto) | nooptin
  : > "$T/mod/ready.log"
  rm -f "$T/tbtcalls.log"
  if [ "$1" = "optin" ]; then
    echo 1 > "$T/tbt-auto"
  else
    rm -f "$T/tbt-auto"
  fi
  export TESTT ARMOR APPID
  export AA_TBT_MODDIR="$T/mod" AA_TBT_AUTO="$T/tbt-auto"
  export AA_TBT_READY_INITIAL="${INIT:-1}" AA_TBT_READY_CYCLE="${CYCLE:-1}" AA_TBT_READY_BACKOFF="${BACKOFF:-2}"
  sh "$SRC/aa-tbt-ready/ready.sh" &
  GPID=$!
}

echo "== 1. AppProjection absent -> aucune action =="
start_guard optin
sleep 5
kill "$GPID" 2>/dev/null; wait "$GPID" 2>/dev/null
check "$(cat "$T/tbtcalls.log" 2>/dev/null)" "" "aucun appel sans AppProjection"

echo "== 2. AppProjection vivant non arme + opt-in -> 1 re-armement puis silence =="
APPID=""
start_fake unarmed
sleep 0.3
start_guard optin
sleep 6
kill "$GPID" 2>/dev/null; wait "$GPID" 2>/dev/null
kill "$(cat "$T/appid" 2>/dev/null)" 2>/dev/null; kill "$APPID" 2>/dev/null
N=$(grep -c " START" "$T/tbtcalls.log" 2>/dev/null || echo 0)
check "$N" "1" "exactement 1 re-armement"
has "re-arme OK" "$(cat "$T/mod/ready.log")" "log re-arme OK"

echo "== 3. opt-in absent (arret deliberé) -> jamais d'appel =="
rm -f "$T/tbtcalls.log"
APPID=""
start_fake unarmed
sleep 0.3
start_guard nooptin
sleep 6
kill "$GPID" 2>/dev/null; wait "$GPID" 2>/dev/null
kill "$APPID" 2>/dev/null
check "$(cat "$T/tbtcalls.log" 2>/dev/null)" "" "aucun appel sans opt-in"

echo "== 4. AppProjection redemarre (perte du helper) -> re-armement =="
APPID=""
start_fake unarmed
sleep 0.3
start_guard optin
sleep 6   # 1er re-armement, le fake est arme (mmap)
kill "$(cat "$T/appid" 2>/dev/null)" 2>/dev/null
start_fake unarmed   # simule le restart : nouveau pid, helper perdu
sleep 6
kill "$GPID" 2>/dev/null; wait "$GPID" 2>/dev/null
kill "$APPID" 2>/dev/null
N=$(grep -c " START" "$T/tbtcalls.log" 2>/dev/null || echo 0)
check "$N" "2" "2eme re-armement apres le restart"
has "re-arme OK" "$(cat "$T/mod/ready.log")" "re-arme OK au 2e tour"

echo "== 5. arme impossible (mock sans injection) -> appels espaces (backoff) =="
rm -f "$T/tbtcalls.log"
ARMOR=no
APPID=""
start_fake unarmed
sleep 0.3
start_guard optin
sleep 9
kill "$GPID" 2>/dev/null; wait "$GPID" 2>/dev/null
kill "$APPID" 2>/dev/null
ARMOR=yes
N=$(grep -c " START" "$T/tbtcalls.log" 2>/dev/null || echo 0)
[ "$N" -ge 2 ] && { say "PASS $N appels (persévérant mais borne par le backoff)"; } || { say "ECHEC seulement $N appels"; fail=1; }
has "toujours non arme" "$(cat "$T/mod/ready.log")" "log backoff"

echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
