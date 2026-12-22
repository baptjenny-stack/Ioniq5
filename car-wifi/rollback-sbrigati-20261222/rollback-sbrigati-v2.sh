#!/bin/sh
# ROLLBACK SBRIGATI v2 - 22/12 - retablit l'etat d'avant 16:13 le 21/12
# PRINCIPE : tout restaurer depuis les backups verifies, SAUF le cache SMACK.
# EXCEPTION DOCUMENTEE (a ne PAS supprimer) :
#   /etc/smack_setup.sh  = cache SBRIGATI mais il porte l'override permissif SINON
#     (apply_bringup_override -> bringup-switch=1) requis pour SSH / IONIQ Control /
#     CarPlay sans fil. Le supprimer = SMACK enforcing + plus d'etiquetage /dev au
#     boot => SSH et CarPlay morts. Il reste LA SEULE trace SBRIGATI conservee.
#   /rw_data/.fastboot_v1 (stamp du cache) et /etc/smack_permissive (SCOURGE, pas
#     SBRIGATI) restent aussi.
L=/rw_data/rollback-sbrigati-20261222.log
exec > "$L" 2>&1
echo "== ROLLBACK SBRIGATI v2 $(date) =="
B=/rw_data/fastboot-backup/manual-tier2-20261221
S=/rw_data/sbrigati-avant-tier1-20261220
A=/rw_data/fastboot-backup/avant-rollback-sbrigati-20261222

mount -o remount,rw / || { echo FATAL-REMOUNT; exit 1; }
trap 'mount -o remount,ro / 2>/dev/null' EXIT

echo "== 0. snapshot de l'etat SBRIGATI actuel (retour arriere possible) =="
mkdir -p "$A"
tar czf "$A/unites-sbrigati.tar.gz" -C / lib/systemd/system lib/systemd/system-generators 2>/dev/null
cp -p /etc/systemd/system/fastboot-ui-ready.service "$A/fastboot-ui-ready.service" 2>/dev/null
cp -p /app/bin/AppLauncher.sh "$A/AppLauncher.sh.sbrigati" 2>/dev/null
cp -p /rw_data/dlt/dlt.conf "$A/dlt.conf.sbrigati" 2>/dev/null
cp -p /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml "$A/" 2>/dev/null
cp -p /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/Screen_HomeScreen_Widget_Advanced.qml "$A/" 2>/dev/null
( cd /app && tar czf "$A/plugins-sbrigati.tar.gz" \
  plugins/CCSSportsWidget/CCSSportsWidget.pluginspec \
  plugins/DriverTalkWidget/DriverTalkWidget.pluginspec \
  plugins/PHEVVehicleOSDWidget/PHEVVehicleOSDWidget.pluginspec \
  plugins/WorldCupWidget/WorldCupWidget.pluginspec \
  plugins/OlympicsWidget/OlympicsWidget.pluginspec \
  plugins/NModeAwWidget/NModeAwWidget.pluginspec 2>/dev/null )
cp -p /etc/smack_setup.sh "$A/smack_setup.sh.cache-sbrigati" 2>/dev/null
echo "snapshot SBRIGATI : $(ls "$A" | wc -l) entrees dans $A"

echo "== 1. Tier2 : unites systemd d'origine (tar 21/12, md5 verifie) =="
tar xzf "$B/units-orig.tar.gz" -C /lib/systemd/system
for f in $(tar tzf "$B/units-orig.tar.gz"); do chmod 644 "/lib/systemd/system/$f"; done
echo "unites restaurees : $(tar tzf "$B/units-orig.tar.gz" | wc -l)"

echo "== 2. Tier2 : generateurs d'origine =="
tar xzf "$B/generators-orig.tar.gz" -C /lib/systemd/system-generators
for g in $(tar tzf "$B/generators-orig.tar.gz"); do chmod 755 "/lib/systemd/system-generators/$g"; done
echo "generateurs restaures : $(tar tzf "$B/generators-orig.tar.gz" | wc -l)"
echo "-- auto-verif generateurs (double extraction + cmp) --"
rm -rf /tmp/gendouble && mkdir -p /tmp/gendouble
tar xzf "$B/generators-orig.tar.gz" -C /tmp/gendouble
for g in $(tar tzf "$B/generators-orig.tar.gz"); do
  cmp -s "/lib/systemd/system-generators/$g" "/tmp/gendouble/$g" || echo "ECART GENERATEUR: $g"
done
rm -rf /tmp/gendouble

echo "== 3. Tier1 : fichiers App/UI d'origine (snapshot 20/12) =="
cp "$S/AppLauncher.sh" /app/bin/AppLauncher.sh && chown root:root /app/bin/AppLauncher.sh && chmod 755 /app/bin/AppLauncher.sh
cp "$S/dlt.conf" /rw_data/dlt/dlt.conf && chown root:root /rw_data/dlt/dlt.conf && chmod 644 /rw_data/dlt/dlt.conf
/sbin/chsmack -a "App::upgrade" /rw_data/dlt/dlt.conf 2>/dev/null && echo "dlt.conf : label App::upgrade applique" || echo "dlt.conf : label NON applique (chsmack ?)"
cp "$S/QHMI_HomeScreenMain_Advanced.qml" /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml && chown root:root /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml && chmod 644 /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/QHMI_HomeScreenMain_Advanced.qml
cp "$S/Screen_HomeScreen_Widget_Advanced.qml" /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/Screen_HomeScreen_Widget_Advanced.qml && chown root:root /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/Screen_HomeScreen_Widget_Advanced.qml && chmod 644 /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/Screen_HomeScreen_Widget_Advanced.qml
for spec in CCSSportsWidget:755 DriverTalkWidget:755 PHEVVehicleOSDWidget:644 WorldCupWidget:755 OlympicsWidget:644 NModeAwWidget:755; do
  p=${spec%%:*} ; m=${spec##*:}
  cp "$S/plugins_${p}.pluginspec" "/app/plugins/$p/$p.pluginspec" && chown root:root "/app/plugins/$p/$p.pluginspec" && chmod "$m" "/app/plugins/$p/$p.pluginspec" && echo "pluginspec $p : $m OK"
done

echo "== 4. Effacement des traces SBRIGATI =="
rm -f /etc/systemd/system/fastboot-ui-ready.service
rm -f /rw_data/applaunch-config.json
rm -rf /rw_data/SBRIGATI
echo "gate + applaunch-config + repo : supprimes"
echo "CONSERVES (exception documentee) : /etc/smack_setup.sh + /rw_data/.fastboot_smack_v1 + /etc/smack_permissive"

echo "== 5. VERIFICATION =="
echo "-- md5 unites d'origine (attendu 27/27 OK) --"
( cd /lib/systemd/system && md5sum -c "$B/md5-originaux.txt" ) || echo "ECHEC md5-unites"
echo "-- md5 Tier1 vs avant-SBRIGATI --"
md5sum -c "$S/md5-avant.txt" || echo "ECHEC md5-tier1"
echo "-- refs gate restantes (attendu 0) --"
grep -rl fastboot-ui-ready /lib/systemd/system/ /etc/systemd/system/ 2>/dev/null | wc -l
echo "-- gate absente --"; ls /etc/systemd/system/fastboot-ui-ready.service 2>&1 || true
echo "-- repo absent --"; ls /rw_data/SBRIGATI 2>&1 || true
echo "-- label dlt.conf --"; /sbin/chsmack /rw_data/dlt/dlt.conf 2>&1
echo "-- conserves SMACK (doivent exister) --"; ls -la /etc/smack_setup.sh /rw_data/.fastboot_smack_v1 /etc/smack_permissive 2>&1
echo "-- daemon-reload (best effort, sinon au reboot) --"
systemctl daemon-reload 2>&1 || echo "daemon-reload reporte au reboot (normal)"

mount -o remount,ro / 2>/dev/null || true
echo "== ROLLBACK v2 TERMINE $(date) =="
echo "== PROCHAIN REBOOT = etat d'avant SBRIGATI (16:13 le 21/12) ="
