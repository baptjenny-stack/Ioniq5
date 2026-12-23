#!/bin/sh
# rescue-usb-check.sh — crochet boot (voiture). LECTEUR DE LA CLÉ DE SECOURS.
# Comportement : attend l'automont (max 40 s), cherche une clé portant
# IONIQ5-RESCUE/marker, exécute son script. Sans marqueur : sortie muette
# immédiate, boot strictement identique à l'ordinaire.
set -u
RULOG=/rw_data/wifi/rescue-usb.log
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
