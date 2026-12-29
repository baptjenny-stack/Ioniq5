#!/bin/bash
# Banc de test PC (WSL) du feeder v2.1 (sensor 26 : cible d'arrivee persistante).
# Le feeder logue chaque ecriture FIFO reussie : la preuve = son log.
# IMPORTANT : un lecteur du FIFO reste ouvert pendant tout le banc (sinon le feeder
# se bloque sur l'open d'ecriture du FIFO — a bord le shim lit en continu, ce cas
# n'existe pas ; le banc reproduit donc exactement la situation reelle : lecteur present).
set -u
T=/tmp/feedertest9
rm -rf "$T"; mkdir -p "$T/bin"
SCRATCH=${SCRATCH:-/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc}
FEEDER="$SCRATCH/car-wifi/sensor26/ev-soc-feed-v21.sh"

fail=0
say(){ echo "  $*"; }
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }
nohas(){ if echo "$2" | grep -q "$1"; then say "ECHEC $3 (interdit present [$1])"; fail=1; else say "PASS $3"; fi; }

gcc -O2 -o "$T/bin/AppProjection" "$SCRATCH/car-wifi/navprio/aa-tbt-ready/test/fake_app2.c" || { echo "ECHEC compilation fake"; exit 1; }
: > "$T/bin/ev_aa_model.so"

CMD=$T/cmd
CONF=$T/arrival.conf
LOG=$T/feed.log
rm -f "$CMD"; mkfifo "$CMD"

FP="" ; FDP=""
wait_log(){ local p="$1" n=0; while [ $n -lt 50 ]; do grep -q "$p" "$LOG" 2>/dev/null && return 0; sleep 5; n=$((n+5)); done; return 1; }

# lecteur permanent en boucle de re-ouverture (equivaut au cmd_loop du shim a bord :
# un cat meurt a l'EOF quand tous les ecrivains ferment — le shim, lui, re-ouvre le FIFO)
( while :; do cat "$CMD" >> "$T/fifo.out"; sleep 0.2; done ) & RD=$!

echo "== F1. arrival appliquee au demarrage du feeder =="
"$T/bin/AppProjection" "$T/bin/ev_aa_model.so" & FP=$!
sleep 0.3
printf '20 60\n' > "$CONF"
start_feeder(){
  EV_AA_CMD="$CMD" EV_ARRIVAL_CONF="$CONF" EV_SOC_LOG="$LOG" EV_SOC_PID="$T/feed.pid" \
    setsid sh "$FEEDER" < /dev/null > /dev/null 2>&1 &
  FDP=$!
}
start_feeder
sleep 1
wait_log 'arrival 20 60' && say "PASS log arrival 20 60" || { say "ECHEC log arrival 20 60 (50 s)"; fail=1; }

echo "== F2. pas de re-ecriture a l'identique (2 cycles complets) =="
N0=$(grep -c 'arrival 20 60' "$LOG")
sleep 30
N1=$(grep -c 'arrival 20 60' "$LOG")
check "$N1" "$N0" "arrival 20 60 non re-ecrite en 30 s"

echo "== F3. changement de cible -> re-ecrit =="
printf '15 70\n' > "$CONF"
wait_log 'arrival 15 70' && say "PASS log arrival 15 70 apres changement" || { say "ECHEC log arrival 15 70 (50 s)"; fail=1; }

echo "== F4. conf effacee -> plus aucune nouvelle arrival =="
rm -f "$CONF"
N2=$(grep -c '^..:..:.. arrival' "$LOG")
sleep 35
N3=$(grep -c '^..:..:.. arrival' "$LOG")
check "$N3" "$N2" "aucune arrival nouvelle apres effacement (35 s)"

echo "== F5. le feeder tourne toujours (pas de blocage/mort) =="
if [ -n "$FDP" ] && kill -0 "$FDP" 2>/dev/null; then say "PASS feeder vivant"; else say "ECHEC feeder mort"; fail=1; fi
nohas 'FIFO parti - stop\|shim non charge - stop' "$LOG" "le feeder jamais sorti sur erreur"

stop_all(){ kill "$FDP" 2>/dev/null; kill "$RD" 2>/dev/null; kill "$FP" 2>/dev/null; sleep 0.3; }
stop_all
echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
