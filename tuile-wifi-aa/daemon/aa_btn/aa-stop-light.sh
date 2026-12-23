#!/bin/sh
# aa-stop-light.sh — coupe la pile AA SANS toucher au mode wifi (option B, puriste).
#   Le bouton « Arrêter AA » de la tuile possède la PILE AA, pas le mode :
#   le mode AP/client appartient au bouton AP. Effet : l'annonce AA est
#   coupée (vbtd d'origine) — le téléphone cesse de boucler sur
#   « connexion Android Auto en cours » quand le transport sans fil est
#   absent ; le Bluetooth reste libre pour la musique et les appels.
#   Au prochain boot, aa-on.sh réarme tout (AP + AA + TBT) : la philosophie
#   du boot reprend TOUJOURS la priorité — ce script est un choix de session.
# Pièces reprises de aa-off.sh, SANS le « POST /mode?value=client » et SANS
# l'option --restore-lib (un bouton ne touche jamais aux libs).
set -u
AA=/rw_data/aa
BIN=$AA/bin
LOG=$AA/aa_off.log
log(){ echo "$(date -u 2>/dev/null) $*" >> "$LOG" 2>/dev/null; }

POPUP_XML=/app/share/SystemPopup/popup/noti_popup.xml
popup_unbind(){
    grep -q " $POPUP_XML " /proc/mounts 2>/dev/null && umount "$POPUP_XML" 2>/dev/null || true
    rm -f /tmp/aa/noti_popup.xml 2>/dev/null || true
}

popup_unbind

if [ -f "$AA/keepalive.pid" ]; then
    kill "$(cat "$AA/keepalive.pid" 2>/dev/null)" 2>/dev/null || true
    rm -f "$AA/keepalive.pid"
fi
if [ -f "$AA/ev-soc.pid" ]; then
    kill "$(cat "$AA/ev-soc.pid" 2>/dev/null)" 2>/dev/null || true
    rm -f "$AA/ev-soc.pid"
fi
/sbin/start-stop-daemon --stop --pidfile "$AA/aa_relay.pid" --retry TERM/1/KILL/1 2>/dev/null || true
/sbin/start-stop-daemon --stop --pidfile "$AA/bridge.pid" --retry TERM/1/KILL/1 2>/dev/null || true
rm -f "$AA/aa_relay.pid" "$AA/bridge.pid"
[ -x "$BIN/aa-fw-5277.sh" ] && "$BIN/aa-fw-5277.sh" off >> "$LOG" 2>&1

# restore the stock vbtd symlink (the patched one lives only in /tmp)
if [ -e /app/bin/vbtd-51 ]; then
    rm -f /tmp/vbtd
    ln -s /app/bin/vbtd-51 /tmp/vbtd
    systemctl restart vbtd.service 2>/dev/null || true
fi

log "AA stop (light) : pile coupee, mode wifi intact"
echo "AA off (light, mode intact)"
