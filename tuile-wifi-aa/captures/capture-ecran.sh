#!/bin/bash
# Capture d'ecran de l'autoradio Ioniq5 (weston-screenshooter via SSH).
# Usage : ./capture-ecran.sh [nom.png]
# Sortie : captures/<nom>.png (PNG 1920x720), message d'etat.
set -e
KEY=/c/Users/kme88/.ssh/id_ed25519
DEST_DIR="$(cd "$(dirname "$0")" && pwd)"
TS=$(date +%Y%m%d-%H%M%S)
NAME="${1:-cap-$TS.png}"
case "$NAME" in *.png) ;; *) NAME="$NAME.png" ;; esac
REMOTE="/tmp/cap-$$-$(date +%s).png"

ERR=$(mktemp)
if ssh -i "$KEY" -p 2222 car@192.168.1.228 \
    "WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/var/run/user/root \
     /usr/libexec/weston-screenshooter $REMOTE && cat $REMOTE && rm -f $REMOTE" \
    2>"$ERR" > "$DEST_DIR/$NAME"; then
    if [ -s "$DEST_DIR/$NAME" ]; then
        SZ=$(stat -c%s "$DEST_DIR/$NAME")
        echo "OK : $DEST_DIR/$NAME ($SZ octets)"
    else
        echo "ECHEC : fichier vide. Erreur :" >&2
        cat "$ERR" >&2
        exit 1
    fi
else
    echo "ECHEC ssh. Erreur :" >&2
    cat "$ERR" >&2
    exit 1
fi
rm -f "$ERR"
