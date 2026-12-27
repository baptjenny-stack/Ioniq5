#!/bin/bash
# Banc de test PC (WSL) du module aa-navfocus arm.sh — scratch uniquement.
# Mocks : pidof et dbus-send (PATH), ndg_inject (BIN du bac a sable, il cree
# le FIFO et "mappe" en touchant un marqueur). Dans la copie de test, la
# couture nf_mapped consulte le marqueur au lieu de /proc/pid/maps (un mock
# ne peut pas mapper dans le vrai maps d'un processus).
set -u
T=/tmp/nftest
rm -rf "$T"; mkdir -p "$T/bin" "$T/mod" "$T/run_ndg" "$T/mockbin"
pkill -x sleeper 2>/dev/null
fail=0
say(){ echo "  $*"; }
ok(){ say "PASS $*"; }
ko(){ say "ECHEC $*"; fail=1; }
has(){ if echo "$2" | grep -q "$1"; then ok "$3"; else ko "$3 (manquant [$1])"; fi; }

SRC=/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio/aa-navfocus

sed -e "s|^MOD=.*|MOD=$T/mod|" \
    -e "s|^BIN=.*|BIN=$T/bin|" \
    -e "s|^CONF=.*|CONF=$T/settings.conf|" \
    -e "s|^PERSIST=.*|PERSIST=$T/persist.conf|" \
    -e "s|^CMD=.*|CMD=$T/run_ndg/cmd|" \
    -e "s|^L=.*|L=\$MOD/arm.log|" \
    -e "/^nf_mapped(){/c\\nf_mapped(){ [ -f \"/tmp/nftest/mapped_\$1\" ]; }" \
    "$SRC/arm.sh" > "$T/arm.test.sh"
chmod +x "$T/arm.test.sh"

cat > "$T/bin/ndg_inject" << 'EOF'
#!/bin/sh
echo "mock-inject: pid=$1 so=$2" >> /tmp/nftest/inject_calls.log
mkdir -p /tmp/nftest/run_ndg
[ -p /tmp/nftest/run_ndg/cmd ] || mkfifo /tmp/nftest/run_ndg/cmd
touch "/tmp/nftest/mapped_$1"
exit 0
EOF
chmod 755 "$T/bin/ndg_inject"
: > "$T/bin/ndg_aa_native.so"

cat > "$T/mockbin/pidof" << 'EOF'
#!/bin/sh
[ -f "/tmp/nftest/pids" ] || exit 0
awk -F'|' -v n="$1" '$1==n{print $2}' /tmp/nftest/pids
EOF
chmod 755 "$T/mockbin/pidof"

cat > "$T/mockbin/dbus-send" << 'EOF'
#!/bin/sh
echo "method return time=0 sender=:1.0 -> destination=:1.1"
echo "   int32 111"
EOF
chmod 755 "$T/mockbin/dbus-send"

# faux AppProjection : simple dormeur (le mapping est simule par le marqueur)
start_app(){ sleep 300 >/dev/null 2>&1 & echo $! > /tmp/nftest/ap.pid; }
set_pids(){ printf 'AppProjection|%s\n' "$1" > "$T/pids"; }
kill_arm(){ pkill -f 'arm\.test\.sh' 2>/dev/null; sleep 0.4; }
reader(){
    local i=0
    while [ ! -p "$T/run_ndg/cmd" ] && [ "$i" -lt 15 ]; do sleep 1; i=$((i+1)); done
    ( while :; do cat "$T/run_ndg/cmd" >> "$T/run_ndg/fifo_$1.log" 2>/dev/null; done & echo $! > "$T/reader.pid" )
}
killreader(){
    [ -f "$T/reader.pid" ] && { kill -9 "$(cat "$T/reader.pid")" 2>/dev/null; rm -f "$T/reader.pid"; }
    pkill -x cat 2>/dev/null
    sleep 0.3
}

run_arm(){ (cd "$T" && PATH="$T/mockbin:$PATH" timeout 20 sh "$T/arm.test.sh" >>"$T/stdout.log" 2>&1 &) ; }

echo "== A. AppProjection absent -> aucun appel ndg_inject =="
printf 'AppHomeScreen|999999\n' > "$T/pids"
rm -f "$T/inject_calls.log" "$T/mod/arm.log"
run_arm
sleep 6
if [ -f "$T/inject_calls.log" ]; then ko "inject pourtant appele"; else ok "aucun appel ndg_inject"; fi
kill_arm

echo "== B. present non mappe -> injection + apply choix persistant =="
rm -f "$T/inject_calls.log" "$T/mod/arm.log" "$T/run_ndg/"fifo_*.log
rm -f "$T/settings.conf"; echo "AA_NAV_FOCUS=2" > "$T/persist.conf"
start_app; set_pids "$(cat "$T/ap.pid")"
run_arm
sleep 3
reader b
sleep 8
has "helper mappe" "$(cat $T/mod/arm.log)" "helper mappe dans AppProjection"
has "essai 1" "$(cat $T/mod/arm.log)" "un essai d'injection"
[ -f "$T/inject_calls.log" ] && ok "ndg_inject appele" || ko "ndg_inject jamais appele"
has "navfocus 2" "$(cat $T/run_ndg/fifo_b.log 2>/dev/null)" "navfocus 2 passe au FIFO"
has "navfocus : 2 applique" "$(cat $T/mod/arm.log)" "log : 2 applique"
kill_arm
killreader

echo "== C. deja mappe -> aucun nouvel essai d'injection =="
rm -f "$T/inject_calls.log" "$T/mod/arm.log" "$T/run_ndg/fifo_c.log" "$T/persist.conf"
echo "AA_NAV_FOCUS=1" > "$T/settings.conf"
start_app; APC=$(cat "$T/ap.pid"); set_pids "$APC"
touch "$T/mapped_$APC"
killreader
reader c
run_arm
sleep 7
if [ -f "$T/inject_calls.log" ]; then ko "re-injecte alors que deja mappe"; else ok "pas de re-injection"; fi
has "navfocus 1" "$(cat $T/run_ndg/fifo_c.log 2>/dev/null)" "apply direct sans injection"
kill_arm

echo "== D. choix usine (0) -> rien a appliquer =="
rm -f "$T/mod/arm.log" "$T/persist.conf" "$T/run_ndg/fifo_d.log"
echo "AA_NAV_FOCUS=0" > "$T/settings.conf"
run_arm
sleep 7
has "choix usine, rien a appliquer" "$(cat $T/mod/arm.log)" "choix 0 -> aucun apply"
kill_arm

echo "== E. seed owner D-Bus (mock 111) puis navfocus 1 =="
rm -f "$T/mod/arm.log" "$T/run_ndg/fifo_e.log"; rm -f "$T/settings.conf"
echo "AA_NAV_FOCUS=1" > "$T/persist.conf"
start_app; APE=$(cat "$T/ap.pid"); set_pids "$APE"
touch "$T/mapped_$APE"
pkill -f "cat $T/run_ndg/cmd" 2>/dev/null; sleep 0.3
reader e
run_arm
sleep 8
has "navfocus : owner 111" "$(cat $T/mod/arm.log)" "seed owner=111"
has "navfocus : 1 applique" "$(cat $T/mod/arm.log)" "navfocus 1 applique"
has "navfocus owner 111" "$(cat $T/run_ndg/fifo_e.log 2>/dev/null)" "seed passe au FIFO"
kill_arm
killreader

echo "== F. AppProjection change de pid -> detection =="
rm -f "$T/mod/arm.log"
start_app; APF=$(cat "$T/ap.pid"); set_pids "$APF"
touch "$T/mapped_$APF"
run_arm
sleep 5
kill -9 "$APF" 2>/dev/null
start_app; APG=$(cat "$T/ap.pid"); set_pids "$APG"
sleep 8
has "a change de pid" "$(cat $T/mod/arm.log)" "changement de pid detecte"
kill_arm
kill -9 "$(cat "$T/ap.pid" 2>/dev/null)" 2>/dev/null

echo
if [ $fail -eq 0 ]; then echo "RESULTAT : TOUS PASS"; else echo "RESULTAT : ECHECS PRESENTS"; fi
exit $fail
