#!/bin/sh
# tap virtuel evdev protocol-A — format reel du siw_touch_input releve le 27/12 :
#   TRACKING_ID=0, X, Y, PRESSURE, SYN_MT_REPORT, SYN_REPORT ... release TRACKING_ID=-1
# usage : tap2.sh X Y [duree_s]
set -u
DEV=/dev/input/event1
X=${1:-0}
Y=${2:-0}
D=${3:-0.15}

oct(){ printf '%03o' "$1"; }
ev(){
  v=$3
  [ "$v" -lt 0 ] && v=$((v + 4294967296))
  t1=$(($1 & 255)); t2=$((($1 / 256) % 256))
  c1=$(($2 & 255)); c2=$((($2 / 256) % 256))
  v1=$(($v & 255)); v2=$((($v / 256) % 256)); v3=$((($v / 65536) % 256)); v4=$((($v / 16777216) % 256))
  printf "\\$(oct $t1)\\$(oct $t2)\\$(oct $c1)\\$(oct $c2)\\$(oct $v1)\\$(oct $v2)\\$(oct $v3)\\$(oct $v4)"
}

# contact (protocole A : pas de SLOT, SYN_MT_REPORT avant SYN_REPORT)
{ ev 3 57 0; ev 3 53 "$X"; ev 3 54 "$Y"; ev 3 58 8; ev 0 2 0; ev 0 0 0; } > "$DEV"
sleep "$D" 2>/dev/null || true
# lever : TRACKING_ID = -1
{ ev 3 57 -1; ev 0 2 0; ev 0 0 0; } > "$DEV"
echo "tap A $X,$Y envoye"
