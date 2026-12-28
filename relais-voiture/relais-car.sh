#!/bin/sh
# relais-car.sh — tunnel sortant voiture -> PC fixe (tunnel inverse SSH)
# La voiture APPELLE (marche depuis la maison ET via 5G du telephone en route)
# Journal : /voicememo/relais/ (partition dediee, a cote de battmon)
#           rotation auto : 50 Ko x 2 generations max
# Timeout connexion : 25 s par defaut (reglable : echo N > /rw_data/aa/relais/dbtimeout)
LOGDIR=/voicememo/relais
LOG=$LOGDIR/relais.log
LOGMAX=51200
DBC=/rw_data/aa/relais/dbclient
KEY=/rw_data/aa/relais/car-relay-key.db
CFG=/rw_data/aa/relais
PC_LAN=192.168.1.49
PC_WAN=<IP-PUBLIQUE-BOX>
WAN_PORT=22222
CAR_SSHD=2222
PC_LISTEN=2200
KEEPALIVE='ping -n 100000000 127.0.0.1 > nul'
DB_TIMEOUT=25
[ -f "$CFG/dbtimeout" ] && DB_TIMEOUT=$(cat "$CFG/dbtimeout" 2>/dev/null | tr -dc '0-9')

log() {
  [ -d "$LOGDIR" ] || mkdir -p "$LOGDIR" 2>/dev/null
  SIZE=$(wc -c < "$LOG" 2>/dev/null | tr -d ' ')
  [ -n "$SIZE" ] && [ "$SIZE" -gt "$LOGMAX" ] && mv "$LOG" "$LOG.1" 2>/dev/null
  echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$LOG" 2>/dev/null
}

log "=== relais-car demarre (pid $$) ==="
while true; do
  for HOST in $PC_LAN $PC_WAN; do
    PORT=22
    [ "$HOST" = "$PC_WAN" ] && PORT=$WAN_PORT
    log "tentative tunnel $HOST:$PORT"
    DBG=$(wc -c < "$LOG" 2>/dev/null)
    $DBC -y -y -K 30 -i "$KEY" -R ${PC_LISTEN}:127.0.0.1:${CAR_SSHD} -p "$PORT" "cartunnel@$HOST" "$KEEPALIVE" >> "$LOG" 2>&1 &
    DBPID=$!
    N=0
    while [ "$N" -lt "$DB_TIMEOUT" ]; do
      sleep 5
      N=$((N+5))
      kill -0 "$DBPID" 2>/dev/null || break
      NOWC=$(wc -c < "$LOG" 2>/dev/null)
      [ -n "$NOWC" ] && [ "$NOWC" -gt "$DBG" ] && break
    done
    if kill -0 "$DBPID" 2>/dev/null; then
      NOWC=$(wc -c < "$LOG" 2>/dev/null)
      if [ -z "$NOWC" ] || [ "$NOWC" = "$DBG" ]; then
        log "timeout connexion $HOST apres ${DB_TIMEOUT}s - kill"
        kill "$DBPID" 2>/dev/null
      fi
    fi
    wait "$DBPID" 2>/dev/null
    RC=$?
    log "tunnel ferme rc=$RC (host $HOST)"
    sleep 5
  done
  sleep 55
done
