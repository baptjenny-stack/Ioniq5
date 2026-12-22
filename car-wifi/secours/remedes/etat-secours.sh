#!/bin/sh
# ETAT SECOURS — diagnostic complet en une commande, lisible sur la console
echo "== ETAT SECOURS $(date) =="
echo "-- boot : $(uptime)"
echo "-- services cles (active attendu partout sauf mof=active) :"
for s in aa-boot wifi-daemon rescue-http mof connman; do
    echo "  $s : $(systemctl is-active $s 2>/dev/null)"
done
echo "-- wifi_daemon (bit exec ! doit contenir x) :"
ls -la /rw_data/wifi/wifi_daemon 2>/dev/null
echo "-- wifi mode : $(grep -E '^mode' /rw_data/wifi/config.conf 2>/dev/null | head -1)"
echo "-- wlan0 :"
ip addr show wlan0 2>/dev/null | grep inet | sed 's/^/    /'
echo "-- 4G :"
ip addr show rmnet_usb0 2>/dev/null | grep inet | sed 's/^/    rmnet0 /'
ip addr show rmnet_usb1 2>/dev/null | grep inet | sed 's/^/    rmnet1 /'
echo "-- MOF sante (zombie si threads < 8 ou files mof = 0) :"
MP=$(ps aux 2>/dev/null | grep MOFManager | grep -v grep | awk '{print $2}' | head -1)
echo "  MOFManager PID=$MP threads=$(ls /proc/$MP/task 2>/dev/null | wc -l)"
echo "  files mqueue mof : $(ls /dev/mqueue/ 2>/dev/null | grep -c mof)"
echo "-- disque /rw_data : $(df -h /rw_data 2>/dev/null | tail -1 | awk '{print $4 " libres — " $5 " utilise"}')"
DUSE=$(df /rw_data 2>/dev/null | tail -1 | awk '{print $5}' | tr -d '%')
if [ "${DUSE:-0}" -ge 85 ] 2>/dev/null; then
    echo "  ALERTE DISQUE : /rw_data a ${DUSE}% (>=85%) — hygiene requise (voir LISEZ-MOI)"
fi
echo "-- garde exec aa-boot.sh : md5 $(md5sum /rw_data/aa/bin/aa-boot.sh 2>/dev/null | cut -c1-8) (attendu e963e002)"
echo "-- dernier verdict rescue : $(cat /rw_data/wifi/rescue/last-verdict 2>/dev/null)"
echo "== FIN ETAT =="
