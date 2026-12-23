#!/bin/sh
# AP teardown: supplicant + DHCP, interface left clean for client mode.
LOG=/rw_data/wifi/ap.log
{
[ -f /rw_data/wifi/udhcpd.pid ] && kill "$(cat /rw_data/wifi/udhcpd.pid)" 2>/dev/null
killall udhcpd 2>/dev/null
killall wpa_supplicant 2>/dev/null
for p in /proc/[0-9]*; do
    [ -r "$p/cmdline" ] || continue
    tr '\0' ' ' < "$p/cmdline" 2>/dev/null | grep -q wpa_supplicant &&
        kill -9 "${p#/proc/}" 2>/dev/null
done
sleep 1
ip addr flush dev wlan0 2>/dev/null
echo "=== ap-down $(date 2>/dev/null)"
} >> "$LOG" 2>&1
exit 0
