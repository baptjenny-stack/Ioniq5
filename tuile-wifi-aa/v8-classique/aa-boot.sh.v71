#!/bin/sh
# aa-boot.sh v7 — choix du mode wifi au demarrage, persistant.
# Lit /rw_data/aa/bootmode.conf (BOOTMODE=client|ap, ecrit par le pont v7 via
# la tuile). Defaut (fichier absent) = ap = comportement historique exact :
#   - marqueur /rw_data/aa/boot_aa absent -> inertie
#   - marqueur present -> aa-on.sh --boot (AP+AA au boot)
# BOOTMODE=client -> PAS d'AP+AA au boot : attendre le daemon wifi, lui
# demander le mode client (essais bornes et verifies), et si le daemon est
# mort ou le client impossible : filet = ap-up.sh (AP de secours 10.10.0.1,
# cle RESCUE-I5) pour que la voiture reste toujours joignable.
# Tout est journalise dans /rw_data/aa/boot.log.
set -u
AA=${AA_BOOT_DIR:-/rw_data/aa}
WIFI=${AA_WIFI_DIR:-/rw_data/wifi}
LOG=$AA/boot.log
BM_FILE=$AA/bootmode.conf
HTTP=$AA/bin/aa-http
APUP=$WIFI/ap-up.sh
DAEMON_WAIT=${AA_BOOT_DAEMON_WAIT:-45}   # cycles de 2 s d'attente du daemon
POLLS=${AA_BOOT_SETTLE_POLLS:-12}        # sondages de confirmation par essai
POLL_S=${AA_BOOT_POLL_S:-5}              # intervalle des sondages (12 x 5 s = 60 s)
log(){ echo "$(date -u 2>/dev/null) $*" >> "$LOG" 2>/dev/null; }

# 1. attendre /rw_data (au plus 60 s, comme v-)
i=0
while [ ! -d "$AA" ] && [ "$i" -lt 60 ]; do
    i=$((i + 1))
    sleep 1
done

# 2. exec-guard (panne 2026-12-22) : bit executable du wifi_daemon.
#    Inchange : court quel que soit le mode choisi.
chmod +x "$WIFI/wifi_daemon" 2>/dev/null

# 3. lire le choix persistant (defaut ap)
BM=ap
if [ -f "$BM_FILE" ] && grep -q "^BOOTMODE=client" "$BM_FILE" 2>/dev/null; then
    BM=client
fi
log "aa-boot v7 : bootmode=$BM (attente /rw_data ${i}s)"

# 4a. ap -> comportement historique exact (aucun changement)
if [ "$BM" != "client" ]; then
    if [ ! -f "$AA/boot_aa" ]; then
        log "no marker; inert"
        exit 0
    fi
    log "marker present; starting aa-on --boot"
    export AA_WATCHDOG_SECONDS=${AA_WATCHDOG_SECONDS:-0}
    exec "$AA/bin/aa-on.sh" --boot
fi

# 4b. client -> attendre le daemon puis lui demander le mode client
log "client : attente du daemon wifi (90 s max)"
i=0
while [ "$i" -lt "$DAEMON_WAIT" ]; do
    if "$HTTP" GET /status >/dev/null 2>&1; then
        break
    fi
    i=$((i + 1))
    sleep 2
done
if ! "$HTTP" GET /status >/dev/null 2>&1; then
    log "filet : daemon wifi absent apres 90 s -> AP de secours"
    if [ -x "$APUP" ]; then
        sh "$APUP" >> "$LOG" 2>&1
        log "filet : AP secours applique (10.10.0.1, cle RESCUE-I5)"
    else
        log "filet impossible : $APUP absent — voiture injoignable, provisionner l'USB RESCUE-I5"
    fi
    exit 1
fi

# 5. appliquer client : 3 essais bornes, chacun verifie PATIENTEMENT
#    (sondage toutes les POLL_S s pendant POLLS sondages = 60 s par essai ;
#    le daemon applique les demandes asynchronement — constate 27/12 10:43 :
#    apply ok 13 s apres le POST, un seul check a 12 s ratait 3 fois)
essai=1
while [ "$essai" -le 3 ]; do
    "$HTTP" POST "/mode?value=client" >> "$LOG" 2>&1
    i=0
    while [ "$i" -lt "$POLLS" ]; do
        sleep "$POLL_S"
        S=$("$HTTP" GET /status 2>/dev/null)
        if echo "$S" | grep -q '"mode":"client"' && echo "$S" | grep -q '"applying":false'; then
            log "client OK (essai $essai, sondage $((i + 1))) : la voiture rejoint la box au boot"
            exit 0
        fi
        i=$((i + 1))
    done
    log "essai $essai : client non confirme apres $POLLS sondages (status: $(echo "$S" | head -c 200))"
    essai=$((essai + 1))
done

# 6. client impossible -> filet AP de secours
log "client impossible apres 3 essais -> AP de secours (filet)"
if [ -x "$APUP" ]; then
    sh "$APUP" >> "$LOG" 2>&1
    log "filet : AP secours applique (10.10.0.1, cle RESCUE-I5)"
else
    log "filet impossible : $APUP absent — provisionner l'USB RESCUE-I5"
fi
exit 1
