#!/bin/bash
# ap-config.sh — endpoint HTTP de la tuile wifi (port 8093, socket systemd).
# POST /ap/config?ssid=VALEUR   et/ou   psk=VALEUR   (URL-encodé)
#
# Change carplay_ssid / carplay_psk dans /rw_data/wifi/config.conf.
# PIÈGE du 21/12 : wifi_daemon garde sa config EN RAM et réécrit
# config.conf/ap.conf/status.json à chaque apply → il faut stop → sed →
# start (sinon l'ancienne valeur revient en quelques secondes).
# Si l'AP était actif, on le relance ensuite (POST /carplay/start au
# daemon 8090) pour régénérer ap.conf et diffuser le nouveau nom.
# L'annonce AA (/rw_data/aa/wifi_ap.conf) est mise à jour aussi ; elle
# sera reprise par la pile AA au prochain boot.
exec 2>>/rw_data/wifi/ap-config.log
CFG=/rw_data/wifi/config.conf
AA_AP=/rw_data/aa/wifi_ap.conf
LOCK=/rw_data/wifi/.apcfg.lock

log() { echo "$(date -u '+%F %T') $*" >&2; }

resp() {
    printf 'HTTP/1.0 %s\r\nContent-Type: application/json\r\nConnection: close\r\n\r\n%s' "$1" "$2"
}

# --- lecture de la requête (stdin = socket) -----------------------------
req=$(head -n 1 2>/dev/null)
while IFS= read -r h && [ -n "$h" ] && [ "$h" != $'\r' ]; do :; done

q="${req#*\?}"         # POST /ap/config?ssid=...&psk=... HTTP/1.1 -> ssid=...&psk=... HTTP/1.1
q="${q%%[ ]HTTP*}"
q="${q%%[[:space:]]*}"
log "req: $req"

# --- décodage URL (%XX et +) --------------------------------------------
udec() {
    local s="$1" out="" i=0 c h
    s="${s//+/ }"
    while [ "$i" -lt "${#s}" ]; do
        c="${s:$i:1}"
        if [ "$c" = "%" ]; then
            h="${s:$((i+1)):2}"
            if [ ${#h} -eq 2 ]; then
                out="$out$(printf "\\x$h")"
                i=$((i+3))
                continue
            fi
        fi
        out="$out$c"
        i=$((i+1))
    done
    printf '%s' "$out"
}

ssid=""; psk=""
OLDIFS=$IFS
IFS='&'
for kv in $q; do
    k="${kv%%=*}"
    v="${kv#*=}"
    case "$k" in
        ssid) [ -n "$v" ] && ssid=$(udec "$v") ;;
        psk)  [ -n "$v" ] && psk=$(udec "$v") ;;
    esac
done
IFS=$OLDIFS

# --- validation ----------------------------------------------------------
# Jeu de caractères prudent : alnum + ponctuation courante, pas de
# guillemets/backslash/contrôles (préserve le format config.conf et le sed).
re='^[A-Za-z0-9][A-Za-z0-9 ._,:@#%+=()/;-]*$'
if [ -z "$ssid" ] && [ -z "$psk" ]; then
    log "err: rien à changer"
    resp 400 '{"ok":false,"error":"ssid ou psk requis"}'
    exit 0
fi
if [ -n "$ssid" ]; then
    if [ ${#ssid} -gt 32 ] || ! [[ "$ssid" =~ $re ]]; then
        log "err: ssid invalide"
        resp 400 '{"ok":false,"error":"SSID invalide (1-32 car., alphanumerique)"}'
        exit 0
    fi
fi
if [ -n "$psk" ]; then
    if [ ${#psk} -lt 8 ] || [ ${#psk} -gt 63 ] || ! [[ "$psk" =~ $re ]]; then
        log "err: psk invalide"
        resp 400 '{"ok":false,"error":"PSK invalide (8-63 car., alphanumerique)"}'
        exit 0
    fi
fi

# --- verrou (requêtes simultanées de la tuile) ---------------------------
n=0
until mkdir "$LOCK" 2>/dev/null; do
    n=$((n+1))
    if [ "$n" -gt 20 ]; then
        log "err: occupé"
        resp 503 '{"ok":false,"error":"deja occupé"}'
        exit 0
    fi
    sleep 0.5
done
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

# --- état AP avant changement -------------------------------------------
ap_active=$(grep -o '"ap_active":[a-z]*' /rw_data/wifi/status.json 2>/dev/null \
            | head -1 | cut -d: -f2)

# --- échappement pour sed (délimiteur |) ---------------------------------
esc() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//&/\\&}"
    s="${s//|/\\|}"
    printf '%s' "$s"
}

log "apply: ssid='${ssid}' psk=$([ -n "$psk" ] && echo oui || echo non) ap_active=$ap_active"

# Filet de sauvetage : si ce script meurt entre stop et start (courant,
# kill), un timer systemd relance le daemon tout seul dans 90 s.
systemd-run --on-active=90 --unit=apcfg-rescue \
    /bin/sh -c 'systemctl is-active --quiet wifi-daemon || systemctl start wifi-daemon' \
    >/dev/null 2>&1 || true

systemctl stop wifi-daemon
sleep 2

if [ -n "$ssid" ]; then
    sed -i "s|^carplay_ssid=.*|carplay_ssid=$(esc "$ssid")|" "$CFG"
    [ -f "$AA_AP" ] && sed -i "s|^carplay_ssid=.*|carplay_ssid=$(esc "$ssid")|" "$AA_AP"
fi
if [ -n "$psk" ]; then
    if grep -q '^carplay_psk=' "$CFG"; then
        sed -i "s|^carplay_psk=.*|carplay_psk=$(esc "$psk")|" "$CFG"
    else
        printf 'carplay_psk=%s\n' "$psk" >> "$CFG"
    fi
fi

systemctl start wifi-daemon
systemctl stop apcfg-rescue.timer 2>/dev/null || true
sleep 3

# --- relance de l'AP si nécessaire ---------------------------------------
ap_restarted=false
if [ "$ap_active" = "true" ]; then
    if exec 3<>/dev/tcp/127.0.0.1/8090 2>/dev/null; then
        printf 'POST /carplay/start HTTP/1.0\r\n\r\n' >&3
        ( read -t 4 -r x <&3 ) 2>/dev/null
        exec 3<&- 3>&-
        ap_restarted=true
        log "relance AP demandée"
    fi
fi

sleep 1
newssid=$(grep '^carplay_ssid=' "$CFG" 2>/dev/null | cut -d= -f2-)
log "done: ssid=$newssid"
resp 200 "{\"ok\":true,\"ssid\":\"$newssid\",\"psk_set\":$([ -n "$psk" ] && echo true || echo false),\"ap_restarted\":$ap_restarted}"
