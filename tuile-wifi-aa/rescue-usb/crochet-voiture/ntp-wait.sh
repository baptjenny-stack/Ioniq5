#!/bin/sh
# ntp-wait.sh — attend l'internet (max 3 min) puis recale l'horloge via ntpd.
# Lance par rescue-usb-check.sh via systemd-run (cgroup propre : survit a la
# sortie du service appelant — lecon du 24/12 : un enfant en arriere-plan d'un
# service oneshot est tue par le nettoyage cgroup systemd).
# Contexte : au boot, TimeManager pose l'heure = GPS + offset stocke (-1,
# marque invalide par son propre code) -> horloge fausse a chaque demarrage.
# Journal : /rw_data/wifi/ntp.log
set -u
BB=/rw_data/wifi/bin/busybox
LOG=/rw_data/wifi/ntp.log

i=0
while [ $i -lt 60 ]; do
    $BB ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1 && break
    sleep 3
    i=$((i + 1))
done

if $BB ntpd -q -p 162.159.200.123 -p fr.pool.ntp.org 2>/dev/null; then
    echo "$(date '+%F %T') NTP: horloge recallee" >> "$LOG"
else
    echo "$(date '+%F %T') NTP: echec (reseau ou serveur muet)" >> "$LOG"
fi
