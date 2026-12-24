#!/bin/sh
# rescue-usb-check.sh — crochet boot (voiture). LECTEUR DE LA CLÉ DE SECOURS.
# Comportement : attend l'automont (max 40 s), cherche une clé portant
# IONIQ5-RESCUE/marker, exécute son script. Sans marqueur : sortie muette
# immédiate, boot strictement identique à l'ordinaire.
set -u
RULOG=/rw_data/wifi/rescue-usb.log

# --- NTP (24/12, GO user) : au boot, TimeManager pose l'heure = temps GPS
# + offset stocke (-1, marque invalide par son propre code) -> l'horloge
# redemarre fausse. Ce sous-shell attend l'internet (max 3 min) puis recale
# via ntpd (notre busybox SCOURGE a l'applet). Ne touche ni a TimeManager,
# ni a ses conteneurs .itz. Journal : /rw_data/wifi/ntp.log
BB=/rw_data/wifi/bin/busybox
(
    i=0
    while [ $i -lt 60 ]; do
        $BB ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1 && break
        sleep 3
        i=$((i + 1))
    done
    if $BB ntpd -q -p 162.159.200.123 -p fr.pool.ntp.org 2>/dev/null; then
        echo "$(date '+%F %T') NTP: horloge recallee" >> /rw_data/wifi/ntp.log
    else
        echo "$(date '+%F %T') NTP: echec (reseau ou serveur muet)" >> /rw_data/wifi/ntp.log
    fi
) &
D=""
i=0
while [ $i -lt 20 ]; do
    D=$(ls -d /media/usb/*/*/ 2>/dev/null | head -1)
    [ -z "$D" ] && D=$(ls -d /media/usb/*/ 2>/dev/null | head -1)
    [ -n "$D" ] && break
    sleep 2
    i=$((i + 1))
done
[ -z "$D" ] && exit 0
if [ ! -f "$D/IONIQ5-RESCUE/marker" ]; then
    exit 0
fi
if [ ! -f "$D/ioniq5-rescue.sh" ]; then
    echo "$(date '+%F %T')  clé marquée mais SANS script — rien à exécuter" >> "$RULOG" 2>/dev/null
    exit 0
fi
echo "$(date '+%F %T')  RESCUE USB : clé détectée, exécution du script…" >> "$RULOG" 2>/dev/null
sh "$D/ioniq5-rescue.sh" >> "$RULOG" 2>&1
echo "$(date '+%F %T')  RESCUE USB : terminé" >> "$RULOG" 2>/dev/null
