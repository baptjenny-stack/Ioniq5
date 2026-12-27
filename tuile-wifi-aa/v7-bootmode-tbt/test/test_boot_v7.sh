#!/bin/bash
# Banc PC (WSL) aa-boot.sh v7.1 — scratch uniquement, rien a bord.
# Mocks : aa-http (etats), aa-on.sh, ap-up.sh ; dirs isolees ; delais raccourcis.
set -u
T=/tmp/boottest
rm -rf "$T"; mkdir -p "$T/aa/bin" "$T/wifi"
fail=0
say(){ echo "  $*"; }
check(){ if [ "$1" = "$2" ]; then say "PASS $3"; else say "ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then say "PASS $3"; else say "ECHEC $3 (manquant [$1])"; fail=1; fi; }
nohas(){ if echo "$2" | grep -q "$1"; then say "ECHEC $3 (interdit present [$1])"; fail=1; else say "PASS $3"; fi; }

SRC=/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio

# ---- mock aa-http : etat dans $TESTT/daemon_state ------------------------
# down  : GET /status -> echec (daemon absent)
# up    : client confirme des le 1er sondage apres POST
# slow  : applying=true aux 2 premiers sondages apres POST, confirme au 3e
#         (simule le daemon qui applique asynchronement — bug 27/12 10:43)
# never : carplay meme apres POST (client jamais confirme)
cat > "$T/aa/bin/aa-http" <<'EOF'
#!/bin/sh
STATE=$(cat "$TESTT/daemon_state" 2>/dev/null || echo down)
case "$1 $2" in
  "GET /status")
    [ "$STATE" = "down" ] && exit 1
    if [ "$STATE" = "never" ]; then
      echo '{"mode":"carplay","applying":false,"ip":""}'; exit 0
    fi
    if [ -s "$TESTT/posts.log" ]; then
      if [ "$STATE" = "slow" ]; then
        N=$(cat "$TESTT/polls" 2>/dev/null || echo 0)
        N=$((N + 1)); echo "$N" > "$TESTT/polls"
        if [ "$N" -ge 3 ]; then
          echo '{"mode":"client","applying":false,"ip":"192.168.1.228"}'; exit 0
        fi
        echo '{"mode":"client","applying":true,"ip":""}'; exit 0
      fi
      echo '{"mode":"client","applying":false,"ip":"192.168.1.228"}'; exit 0
    fi
    echo '{"mode":"carplay","applying":false,"ip":""}'; exit 0 ;;
  "POST /mode?value=client")
    echo "POST client ($STATE)" >> "$TESTT/posts.log"
    : > "$TESTT/polls"
    echo '{"ok":true}'; exit 0 ;;
  *) echo "bad request" >&2; exit 2 ;;
esac
EOF
cat > "$T/aa/bin/aa-on.sh" <<'EOF'
#!/bin/sh
echo "AA-ON-CALLED $*" >> "$TESTT/aon.log"
exit 0
EOF
cat > "$T/wifi/ap-up.sh" <<'EOF'
#!/bin/sh
echo "APUP-CALLED" >> "$TESTT/apup.log"
exit 0
EOF
chmod 755 "$T/aa/bin/aa-http" "$T/aa/bin/aa-on.sh" "$T/wifi/ap-up.sh"
touch "$T/wifi/wifi_daemon"; chmod -x "$T/wifi/wifi_daemon"

run_boot(){
  rm -f "$T/posts.log" "$T/aon.log" "$T/apup.log" "$T/polls"
  echo "$1" > "$T/daemon_state"
  if [ "$2" = "marker" ]; then touch "$T/aa/boot_aa"; else rm -f "$T/aa/boot_aa"; fi
  if [ -n "$3" ]; then printf 'BOOTMODE=%s\n' "$3" > "$T/aa/bootmode.conf"; else rm -f "$T/aa/bootmode.conf"; fi
  : > "$T/aa/boot.log"
  export TESTT="$T" AA_BOOT_DIR="$T/aa" AA_WIFI_DIR="$T/wifi"
  export AA_BOOT_DAEMON_WAIT="${4:-2}" AA_BOOT_SETTLE_POLLS="${5:-6}" AA_BOOT_POLL_S="1"
  sh "$SRC/aa-boot.v7.sh"
  echo $?
}

echo "== A. defaut (pas de bootmode), sans marqueur -> inertie =="
RC=$(run_boot down nomarker "")
check "$RC" "0" "exit 0"
has "no marker" "$(cat $T/aa/boot.log)" "log inertie"
check "$(ls $T/aon.log 2>/dev/null)" "" "aa-on jamais appele"
check "$(ls $T/apup.log 2>/dev/null)" "" "ap-up jamais appele"
check "$(ls $T/posts.log 2>/dev/null)" "" "aucun POST client"

echo "== B. defaut avec marqueur -> aa-on --boot (comportement historique) =="
RC=$(run_boot down marker "")
check "$RC" "0" "exit 0"
has "AA-ON-CALLED --boot" "$(cat $T/aon.log 2>/dev/null)" "aa-on --boot appele"
check "$(ls $T/apup.log 2>/dev/null)" "" "ap-up jamais appele"

echo "== C. bootmode=ap explicite sans marqueur -> inertie =="
RC=$(run_boot down nomarker ap)
check "$RC" "0" "exit 0"
has "no marker" "$(cat $T/aa/boot.log)" "log inertie"
check "$(ls $T/aon.log 2>/dev/null)" "" "aa-on jamais appele"

echo "== D. client, confirmation immediate -> OK au 1er sondage =="
RC=$(run_boot up nomarker client 2 6)
check "$RC" "0" "exit 0"
check "$(wc -l < "$T/posts.log" 2>/dev/null)" "1" "1 seul POST client"
has "client OK (essai 1, sondage 1)" "$(cat $T/aa/boot.log)" "client des le 1er sondage"
check "$(ls $T/apup.log 2>/dev/null)" "" "pas de filet"

echo "== E. client a confirmation lente (async daemon) -> OK au 3e sondage =="
RC=$(run_boot slow nomarker client 2 6)
check "$RC" "0" "exit 0"
check "$(wc -l < "$T/posts.log" 2>/dev/null)" "1" "1 seul POST (pas d'aveugle)"
has "client OK (essai 1, sondage 3)" "$(cat $T/aa/boot.log)" "confirme au 3e sondage (patience)"
check "$(ls $T/apup.log 2>/dev/null)" "" "pas de filet (patience paie)"

echo "== F. bootmode=client, daemon mort -> filet AP secours =="
RC=$(run_boot down nomarker client 2 6)
check "$RC" "1" "exit 1"
check "$(ls $T/posts.log 2>/dev/null)" "" "aucun POST (daemon absent)"
has "APUP-CALLED" "$(cat $T/apup.log 2>/dev/null)" "filet ap-up applique"
has "daemon wifi absent" "$(cat $T/aa/boot.log)" "log filet daemon absent"

echo "== G. client jamais confirme -> 3 essais patients puis filet =="
RC=$(run_boot never nomarker client 2 3)
check "$RC" "1" "exit 1"
check "$(wc -l < "$T/posts.log" 2>/dev/null)" "3" "3 essais bornes"
has "apres 3 sondages" "$(cat $T/aa/boot.log)" "chaque essai a sonde"
has "APUP-CALLED" "$(cat $T/apup.log 2>/dev/null)" "filet ap-up apres 3 echecs"
has "client impossible" "$(cat $T/aa/boot.log)" "log filet client impossible"

echo "== H. exec-guard : bit executable wifi_daemon restaure ="
check "$(ls -l "$T/wifi/wifi_daemon" | cut -c1-10)" "-rwxr-xr-x" "bit exec restaure par le run A"

echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
