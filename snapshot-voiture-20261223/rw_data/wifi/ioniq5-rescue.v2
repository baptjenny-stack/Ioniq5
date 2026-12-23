#!/bin/sh
# ioniq5-rescue.sh v2 — script de secours embarqué sur clé USB
# Voiture : Ioniq 5 (Gen5W). Exécuté par le crochet rescue-usb au boot
# (rescue-usb.service -> rescue-usb-check.sh), UNIQUEMENT si la clé porte
# IONIQ5-RESCUE/marker. Timeout côté service (TimeoutStartSec=150) : ce
# script ne peut jamais bloquer le boot.
#
# CHANGEMENT v2 (leçon du test du 23/12) : le rapport s'écrit D'ABORD dans
# /rw_data/wifi/rescue-rapports/ — indestructible — car le remède 3
# (redémarrage du daemon) DÉMONTE la clé (c'est le daemon qui la monte pour
# ses dumps de logs). Le rapport est ensuite copié sur la clé en fin de
# script, au mieux : montage vivant = copie ; montage parti = il attend le
# prochain cycle. Rien n'est jamais perdu.
#
# Remèdes (leçons des 21-22/12) :
#   1. bit exec perdu sur wifi_daemon / dropbear -> chmod +x
#   2. configs wifi corrompues -> restauration de la vitrine connue-bonne
#   3. stack figé -> redémarrage propre wifi-daemon + rescue-http
#   4. diagnostic complet -> /rw_data (toujours) + clé (au mieux)
set -u

WIFI=/rw_data/wifi
CLE=$(dirname "$0")
RAPDIR=$WIFI/rescue-rapports
mkdir -p "$RAPDIR" 2>/dev/null
LOG="$RAPDIR/rescue-$(date +%Y%m%d-%H%M%S).txt"

{
echo "================================================="
echo " RESCUE USB IONIQ5 - $(date)"
echo " clé : $CLE"
echo "================================================="
echo

echo "--- ETAT AVANT ---"
echo "interfaces :"
ip -4 -o addr show 2>/dev/null
echo "daemon wifi : $(pidof wifi_daemon 2>/dev/null || echo ABSENT)"
systemctl is-active wifi-daemon rescue-http 2>/dev/null
echo

echo "--- REMEDE 1 : bits exec ---"
if [ -f "$WIFI/wifi_daemon" ] && [ ! -x "$WIFI/wifi_daemon" ]; then
    chmod +x "$WIFI/wifi_daemon"
    echo "bit exec RESTAURE sur wifi_daemon (remède incident 22/12 matin)"
else
    echo "wifi_daemon : bit exec OK"
fi
if [ -f "$WIFI/bin/dropbear" ] && [ ! -x "$WIFI/bin/dropbearmulti" ]; then
    chmod +x "$WIFI/bin/dropbearmulti"
    echo "bit exec RESTAURE sur dropbearmulti"
else
    echo "dropbear : bit exec OK"
fi
echo

echo "--- REMEDE 2 : vitrine configs ---"
if [ -d "$CLE/configs-vitrine" ]; then
    STAMP=$(date +%Y%m%d)
    N=0
    for f in config.conf wpa_supplicant.conf ap.conf udhcpd.conf; do
        if [ -f "$CLE/configs-vitrine/$f" ] && [ -f "$WIFI/$f" ]; then
            if cmp -s "$CLE/configs-vitrine/$f" "$WIFI/$f"; then
                echo "identique : $f (rien à faire)"
            else
                cp -p "$WIFI/$f" "$WIFI/$f.avant-rescue-$STAMP" 2>/dev/null
                cp -p "$CLE/configs-vitrine/$f" "$WIFI/$f"
                echo "RESTAURE : $f (ancienne copie : $f.avant-rescue-$STAMP)"
                N=$((N + 1))
            fi
        else
            echo "absent (clé ou bord) : $f — ignoré"
        fi
    done
    echo "$N fichier(s) restauré(s)"
else
    echo "pas de configs-vitrine sur la clé — étape sautée"
fi
echo

echo "--- REMEDE 3 : redemarrage stack (dé monte la clé : normal) ---"
systemctl restart wifi-daemon 2>&1
systemctl restart rescue-http 2>&1
echo "attente 8 s du daemon…"
sleep 8
echo

echo "--- ETAT APRES ---"
echo "interfaces :"
ip -4 -o addr show 2>/dev/null
echo "daemon wifi : $(pidof wifi_daemon 2>/dev/null || echo ABSENT)"
echo "réponse daemon (8090) :"
printf 'GET /status HTTP/1.0\r\n\r\n' | socat -t 4 - TCP:127.0.0.1:8090 2>/dev/null | head -c 200
echo
echo

echo "--- REMEDE 4 : diagnostic (ecrit dans $RAPDIR) ---"
tail -n 200 "$WIFI/daemon.log" > "$RAPDIR/daemon-tail.txt" 2>/dev/null && echo "daemon-tail.txt"
tail -n 200 "$WIFI/rescue.log" > "$RAPDIR/rescue-tail.txt" 2>/dev/null && echo "rescue-tail.txt"
dmesg 2>/dev/null | tail -n 100 > "$RAPDIR/dmesg-tail.txt" && echo "dmesg-tail.txt"
systemctl --no-pager > "$RAPDIR/services.txt" 2>/dev/null && echo "services.txt"
echo

echo "================================================="
echo " FIN RESCUE - $(date)"
echo " Rapport indestructible : $LOG"
echo "================================================="
} > "$LOG" 2>&1

# Copie au mieux sur la clé (si son montage a survécu au remède 3)
NC=0
for f in "$RAPDIR"/*; do
    [ -f "$f" ] || continue
    if cp "$f" "$CLE/RAPPORT/" >/dev/null 2>&1; then NC=$((NC + 1)); fi
done
echo "($NC fichier(s) du rapport copiés sur la clé)" >> "$LOG" 2>/dev/null
echo "rescue terminé, rapport : $LOG"
