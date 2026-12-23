#!/bin/sh
# AP bring-up for the SCOURGE wifi daemon (Gen5W, field-notes sequence).
CFG=/rw_data/wifi/config.conf
LOG=/rw_data/wifi/ap.log
BB=/rw_data/wifi/bin/busybox
{
echo "=== ap-up $(date 2>/dev/null)"
SSID=$(sed -n 's/^carplay_ssid=//p' "$CFG" | head -1)
PSK=$(sed -n 's/^carplay_psk=//p' "$CFG" | head -1)
CH=$(sed -n 's/^carplay_channel=//p' "$CFG" | head -1)
HID=$(sed -n 's/^carplay_hidden=//p' "$CFG" | head -1)
MAXSTA=$(sed -n 's/^carplay_max_sta=//p' "$CFG" | head -1)
CPID=$(sed -n 's/^carplay_id=//p' "$CFG" | head -1)
CPNAME=$(sed -n 's/^carplay_name=//p' "$CFG" | head -1)
[ -n "$SSID" ] || SSID=IONIQ5
[ -n "$PSK" ] || { echo "no carplay_psk"; exit 1; }
[ -n "$CH" ] || CH=36
[ -n "$MAXSTA" ] || MAXSTA=2
[ -n "$CPNAME" ] || CPNAME=Ioniq5
case "$CH" in
    [1-9]|1[0-3]) FREQ=$((2407 + CH * 5)) ;;
    *) FREQ=$((5000 + CH * 5)) ;;
esac
echo "AP config: ssid=$SSID ch=$CH freq=$FREQ hidden=$HID"
# single owner: the client supplicant must be dead before the AP starts
killall wpa_supplicant 2>/dev/null
for p in /proc/[0-9]*; do
    [ -r "$p/cmdline" ] || continue
    tr '\0' ' ' < "$p/cmdline" 2>/dev/null | grep -q wpa_supplicant &&
        kill -9 "${p#/proc/}" 2>/dev/null
done
sleep 1
if pidof wpa_supplicant >/dev/null 2>&1; then
    echo "supplicant still alive"; exit 1
fi
[ -f /rw_data/wifi/udhcpd.pid ] && kill "$(cat /rw_data/wifi/udhcpd.pid)" 2>/dev/null
killall udhcpd 2>/dev/null
# chanspec and type while DOWN; address BEFORE the supplicant
ip link set wlan0 down
wl -i wlan0 country AZ 2>/dev/null
wl -i wlan0 chanspec "$CH/20" 2>/dev/null || echo "chanspec $CH/20 failed"
iw dev wlan0 set type __ap 2>/dev/null || echo "set type __ap failed"
ip link set wlan0 up
ip addr flush dev wlan0 2>/dev/null
ip addr add 10.10.0.1/24 dev wlan0
{
echo "ctrl_interface=/var/run/wpa_supplicant"
echo "ctrl_interface_group=0"
echo "update_config=0"
echo "ap_scan=2"
echo "beacon_int=100"
echo "max_num_sta=$MAXSTA"
echo "app_info=0"
echo "carplay_name=\"$CPNAME\""
[ -n "$CPID" ] && echo "carplay_id=$CPID"
echo "manufacturer=\"Hyundai\""
echo "model_name=\"Ioniq 5\""
echo "model_number=\"260128\""
echo "device_name=\"$CPNAME\""
echo "network={"
echo "    ssid=\"$SSID\""
echo "    mode=2"
echo "    frequency=$FREQ"
echo "    key_mgmt=WPA-PSK"
echo "    proto=RSN"
echo "    pairwise=CCMP"
echo "    group=CCMP"
echo "    psk=\"$PSK\""
echo "    auth_alg=OPEN"
echo "    ignore_broadcast_ssid=${HID:-0}"
echo "}"
} > /rw_data/wifi/ap.conf
nohup /usr/sbin/wpa_supplicant -Dnl80211 -iwlan0 -c/rw_data/wifi/ap.conf \
    -O/var/run/wpa_supplicant -P/rw_data/wifi/ap.pid >> "$LOG" 2>&1 &
i=0
while [ "$i" -lt 20 ]; do
    iw dev wlan0 info 2>/dev/null | grep -q "type AP" && break
    i=$((i + 1)); sleep 1
done
if ! iw dev wlan0 info 2>/dev/null | grep -q "type AP"; then
    echo "AP did not start"
    tail -6 "$LOG"
    exit 1
fi
touch /rw_data/wifi/udhcpd.leases
{
echo "start 10.10.0.20"
echo "end 10.10.0.100"
echo "interface wlan0"
echo "max_leases 80"
echo "remaining yes"
echo "auto_time 30"
echo "lease_file /rw_data/wifi/udhcpd.leases"
echo "pidfile /rw_data/wifi/udhcpd.pid"
echo "option subnet 255.255.255.0"
echo "option router 10.10.0.1"
echo "option dns 10.10.0.1"
echo "option lease 7200"
} > /rw_data/wifi/udhcpd.conf
"$BB" udhcpd /rw_data/wifi/udhcpd.conf 2>&1 | sed -n '1,5p'
echo "AP up (freq=$FREQ)"
exit 0
}
