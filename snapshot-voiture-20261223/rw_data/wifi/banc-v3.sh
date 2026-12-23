#!/bin/sh
# banc-v3.sh — banc de gel /wlan pour le daemon v3 (candidat 1e01e98d)
# 3 cycles radio OFF/ON via POST /wlan — l'ancien daemon gelait ici.
# Lancé par setsid : survit aux coupures SSH quand le wlan s'éteint.
LOG=/rw_data/wifi/banc-v3.log
{
echo "=== BANC V3 $(date) ==="
echo "daemon PID: $(pidof wifi_daemon)"
for i in 1 2 3; do
    echo "--- cycle $i : OFF ---"
    printf 'POST /wlan?on=0 HTTP/1.0\r\n\r\n' | socat -t 5 - TCP:127.0.0.1:8090 2>&1 | head -3
    sleep 6
    printf 'GET /status HTTP/1.0\r\n\r\n' | socat -t 4 - TCP:127.0.0.1:8090 2>/dev/null | head -c 55
    echo ""
    echo "--- cycle $i : ON ---"
    printf 'POST /wlan?on=1 HTTP/1.0\r\n\r\n' | socat -t 5 - TCP:127.0.0.1:8090 2>&1 | head -3
    sleep 12
    printf 'GET /status HTTP/1.0\r\n\r\n' | socat -t 4 - TCP:127.0.0.1:8090 2>/dev/null | head -c 55
    echo ""
done
echo "--- CPU final (gel = ~100%) ---"
ps -o pid,etime,pcpu,comm -p $(pidof wifi_daemon) 2>&1
echo "--- reponse finale 8090 ---"
printf 'GET /status HTTP/1.0\r\n\r\n' | socat -t 4 - TCP:127.0.0.1:8090 2>/dev/null | head -c 80
echo ""
echo "=== BANC FINI $(date) ==="
} > "$LOG" 2>&1
