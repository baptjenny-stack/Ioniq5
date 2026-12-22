#!/bin/sh
# ============================================================================
# rescue.cgi — Terminal de secours local (onglet « Secours », tuile WiFi)
# Écouteur busybox httpd 127.0.0.1:8094 — LOOPBACK UNIQUEMENT.
# Idée d'origine : user. Spec : spec-terminal-secours.md
#
# Endpoints (params dans la query string) :
#   GET  ?op=status              -> JSON état + adresses + dernier verdict
#   GET  ?op=logtail             -> 60 dernières lignes de rescue.log
#   GET  ?op=history             -> 10 dernières commandes (JSON)
#   POST ?op=preset&name=X       -> exécute le préréglage X (verdict calculé)
#   POST ?op=exec&cmd=...        -> commande libre, timeout 10 s, sortie ~8 Ko
#   POST ?op=stop                -> interrompt l'action en cours (photo conservée)
#
# Verdicts : OK · <action> — <raison> | ÉCHEC · <action> — <raison>
# Photo auto avant toute action orange/rouge modifiant des fichiers.
# ============================================================================
set -u

RDIR=/rw_data/wifi/rescue
LOG=/rw_data/wifi/rescue.log
LOCK=$RDIR/lock
PIDF=$RDIR/action.pid
WIFI=/rw_data/wifi
UNITS_TAR=/rw_data/fastboot-backup/manual-tier2-20261221/units-orig.tar.gz
MD5_IPT=98ea9ddc104cc40a41c7673876d73776
MD5_MED=b792a4186b625beec41cf67a9630eb35
DAEMON=http://127.0.0.1:8090
APCFG=http://127.0.0.1:8093
BB=/rw_data/wifi/bin/busybox

# ---- slots personnalisés (programmables depuis la tuile) --------------------
# Stockage : 4 lignes, champs séparés par \037 (intypable au clavier) :
#   slotN <US> label <US> commande
# Exécution identique à la ligne libre : root, timeout 10 s, sortie 8 Ko.
CUSTOM=$RDIR/custom-presets.txt

ts() { date +%H:%M:%S; }

logline() { echo "$(ts)  $*" >> "$LOG"; }

# ---- HTTP helpers ----------------------------------------------------------
hdr_text() { printf 'Content-Type: text/plain; charset=utf-8\r\n\r\n'; }
hdr_json() { printf 'Content-Type: application/json; charset=utf-8\r\n\r\n'; }

urldecode() {
    printf '%b' "$(echo "$1" | sed 's/+/ /g; s/%/\\x/g')"
}

# ---- JSON du daemon 8090 ----------------------------------------------------
djson_str() {
    echo "$DAEMON_STATUS" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" \
        | head -1 | sed 's/.*:[[:space:]]*"//; s/"$//'
}
djson_bool() {
    echo "$DAEMON_STATUS" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\(true\|false\)" \
        | head -1 | grep -o 'true\|false'
}
djson_num() {
    echo "$DAEMON_STATUS" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*-\{0,1\}[0-9]*" \
        | head -1 | sed 's/.*:[[:space:]]*//'
}
fetch_daemon_status() {
    DAEMON_STATUS=$(printf 'GET /status HTTP/1.0\r\nHost: 127.0.0.1\r\n\r\n' \
        | socat -t 3 - TCP:127.0.0.1:8090 2>/dev/null \
        | sed '1,/^\r*$/d')
    [ -n "$DAEMON_STATUS" ] || DAEMON_STATUS="{}"
}
daemon_post() {  # $1 = chemin (ex: /client/connect)
    # Le sleep garde la connexion ouverte ~1 s : sans lui, socat ferme au EOF
    # et le daemon ignore la requête (bug constaté en test réel 21/12 ~19h37).
    { printf 'POST %s HTTP/1.0\r\nHost: 127.0.0.1\r\nContent-Length: 0\r\n\r\n' "$1"
      sleep 1
    } | socat -t 5 - TCP:127.0.0.1:8090 >/dev/null 2>&1
}
apcfg_post() {  # $1 = chemin (ex: /ap/config?ssid=X)
    { printf 'POST %s HTTP/1.0\r\nHost: 127.0.0.1\r\nContent-Length: 0\r\n\r\n' "$1"
      sleep 1
    } | socat -t 15 - TCP:127.0.0.1:8093 >/dev/null 2>&1
}

# La vérité vient du SYSTEME (interface wlan0), pas du daemon : pendant
# « applying » le daemon mono-thread répond mal et son status montre l'état
# VOULU (leçon du test 06:04 : deux verdicts faux malgré un cycle réussi).
client_has_ip() {
    IP=$(ip -4 addr show wlan0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\).*/\1/p')
    [ -n "$IP" ] && [ "$IP" != "" ]
}

wlan_iface_up() {
    ip -4 addr show wlan0 2>/dev/null | grep -q inet
}

wait_client_ip() {  # $1 = delai en secondes (temps reel)
    local deadline
    deadline=$(( $(date +%s) + $1 ))
    while [ "$(date +%s)" -lt "$deadline" ]; do
        sleep 2
        if client_has_ip; then
            RC=0; REASON="client reconnecté, IP $IP"; return
        fi
    done
    RC=1; REASON="pas d'IP sur wlan0 en $1 s (état : $(cat /sys/class/net/wlan0/operstate 2>/dev/null))"
}

# ---- Photo auto (point 2 de la spec) ----------------------------------------
photo_auto() {  # $1 = action (pour les extras), renvoie PHOTODIR
    local stamp extra
    stamp=$(date +%Y%m%d-%H%M%S)
    PHOTODIR=$WIFI/snap-auto-$stamp
    mkdir -p "$PHOTODIR" 2>/dev/null || { PHOTODIR=""; return; }
    for f in config.conf wpa_supplicant.conf ap.conf udhcpd.conf; do
        [ -f "$WIFI/$f" ] && cp -p "$WIFI/$f" "$PHOTODIR/"
    done
    case "$1" in
        units-restore)
            for u in iptables-manager.service mediamanager.service; do
                [ -f "/lib/systemd/system/$u" ] \
                    && cp -p "/lib/systemd/system/$u" "$PHOTODIR/"
            done ;;
        hotfix-iptables)
            iptables-save > "$PHOTODIR/iptables.rules" 2>/dev/null ;;
    esac
    logline "$(ts)  photo auto → $(basename "$PHOTODIR")/ ($(ls "$PHOTODIR" | wc -l) fichiers)"
    echo "photo auto → $(basename "$PHOTODIR")/ ($(ls "$PHOTODIR" | wc -l) fichiers)"
    # rotation : garder les 5 dernières photos auto
    (cd "$WIFI" 2>/dev/null && ls -1dt snap-auto-* 2>/dev/null \
        | tail -n +6 | while read -r d; do rm -rf "$WIFI/$d"; done)
}

# ---- Verdict ----------------------------------------------------------------
verdict() {  # $1 = OK|ECHEC, $2 = action, $3 = raison
    if [ "$1" = "OK" ]; then
        echo "$(ts)  OK · $2 — $3"
        logline "OK · $2 — $3"
        echo "OK" > "$RDIR/last-verdict"
    else
        echo "$(ts)  ÉCHEC · $2 — $3"
        logline "ÉCHEC · $2 — $3"
        echo "ECHEC" > "$RDIR/last-verdict"
    fi
}

# ---- Préréglages ------------------------------------------------------------
# Chaque fonction écrit ses lignes de progression sur stdout (retournées au
# QML) et positionne RC (0 = succès) + REASON. Le verdict est calculé après.

sec_daemon_check() {  # sonde : si le daemon est vraiment muet, relance + attente
    local tries=0
    while [ $tries -lt 3 ]; do
        if daemon_alive; then return; fi
        tries=$((tries + 1))
        sleep 2
    done
    echo "$(ts)  daemon sans réponse — relance wifi-daemon…"
    systemctl restart wifi-daemon >/dev/null 2>&1
    sleep 8
    fetch_daemon_status
}

preset_wifi_reset() {
    echo "$(ts)  déconnexion client…"
    daemon_post /client/disconnect
    sleep 2
    sec_daemon_check
    echo "$(ts)  reconnexion client…"
    daemon_post /client/connect
    wait_client_ip 90
}

daemon_alive() {
    fetch_daemon_status
    echo "$DAEMON_STATUS" | grep -q '"wlan_on"'
}

# Handler /wlan du daemon : bug bloquant constaté le 21/12 (chaque POST
# /wlan?on=… figeait le daemon mono-thread en sk_wait_data à 100 %).
# Corrigé le 22/12 dans le binaire (lecture non bloquante, deadline 200 ms,
# banc : 20 POST fermés 20/20). Les deux préréglages refont donc de VRAIS
# POST — le garde-fou est le timeout socat du helper daemon_post (5 s).
preset_wifi_on() {
    if client_has_ip; then
        RC=0; REASON="wlan actif — IP $IP, aucune action nécessaire"; return
    fi
    echo "$(ts)  rallumage wlan…"
    sec_daemon_check
    daemon_post /wlan?on=1
    # Boucle inline : si le POST s'est perdu (daemon en auto-redémarrage),
    # re-post une fois vers 40 s quand le daemon est stable et inactif.
    local deadline repost now
    deadline=$(( $(date +%s) + 90 ))
    repost=0
    while [ "$(date +%s)" -lt "$deadline" ]; do
        sleep 2
        if client_has_ip; then
            RC=0; REASON="client reconnecté, IP $IP"; return
        fi
        if [ "$repost" -eq 0 ]; then
            now=$(date +%s)
            if [ $(( now - deadline + 90 )) -ge 40 ]; then
                repost=1
                if daemon_alive && [ "$(djson_bool wlan_on)" = "false" ] \
                   && [ "$(djson_bool applying)" != "true" ]; then
                    echo "$(ts)  premier POST non pris en compte — re-post…"
                    daemon_post /wlan?on=1
                fi
            fi
        fi
    done
    RC=1; REASON="pas d'IP sur wlan0 en 90 s (état : $(cat /sys/class/net/wlan0/operstate 2>/dev/null))"
}

preset_wifi_off() {
    if ! wlan_iface_up; then
        RC=0; REASON="wlan déjà arrêté (pas d'IPv4 sur wlan0)"; return
    fi
    echo "$(ts)  arrêt wlan…"
    sec_daemon_check
    daemon_post /wlan?on=0
    local deadline repost now
    deadline=$(( $(date +%s) + 60 ))
    repost=0
    while [ "$(date +%s)" -lt "$deadline" ]; do
        sleep 2
        if ! wlan_iface_up; then
            RC=0; REASON="wlan arrêté (IPv4 disparue) — retour par Wi-Fi ON ou chemin AP (10.10.0.1)"; return
        fi
        if [ "$repost" -eq 0 ]; then
            now=$(date +%s)
            if [ $(( now - deadline + 60 )) -ge 20 ]; then
                repost=1
                if daemon_alive && [ "$(djson_bool wlan_on)" != "false" ] \
                   && [ "$(djson_bool applying)" != "true" ]; then
                    echo "$(ts)  premier POST non pris en compte — re-post…"
                    daemon_post /wlan?on=0
                fi
            fi
        fi
    done
    RC=1; REASON="IPv4 wlan0 encore présente après 60 s"
}

preset_ap_on() {
    if pgrep -f udhcpd >/dev/null 2>&1; then
        RC=0; REASON="AP déjà actif"; return
    fi
    echo "$(ts)  démarrage AP…"
    sh $WIFI/ap-up.sh >/dev/null 2>&1
    sleep 5
    if pgrep -f udhcpd >/dev/null 2>&1; then
        RC=0; REASON="AP levé, udhcpd actif"
    else
        RC=1; REASON="udhcpd absent après ap-up.sh"
    fi
}

preset_ap_off() {
    if ! pgrep -f udhcpd >/dev/null 2>&1; then
        RC=0; REASON="AP déjà arrêté"; return
    fi
    echo "$(ts)  arrêt AP…"
    sh $WIFI/ap-down.sh >/dev/null 2>&1
    sleep 3
    if pgrep -f udhcpd >/dev/null 2>&1; then
        RC=1; REASON="udhcpd encore actif"
    else
        RC=0; REASON="AP arrêté proprement"
    fi
}

preset_ssh_relance() {
    # SSH = dropbear géré par le binaire /rw_data/wifi/bin/dropbear
    # (recon 21/12 : pas d'unité dédiée, clés dans /rw_data/wifi/ssh/).
    if printf 'GET / HTTP/1.0\r\n\r\n' | socat -t 2 - TCP:127.0.0.1:2222 >/dev/null 2>&1; then
        RC=0; REASON="port 2222 actif (dropbear déjà en écoute)"
        return
    fi
    echo "$(ts)  port 2221/2222 injoignable — relance de dropbear…"
    if [ ! -x /rw_data/wifi/bin/dropbear ]; then
        RC=1; REASON="binaire dropbear introuvable dans /rw_data/wifi/bin"
        return
    fi
    /rw_data/wifi/bin/dropbear -p 2222 \
        -r /rw_data/wifi/ssh/dropbear_ed25519_host_key \
        -r /rw_data/wifi/ssh/dropbear_rsa_host_key \
        -P /rw_data/wifi/ssh/dropbear.pid >/dev/null 2>&1
    sleep 2
    if printf 'GET / HTTP/1.0\r\n\r\n' | socat -t 2 - TCP:127.0.0.1:2222 >/dev/null 2>&1; then
        RC=0; REASON="dropbear relancé, port 2222 actif"
    else
        RC=1; REASON="dropbear relancé mais port 2222 toujours muet"
    fi
}

preset_client_huawei() {
    B=$WIFI/config.conf.bak-ssid-20261221
    if [ ! -f "$B" ]; then
        RC=1; REASON="backup config.conf.bak-ssid introuvable"; return
    fi
    # IMPORTANT : ne restaurer QUE les clés client (ssid=/psk=) du backup —
    # le fichier entier contient aussi carplay_ssid=IONIQ5 qui changerait
    # l'AP en cachette (piège repéré en recon du 21/12).
    BSSID=$(grep '^ssid=' "$B" | head -1)
    BPSK=$(grep '^psk=' "$B" | head -1)
    if [ -z "$BSSID" ] || [ -z "$BPSK" ]; then
        RC=1; REASON="clés client illisibles dans le backup"; return
    fi
    echo "$(ts)  restauration des clés client connues-bonnes…"
    sed -i "s|^ssid=.*|$BSSID|; s|^psk=.*|$BPSK|" $WIFI/config.conf
    grep -q "^$BSSID" $WIFI/config.conf || {
        RC=1; REASON="sed n'a pas appliqué le ssid client"; return; }
    sec_daemon_check
    daemon_post /client/disconnect
    sleep 2
    daemon_post /client/connect
    i=0
    while [ $i -lt 20 ]; do
        sleep 1
        if client_has_ip; then
            RC=0; REASON="clés client restaurées, IP $IP"; return
        fi
        i=$((i + 1))
    done
    RC=1; REASON="clés restaurées mais pas d'IP en 20 s"
}

preset_etat_reseau() {
    fetch_daemon_status
    echo "client   : $(djson_str ssid) · $(djson_str ip) · signal $(djson_num signal) dBm"
    echo "wlan_on  : $(djson_bool wlan_on) · mode $(djson_str mode)"
    echo "ap       : $(djson_str ap_ssid) ($(djson_bool ap_active))"
    echo "ssh      : actif=$(djson_bool ssh_active) port=$(djson_num ssh_port)"
    echo "--- interfaces ---"
    ip -4 -o addr show 2>/dev/null | awk '{print $2, $4}'
    echo "--- routes ---"
    ip route 2>/dev/null | head -6
    RC=0; REASON="état affiché dans la console"
}

preset_ping_test() {
    GW=$(ip route 2>/dev/null | awk '/default/ {print $3; exit}')
    N=0; T=0
    for h in "$GW" 1.1.1.1; do
        [ -z "$h" ] && continue
        T=$((T + 1))
        if ping -c 3 -W 2 "$h" >/dev/null 2>&1; then
            N=$((N + 1)); echo "$(ts)  ping $h : OK"
        else
            echo "$(ts)  ping $h : sans réponse"
        fi
    done
    if [ $T -eq 0 ]; then RC=1; REASON="pas de passerelle, aucun test possible"
    elif [ $N -eq $T ]; then RC=0; REASON="$N/$T ping OK"
    elif [ $N -gt 0 ]; then RC=0; REASON="$N/$T ping OK (partiel)"
    else RC=1; REASON="0/$T — aucune réponse"; fi
}

preset_logs_secours() {
    B=$WIFI/rescue-bundle-$(date +%Y%m%d-%H%M%S).tar.gz
    T=$(mktemp -d)
    {
        dmesg 2>/dev/null | tail -n 200 > "$T/dmesg.txt"
        journalctl -n 200 --no-pager > "$T/journal.txt" 2>/dev/null
        ip -4 -o addr show > "$T/addr.txt" 2>/dev/null
        ip route > "$T/route.txt" 2>/dev/null
        ps > "$T/ps.txt" 2>/dev/null
        tail -n 200 "$WIFI/daemon.log" > "$T/daemon-tail.txt" 2>/dev/null
        tail -n 100 "$WIFI/wpa_supplicant.log" > "$T/wpa-tail.txt" 2>/dev/null
        cp "$LOG" "$T/rescue.log" 2>/dev/null
    } >/dev/null 2>&1
    tar -czf "$B" -C "$T" . >/dev/null 2>&1
    rm -rf "$T"
    SZ=$(wc -c < "$B" 2>/dev/null || echo 0)
    if [ "$SZ" -gt 1000 ]; then
        RC=0; REASON="bundle $(basename "$B") ($(($SZ / 1024)) Ko)"
    else
        RC=1; REASON="bundle vide ou absent"
    fi
}

preset_snapshot_cfg() {
    D=$WIFI/snap-$(date +%Y%m%d-%H%M%S)
    mkdir -p "$D"
    N=0
    for f in config.conf wpa_supplicant.conf ap.conf udhcpd.conf; do
        [ -f "$WIFI/$f" ] && cp -p "$WIFI/$f" "$D/" && N=$((N + 1))
    done
    if [ $N -ge 4 ]; then RC=0; REASON="$(basename "$D")/ ($N fichiers)"
    else RC=1; REASON="seulement $N fichiers copiés"; fi
}

preset_restore_snap() {
    # RECON-À-VALIDER : contenu exact des snapshots au premier usage réel.
    D=$(cd "$WIFI" 2>/dev/null && ls -1dt snap-* 2>/dev/null | head -1)
    if [ -z "$D" ]; then RC=1; REASON="aucun snapshot disponible"; return; fi
    echo "$(ts)  restauration de $D…"
    N=0
    for f in config.conf wpa_supplicant.conf ap.conf udhcpd.conf; do
        if [ -f "$WIFI/$D/$f" ]; then
            cp -p "$WIFI/$D/$f" "$WIFI/$f" && N=$((N + 1))
        fi
    done
    if cmp -s "$WIFI/$D/config.conf" "$WIFI/config.conf" 2>/dev/null; then
        daemon_post /client/disconnect; sleep 2; daemon_post /client/connect
        echo "$(ts)  client relancé sur la config restaurée"
        RC=0; REASON="$D restauré ($N fichiers), client relancé"
    else
        RC=1; REASON="config.conf non conforme après copie"
    fi
}

preset_ap_defaut() {
    # Recon 21/12 : SSID/PSK de l'AP = clés carplay_ssid / carplay_psk de
    # config.conf ; application par le service validé 8093 /ap/config
    # (stop -> sed -> restart daemon -> relance AP). Une requête, deux params.
    B=$WIFI/config.conf.bak-ssid-20261221
    if [ ! -f "$B" ]; then RC=1; REASON="backup config.conf.bak-ssid introuvable"; return; fi
    DSSID=$(grep '^carplay_ssid=' "$B" | head -1 | cut -d= -f2-)
    DPSK=$(grep '^carplay_psk=' "$B" | head -1 | cut -d= -f2-)
    if [ -z "$DSSID" ] || [ -z "$DPSK" ]; then
        RC=1; REASON="clés carplay par défaut illisibles dans le backup"; return
    fi
    echo "$(ts)  AP → défaut : $DSSID (redémarrage ~15 s)…"
    apcfg_post "/ap/config?ssid=$(echo "$DSSID" | sed 's/ /+/g')&psk=$(echo "$DPSK" | sed 's/ /+/g')"
    sleep 15
    fetch_daemon_status
    if [ "$(djson_bool ap_active)" = "true" ]; then
        RC=0; REASON="AP actif sur $DSSID (valeurs par défaut)"
    else
        RC=1; REASON="AP non confirmé actif après application"
    fi
}

preset_units_restore() {
    if [ ! -f "$UNITS_TAR" ]; then RC=1; REASON="units-orig.tar.gz introuvable"; return; fi
    echo "$(ts)  remount rw /…"
    mount -o remount,rw / || { RC=1; REASON="remount rw refusé"; return; }
    restored=""; fail=""
    for u in iptables-manager.service mediamanager.service; do
        tar -xzOf "$UNITS_TAR" "$u" > "/lib/systemd/system/$u" 2>/dev/null
        M=$(md5sum "/lib/systemd/system/$u" 2>/dev/null | awk '{print $1}')
        case "$u:$M" in
            iptables-manager.service:$MD5_IPT) restored="$restored iptables-manager" ;;
            mediamanager.service:$MD5_MED)     restored="$restored mediamanager" ;;
            *) fail="$fail $u(md5!)" ;;
        esac
    done
    mount -o remount,ro /
    systemctl daemon-reload
    systemctl restart iptables-manager.service 2>/dev/null
    systemctl restart mediamanager.service 2>/dev/null
    if [ -n "$fail" ]; then
        RC=1; REASON="md5 non conforme :$fail"
    else
        RC=0; REASON="unités d'origine restaurées (md5 conformes) et relancées"
    fi
}

preset_hotfix_iptables() {
    # Découverte runtime des fichiers de règles (chemins à figer en recon §9)
    RULES=$(find /etc/default/iptables -maxdepth 1 -type f \
        \( -name '20_harden*' -o -name '30_wl_static*' -o -name '50_log*' \) 2>/dev/null | sort)
    if [ -z "$RULES" ]; then
        RC=1; REASON="fichiers de règles introuvables sous /etc/default/iptables"
        return
    fi
    # Chaînes à saut : cibles des jumps intégrés (INPUT/FORWARD/OUTPUT)
    # des fichiers. On les dédoublonne : -D en boucle, puis les fichiers
    # les ré-ajoutent en un seul exemplaire au rechargement.
    JUMPS=""
    for f in $RULES; do
        JUMPS="$JUMPS $(grep -E '^-A (INPUT|FORWARD|OUTPUT)' "$f" \
            | grep -oE '\-j [A-Z_]+' | awk '{print $2}')"
    done
    JUMPS=$(echo $JUMPS | tr ' ' '\n' | sort -u | tr '\n' ' ')
    for c in $JUMPS; do
        for b in INPUT FORWARD OUTPUT; do
            while iptables -D $b -j $c 2>/dev/null; do :; done
        done
    done
    # Rechargement dédupliqué : ':CHAINE -' vide la chaîne (atomique avec
    # --noflush), le fichier re-remplit. Le fragment reconstruit exige
    # *filter EN PREMIER (leçon 06:22 : des :CHAINE avant *filter = abort
    # silencieux), sans lignes -6 (IPv6, refusées par le restore v4) et
    # sans la déclaration *filter du fichier (déjà en tête du fragment).
    # Seules les chaînes que le fichier déclare (:) ou remplit (-A) sont
    # vidées — jamais les chaînes d'autrui.
    N=0
    for f in $RULES; do
        T=/tmp/hotfix.$$.conf
        FLUSH=$( { grep -oE '^:[A-Z_]+' "$f" | tr -d ':'
                   grep -oE '^-A [A-Z_]+' "$f" | awk '{print $2}' ; } \
                 | sort -u | tr '\n' ' ')
        { echo '*filter'
          for c in $FLUSH; do echo ":$c -"; done
          grep -vE '(^|[[:space:]])-6([[:space:]]|$)' "$f" | grep -vE '^\*filter'
        } > "$T"
        echo "$(ts)  iptables-restore (dédup) < $(basename "$f")"
        if iptables-restore --noflush < "$T" 2>/dev/null; then N=$((N + 1)); fi
        rm -f "$T"
    done
    # Vérification sur la BONNE chaîne (leçon 06:13 : ESTABLISHED vit dans
    # HARDEN, pas INPUT) + présence du jump depuis INPUT.
    if iptables -S HARDEN 2>/dev/null | grep -q 'ESTABLISHED' \
       && iptables -S INPUT 2>/dev/null | grep -q 'j HARDEN'; then
        RC=0; REASON="$N fichiers rechargés, ESTABLISHED présente (HARDEN), jumps dédupliqués"
    else
        RC=1; REASON="rechargement $N fichiers mais vérification HARDEN/jump INPUT KO"
    fi
}

preset_reboot_ui() {
    echo "$(ts)  reboot dans 2 s…"
    logline "REBOOT · reboot-ui — demandé depuis l'onglet Secours"
    (sleep 2; systemctl reboot) >/dev/null 2>&1 &
    RC=0; REASON="reboot lancé"
}

PHOTO_BEFORE="restore-snap ap-defaut units-restore hotfix-iptables"

run_preset() {
    NAME=$1
    if ! mkdir "$LOCK" 2>/dev/null; then
        echo "$(ts)  ÉCHEC · $NAME — une action est déjà en cours"
        exit 0
    fi
    echo $$ > "$PIDF"
    trap 'rm -f "$PIDF"; rmdir "$LOCK" 2>/dev/null' EXIT INT TERM
    logline "$ $NAME"
    echo "$(ts)  \$$NAME"
    for p in $PHOTO_BEFORE; do
        if [ "$p" = "$NAME" ]; then photo_auto "$NAME"; break; fi
    done
    RC=1; REASON="préréglage inconnu"
    case "$NAME" in
        wifi-reset)       preset_wifi_reset ;;
        wifi-on)          preset_wifi_on ;;
        wifi-off)         preset_wifi_off ;;
        ap-on)            preset_ap_on ;;
        ap-off)           preset_ap_off ;;
        ssh-relance)      preset_ssh_relance ;;
        client-huawei)    preset_client_huawei ;;
        etat-reseau)      preset_etat_reseau ;;
        ping-test)        preset_ping_test ;;
        logs-secours)     preset_logs_secours ;;
        snapshot-cfg)     preset_snapshot_cfg ;;
        restore-snap)     preset_restore_snap ;;
        ap-defaut)        preset_ap_defaut ;;
        units-restore)    preset_units_restore ;;
        hotfix-iptables) preset_hotfix_iptables ;;
        reboot-ui)        preset_reboot_ui ;;
        slot1|slot2|slot3|slot4) preset_custom_slot "$NAME" ;;
    esac
    if [ "$RC" = "0" ]; then verdict OK "$NAME" "$REASON"
    else verdict ECHEC "$NAME" "$REASON"; fi
}

run_exec() {
    CMD=$(urldecode "$(param cmd)")
    if [ -z "$CMD" ]; then
        echo "$(ts)  ÉCHEC · exec — commande vide"; exit 0
    fi
    if ! mkdir "$LOCK" 2>/dev/null; then
        echo "$(ts)  ÉCHEC · exec — une action est déjà en cours"; exit 0
    fi
    echo $$ > "$PIDF"
    trap 'rm -f "$PIDF"; rmdir "$LOCK" 2>/dev/null' EXIT INT TERM
    logline "$ $CMD"
    echo "$(ts)  \$$CMD"
    OUT=$( ("$BB" timeout 10 sh -c "$CMD" 2>&1; echo "RC=$?") 2>/dev/null | head -c 8192 )
    echo "$OUT" | sed '$d'
    ERC=$(echo "$OUT" | tail -1 | sed 's/^RC=//')
    if [ "$ERC" = "0" ]; then verdict OK exec "code retour 0"
    else verdict ECHEC exec "code retour ${ERC:-?}"; fi
}

# ---- slots personnalisés : list / save / clear / run ------------------------
custom_init() {
    [ -f "$CUSTOM" ] || {
        FS=$(printf '\037')
        printf 'slot1%sSlot 1%s\nslot2%sSlot 2%s\n' "$FS" "$FS" "$FS" "$FS" \
            > "$CUSTOM"
        printf 'slot3%sSlot 3%s\nslot4%sSlot 4%s\n' "$FS" "$FS" "$FS" "$FS" \
            >> "$CUSTOM"
    }
}

custom_sanitize() {  # sans separateur ni CR/LF/Tab, 180 chars max
    printf '%s' "$1" | tr -d '\037\r\n\t' | cut -c1-180
}

custom_save() {
    custom_init
    SLOT=$(param slot)
    case "$SLOT" in slot1|slot2|slot3|slot4) ;; *) echo "slot invalide"; return ;; esac
    FS=$(printf '\037')
    CMD=$(custom_sanitize "$(urldecode "$(param cmd)")")
    if [ -z "$CMD" ]; then echo "commande vide"; return; fi
    T="$CUSTOM.new"
    : > "$T"
    while IFS= read -r line; do
        case "$line" in
            "$SLOT$FS"*) printf '%s%sSlot %s%s%s\n' "$SLOT" "$FS" "${SLOT#slot}" "$FS" "$CMD" ;;
            *) printf '%s\n' "$line" ;;
        esac
    done < "$CUSTOM" >> "$T"
    mv "$T" "$CUSTOM"
    logline "slot $SLOT programmé : $CMD"
    echo "enregistré"
}

custom_clear() {
    custom_init
    SLOT=$(param slot)
    case "$SLOT" in slot1|slot2|slot3|slot4) ;; *) echo "slot invalide"; return ;; esac
    FS=$(printf '\037')
    T="$CUSTOM.new"
    : > "$T"
    while IFS= read -r line; do
        case "$line" in
            "$SLOT$FS"*) printf '%s%sSlot %s%s\n' "$SLOT" "$FS" "${SLOT#slot}" "$FS" ;;
            *) printf '%s\n' "$line" ;;
        esac
    done < "$CUSTOM" >> "$T"
    mv "$T" "$CUSTOM"
    logline "slot $SLOT vidé"
    echo "vidé"
}

custom_list() {
    custom_init
    cat "$CUSTOM"
}

preset_custom_slot() {  # $1 = slotN
    custom_init
    FS=$(printf '\037')
    CMD=$(grep "^$1$FS" "$CUSTOM" | head -1 | cut -d"$FS" -f3-)
    if [ -z "$CMD" ]; then
        RC=1; REASON="slot vide — programme-le depuis son info-bulle"
        return
    fi
    echo "$(ts)  \$$CMD"
    OUT=$( ("$BB" timeout 10 sh -c "$CMD" 2>&1; echo "RC=$?") 2>/dev/null | head -c 8192 )
    echo "$OUT" | sed '$d'
    ERC=$(echo "$OUT" | tail -1 | sed 's/^RC=//')
    if [ "$ERC" = "0" ]; then RC=0; REASON="code retour 0"
    else RC=1; REASON="code retour ${ERC:-?}"; fi
}

do_stop() {
    if [ -f "$PIDF" ]; then
        P=$(cat "$PIDF")
        kill -TERM "$P" 2>/dev/null
        pkill -TERM -P "$P" 2>/dev/null
        (sleep 3; kill -KILL "$P" 2>/dev/null; pkill -KILL -P "$P" 2>/dev/null) \
            >/dev/null 2>&1 &
        logline "INTERROMPU · action stoppée depuis l'UI (photo auto conservée)"
        echo "$(ts)  INTERROMPU · action stoppée — photo auto conservée"
    else
        echo "$(ts)  aucune action en cours"
    fi
}

# ---- status -----------------------------------------------------------------
ap_ip_of() {
    IF=$(grep -o '^interface.*' "$WIFI/udhcpd.conf" 2>/dev/null \
        | head -1 | awk '{print $2}')
    [ -n "$IF" ] && ip -4 -o addr show dev "$IF" 2>/dev/null \
        | awk '{print $4}' | cut -d/ -f1 | head -1
}

do_status() {
    fetch_daemon_status
    NB=$(cd "$WIFI" 2>/dev/null && ls -1d snap-auto-* snap-* 2>/dev/null | wc -l)
    LAST=$(cat "$RDIR/last-verdict" 2>/dev/null)
    BUSY=0; [ -d "$LOCK" ] && BUSY=1
    CIP=$(djson_str ip); CSSID=$(djson_str ssid)
    AIP=""; [ "$(djson_bool ap_active)" = "true" ] && AIP=$(ap_ip_of); ASSID=$(djson_str ap_ssid)
    SSHPORT=$(djson_num ssh_port); [ -z "$SSHPORT" ] && SSHPORT=2222
    hdr_json
    printf '{"listener":true,"busy":%s,"backups":%s,"last":"%s","client_ip":"%s","client_ssid":"%s","ap_ip":"%s","ap_ssid":"%s","ssh_port":"%s","ssh_active":%s,"wlan_on":%s,"signal":"%s"}\n' \
        "$BUSY" "${NB:-0}" "${LAST:-none}" "$CIP" "$CSSID" "$AIP" "$ASSID" \
        "$SSHPORT" "$(djson_bool ssh_active)" "$(djson_bool wlan_on)" \
        "$(djson_num signal) dBm"
}

do_logtail() {
    hdr_text
    tail -n 60 "$LOG" 2>/dev/null
}

do_history() {
    hdr_json
    SEP=""
    printf '['
    grep ' \$ ' "$LOG" 2>/dev/null | tail -n 10 | while read -r l; do
        C=$(echo "$l" | sed 's/^.*\$ //')
        T=$(echo "$l" | awk '{print $1}')
        P=preset
        echo "$C" | grep -qE '^(wifi-|ap-|ssh-|client-|etat-|ping-|logs-|snapshot-|restore-|units-|hotfix-|reboot-)' \
            || P=libre
        printf '%s{"cmd":"%s","time":"%s","kind":"%s"}' "$SEP" "$C" "$T" "$P"
        SEP=,
    done
    printf ']'
}

# ---- dispatch ---------------------------------------------------------------
param() {
    echo "$QUERY_STRING" | tr '&' '\n' | grep "^$1=" | head -1 | cut -d= -f2-
}

OP=$(param op)

case "$OP" in
    status)     do_status ;;
    logtail)    do_logtail ;;
    history)    do_history ;;
    stop)       hdr_text; do_stop ;;
    preset)     hdr_text; run_preset "$(param name)" ;;
    exec)       hdr_text; run_exec ;;
    custom)         hdr_text; custom_list ;;
    custom-save)    hdr_text; custom_save ;;
    custom-clear)   hdr_text; custom_clear ;;
    *)          hdr_text; echo "op inconnu: $OP" ;;
esac
