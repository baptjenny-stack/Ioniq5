#!/bin/sh
exec >>/tmp/ssid_fix.log 2>&1
echo FIX-$(date +%H:%M:%S)
systemctl stop wifi-daemon
sleep 2
sed -i s/^carplay_ssid=IONIQ5/carplay_ssid=Ioniq5Kme/ /rw_data/wifi/config.conf
echo SED-$(grep -c Ioniq5Kme /rw_data/wifi/config.conf)
systemctl start wifi-daemon
sleep 5
echo END-$(grep carplay_ssid /rw_data/wifi/config.conf)-pid-$(pidof wifi_daemon)
