#!/bin/sh
# rescue-usb-check.sh — crochet boot (voiture). LECTEUR DE LA CLÉ DE SECOURS.
# Comportement : attend l'automont (max 40 s), cherche une clé portant
# IONIQ5-RESCUE/marker, exécute son script. Sans marqueur : sortie muette
# immédiate, boot strictement identique à l'ordinaire.
set -u
RULOG=/rw_data/wifi/rescue-usb.log

# --- NTP (24/12) : au boot, TimeManager pose l'heure = temps GPS + offset
# stocke (-1, invalide selon son propre code) -> horloge fausse a chaque
# demarrage. V1 (24/12 matin) : sous-shell en arriere-plan TUÉ par le
# nettoyage cgroup systemd a la sortie du service. V2 : delegation DETACHEE
# via systemd-run (cgroup propre, survit a la sortie) — lecon wifi1b.
# Journal : /rw_data/wifi/ntp.log
systemd-run --unit=ntp-rescue-oneshot /bin/sh /rw_data/wifi/rescue/ntp-wait.sh >/dev/null 2>&1 || \
    (setsid /bin/sh /rw_data/wifi/rescue/ntp-wait.sh >/dev/null 2>&1 &)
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
