#!/bin/sh
# REMEDE EXECBIT — retablit le bit d'executable du daemon wifi
# Symptomes : wifi mort au boot, wlan0 absente, wpa mort, "Permission denied" en boucle,
# aa-boot FAILED. Cause connue : cp sans -p ecrete le bit (umask 0077 des sessions).
# Le chmod de garde dans aa-boot.sh fait deja ce travail a chaque boot ; ce script
# sert si la garde elle-meme est contrompue ou pour reparer sans reboot.
F=/rw_data/wifi/wifi_daemon
echo "== REMEDE EXECBIT $(date) =="
[ -f "$F" ] || { echo "FATAL: $F absent"; exit 1; }
echo "-- AVANT : $(ls -la $F)"
chmod 711 "$F"
echo "-- APRES : $(ls -la $F)"
systemctl restart wifi-daemon 2>/dev/null
sleep 5
A=$(systemctl is-active wifi-daemon 2>/dev/null)
echo "wifi-daemon: $A"
if [ "$A" = "active" ]; then
    echo "VERDICT: daemon relance. Teste l'ecran (tuile WiFi) : AP puis client."
    exit 0
fi
echo "VERDICT: daemon inactif — regarde /rw_data/wifi/daemon.log (sauvegarde-le AVANT tout restart !)"
exit 1
