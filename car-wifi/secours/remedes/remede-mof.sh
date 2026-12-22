#!/bin/sh
# REMEDE MOF — quarantaine du cache navigation + redemarrage MOFManager
# Maladie documentee : SCOURGE docs/bluelink/postmortem-2026-11-mof-cache.md
# Symptomes : Bluelink mort, trafic fige, QR vide, MOFManager ~5 threads, 0 files mqueue
# Remede valide sur la voiture : 2026-11-17 et 2026-12-22
Q=/rw_data/app_data/Mofgen2
D=$(date +%Y%m%d-%H%M%S)
echo "== REMEDE MOF $(date) =="
[ -d "$Q" ] || { echo "FATAL: $Q absent"; exit 1; }
echo "-- etat AVANT :"
PID=$(ps aux 2>/dev/null | grep MOFManager | grep -v grep | awk '{print $2}' | head -1)
echo "MOFManager PID=$PID threads=$(ls /proc/$PID/task 2>/dev/null | wc -l)"
echo "files mof: $(ls /dev/mqueue/ 2>/dev/null | grep -c mof)"
if [ -f "$Q/lastnavidata.dat" ]; then
    mv "$Q/lastnavidata.dat" "$Q/lastnavidata.dat.quarantaine-$D"
    echo "cache mis en quarantaine : lastnavidata.dat.quarantaine-$D"
else
    echo "pas de cache a mettre en quarantaine (deja fait ?)"
fi
systemctl restart mof
sleep 12
echo "-- etat APRES :"
PID2=$(ps aux 2>/dev/null | grep MOFManager | grep -v grep | awk '{print $2}' | head -1)
T=$(ls /proc/$PID2/task 2>/dev/null | wc -l)
N=$(ls /dev/mqueue/ 2>/dev/null | grep -c mof)
echo "MOFManager PID=$PID2 threads=$T"
echo "files mof: $N"
if [ "$T" -ge 10 ] && [ "$N" -ge 10 ]; then
    echo "VERDICT: MOF REDARRIVE (threads=$T, files=$N)"
    echo "  -> teste l'ecran : page Bluelink (QR + IMEI) et trafic"
    exit 0
fi
echo "VERDICT: MOF ENCORE FAIBLE (threads=$T, files=$N)"
echo "  -> reessaie, ou regarde /log_data/mof/mofgen2 (grep -a ParseException)"
exit 1
