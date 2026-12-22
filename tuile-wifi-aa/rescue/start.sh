#!/bin/sh
# start.sh — écouteur du terminal de secours (busybox httpd, loopback uniquement)
# Modèle : aa-btn.service. Aucun accès réseau externe : bind 127.0.0.1:8094.
set -u

RDIR=/rw_data/wifi/rescue
LOG=/rw_data/wifi/rescue.log

mkdir -p "$RDIR/www/cgi-bin" 2>/dev/null

# Symlink du CGI vers l'arborescence servie (httpd n'exécute que *.cgi)
[ -f "$RDIR/rescue.cgi" ] && cp -p "$RDIR/rescue.cgi" "$RDIR/www/cgi-bin/rescue.cgi"

touch "$LOG"

# Marqueur de démarrage (une ligne par boot / relance du service)
echo "$(date +%H:%M:%S)  écouteur secours démarré · 127.0.0.1:8094 · loopback uniquement" >> "$LOG"

# busybox système sans applet httpd (recon 21/12) -> busybox SCOURGE v1.36.1
exec /rw_data/wifi/bin/busybox httpd -f -p 127.0.0.1:8094 -h "$RDIR/www"
