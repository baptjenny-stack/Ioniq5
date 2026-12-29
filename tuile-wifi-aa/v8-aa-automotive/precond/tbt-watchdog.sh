#!/bin/sh
# tbt-watchdog.sh - v2 : garde-fou du suivi TBT (chantier 2, fix "affichage figé")
# v4 (29/12) : 2 s -> 7 s (choix conducteur apres nuance flicker re-route ~2,5 s ; 7 s = effacement rapide + marge 2,8x)
# v3 (29/12, demande conducteur) : seuil de clear 20 s -> 2 s (effacement rapide du cluster apres deconnexion du telephone ; boucle 2 s -> 1 s pour tenir le delai. Nuance : les silences nav de re-route (~2,5 s) peuvent effacer puis relancer l affichage — readjustable par AA_TBT_WD_CLEAR_MS / AA_TBT_WD_S).
# v2 : seuil de clear 60 s -> 20 s (essai route 21/12 : déclenché pile à 60,4 s, jugé trop long
#      par le conducteur ; les silences nav réels max observés ~2,5 s (blips re-route), 20 s = marge 8x).
# Le bug : déconnexion AA sans fermer l'itinéraire -> session à moitié fermée : le record
# /tmp/.ndg_aa_nav.json reste actif=1 (heartbeat 1 Hz du shim aa_nav.so) mais msg_age_ms
# grandit sans fin -> le follower ne se considère jamais stale -> l'instruction reste figée.
# Le fix (boucle 2 s, zéro CAN émis par ce script) :
#   TBT armé ET follower vivant ET active=1 ET msg_age_ms > 60000
#     -> SIGTERM au follower : lui-même envoie le clear exempt (validé à bord 21/12 14:42,
#        "signal -> CLEAR" + séquence complète) puis meurt -> cluster nettoyé.
#   TBT armé ET follower mort ET active=1 ET msg_age_ms < 5000
#     -> follow.sh start (le guidage est revenu, on réarme tout seul).
# Les seuils : en conduite les NAV arrivent toutes les 1-2 s (logs), jamais de silence de
# 60 s ; l'hystérése 5 s/60 s évite tout va-et-vient.
MODDIR=$(cd "$(dirname "$0")" && pwd)
CONF=/tmp/.ndg_settings.conf
REC=/tmp/.ndg_aa_nav.json
FOLLOWPID=/tmp/.ndg_cantx.follow.pid
WDPID=/tmp/.ndg_tbt_watchdog.pid
STATUS=/tmp/.ndg_aa_tbt_status
LOG=/tmp/tbt_watchdog.log
TH_CLEAR=${AA_TBT_WD_CLEAR_MS:-7000}
TH_START=${AA_TBT_WD_START_MS:-5000}
INTERVAL=${AA_TBT_WD_S:-1}

log() { echo "$(date +%H:%M:%S) $*" >> "$LOG"; }

armed() { grep -q '^AA_CLUSTER_TBT=1' "$CONF" 2>/dev/null; }
fpid() {
  p=$(cat "$FOLLOWPID" 2>/dev/null)
  [ -n "$p" ] && [ -d "/proc/$p" ] && { echo "$p"; return 0; }
  return 1
}
jval() { grep -o "\"$1\":-\{0,1\}[0-9]*" "$REC" 2>/dev/null | head -n 1 | cut -d: -f2; }

op=$(cat "$WDPID" 2>/dev/null)
if [ -n "$op" ] && [ -d "/proc/$op" ]; then log "already running pid $op"; exit 0; fi
echo $$ > "$WDPID"
log "watchdog start pid $$ (clear si active=1 et msg_age>${TH_CLEAR}ms, relance si <${TH_START}ms, boucle ${INTERVAL}s)"

while :; do
  sleep "$INTERVAL"
  armed || continue
  act=$(jval active); age=$(jval msg_age_ms)
  p=$(fpid)
  if [ -n "$p" ]; then
    if [ "$act" = "1" ] && [ -n "$age" ] && [ "$age" -gt "$TH_CLEAR" ] 2>/dev/null; then
      log "session half-open (active=1, msg_age=${age}ms > ${TH_CLEAR}ms) -> SIGTERM follower pid $p (clear exempt)"
      echo "$(date +%H:%M:%S) watchdog: TBT figé (tél déconnecté) -> effacement auto" >> "$STATUS"
      kill -TERM "$p" 2>/dev/null
    fi
  else
    if [ "$act" = "1" ] && [ -n "$age" ] && [ "$age" -ge 0 ] && [ "$age" -lt "$TH_START" ] 2>/dev/null; then
      log "guidage frais de retour (active=1, msg_age=${age}ms < ${TH_START}ms) et follower mort -> follow.sh start"
      echo "$(date +%H:%M:%S) watchdog: guidage revenu -> relance TBT" >> "$STATUS"
      sh "$MODDIR/follow.sh" start >/dev/null 2>&1
    fi
  fi
done
