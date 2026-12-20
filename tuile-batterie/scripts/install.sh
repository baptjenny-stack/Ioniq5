#!/bin/bash
# install.sh — tuile + sous-menu Batterie Ioniq 5 (etat final V1)
# 1) construit une zone de test /tmp/tuile_test et lance qmlscene offscreen
#    (verrou anti-ecran-noir : 0 erreur propre exige)
# 2) demande confirmation GO
# 3) sauvegarde (.avant-install), archive puis retire la tuile battery
#    SCOURGE (.supprime-install), pousse les fichiers (page, lanceur, tuile,
#    battmon), verifie les md5, remonte en read-only et relance l'UI par
#    kill -15 (jamais killall)
#
# Usage : ./scripts/install.sh
# Prerequis : bash + ssh ; etre sur le wifi de la voiture ou son hotspot.
# La voiture doit avoir le daemon batterie SCOURGE (127.0.0.1:8088).
set -e
HERE="$(cd "$(dirname "$0")/.." && pwd)"
KH="$(mktemp)"; rm -f "$KH"; touch "$KH"; chmod 600 "$KH"
K="-p 2222 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=$KH -o ConnectTimeout=8"
DST=/app/share/AppHomeScreen/qml_eco3.0
Z=/tmp/tuile_test
QMLSCENE=/usr/bin/qt5/qmlscene

H=""
for h in car@192.168.1.228 car@10.10.0.1; do
    echo "== test $h ..."
    if ssh $K $h 'echo ok' >/dev/null 2>&1; then H=$h; break; fi
done
[ -n "$H" ] || { echo "Voiture injoignable (wifi 192.168.1.228 et hotspot 10.10.0.1)"; exit 1; }
echo "Voiture joignable : $H"

echo "== 1. zone de test =="
ssh $K $H "rm -rf $Z && mkdir -p $Z/HomeScreen $Z/component/battmon $Z/imports/HMIEVENTS $Z/imports/AppHome_Enum && \
  ln -sfn $DST/imports/* $Z/imports/ 2>/dev/null || true; \
  for f in $DST/component/*; do b=\$(basename \$f); [ \$b = battmon ] && continue; ln -sfn \$f $Z/component/\$b; done; \
  for f in $DST/component/battmon/*; do b=\$(basename \$f); [ \$b = BattMon.qml ] && continue; ln -sfn \$f $Z/component/battmon/\$b; done; \
  for f in $DST/HomeScreen/*; do b=\$(basename \$f); { [ \$b = BatteriePage.qml ] || [ \$b = QHMI_HomeScreenMain_Advanced.qml ]; } && continue; ln -sfn \$f $Z/HomeScreen/\$b; done; \
  echo zone_ok"

echo "== 2. push fichiers a tester (un seul flux tar) =="
tar czf - -C "$HERE/qml" HomeScreen/BatteriePage.qml HomeScreen/QHMI_HomeScreenMain_Advanced.qml component/BatterieTile.qml component/battmon \
 | ssh $K $H "tar xzf - -C $Z"

echo "== 3. qmlscene offscreen : BatteriePage =="
ssh $K $H "cd $Z && QT_QPA_PLATFORM=offscreen $QMLSCENE -platform offscreen -I $Z/imports $Z/HomeScreen/BatteriePage.qml > /tmp/tuile_page.log 2>&1; true"
ssh $K $H "grep '$Z' /tmp/tuile_page.log | grep -v 'is not installed' > /tmp/tuile_err.txt; cat /tmp/tuile_err.txt; true"
ERR=$(ssh $K $H "cat /tmp/tuile_err.txt")
if [ -n "$ERR" ]; then
    echo "ECRAN NOIR POTENTIEL : erreurs propres detectees, injection annulee."; exit 1
fi

echo "== 4. qmlscene offscreen : BatterieTile =="
ssh $K $H "cd $Z && QT_QPA_PLATFORM=offscreen $QMLSCENE -platform offscreen -I $Z/imports $Z/component/BatterieTile.qml > /tmp/tuile_tile.log 2>&1; true"
ssh $K $H "grep '$Z' /tmp/tuile_tile.log | grep -v 'is not installed' > /tmp/tuile_err.txt; cat /tmp/tuile_err.txt; true"
ERR=$(ssh $K $H "cat /tmp/tuile_err.txt")
if [ -n "$ERR" ]; then
    echo "ECRAN NOIR POTENTIEL : erreurs propres detectees, injection annulee."; exit 1
fi
echo "Test offscreen OK (seul le bruit usine HMIEVENTS/AppHome_Enum/OpenGL est present)."

echo
printf "== Taper GO pour injecter (autre chose = annuler) : "
read -r GO
[ "$GO" = "GO" ] || { echo "Annule."; exit 0; }

echo "== 5. backups + archivage battery SCOURGE + remount rw =="
ssh $K $H "mount -o remount,rw / && mkdir -p /rw_data/wifi/backup && \
  for f in HomeScreen/QHMI_HomeScreenMain_Advanced.qml HomeScreen/BatteriePage.qml component/BatterieTile.qml component/battmon/BattMon.qml component/battmon/qmldir component/battmon/ioniq5_model_small.png component/battmon/ioniq5_wire_bg.png; do \
    b=$DST/\$f; [ -e \$b ] || continue; t=/rw_data/wifi/backup/\$(basename \$f).avant-install; [ -e \$t ] || cp \$b \$t; \
  done; \
  if [ -e $DST/component/BatteryTile.qml ]; then cp $DST/component/BatteryTile.qml /rw_data/wifi/backup/BatteryTile.qml.supprime-install; rm -f $DST/component/BatteryTile.qml; echo 'battery SCOURGE (tuile) archivee et retiree'; fi; \
  if [ -e $DST/HomeScreen/BatteryPage.qml ]; then cp $DST/HomeScreen/BatteryPage.qml /rw_data/wifi/backup/BatteryPage.qml.supprime-install; rm -f $DST/HomeScreen/BatteryPage.qml; echo 'battery SCOURGE (page) archivee et retiree'; fi; \
  if [ -d /app/share/AppHomeScreen/battery ]; then cp -r /app/share/AppHomeScreen/battery /rw_data/wifi/backup/battery-icons.supprime-install; rm -rf /app/share/AppHomeScreen/battery; echo 'battery SCOURGE (icones) archivees et retirees'; fi; \
  md5sum /rw_data/wifi/backup/*.avant-install"

echo "== 6. push + verif md5 + remount ro =="
tar czf - -C "$HERE/qml" HomeScreen/BatteriePage.qml HomeScreen/QHMI_HomeScreenMain_Advanced.qml component/BatterieTile.qml component/battmon \
 | ssh $K $H "tar xzf - -C $DST && chmod 644 $DST/HomeScreen/BatteriePage.qml $DST/HomeScreen/QHMI_HomeScreenMain_Advanced.qml $DST/component/BatterieTile.qml $DST/component/battmon/BattMon.qml $DST/component/battmon/qmldir $DST/component/battmon/ioniq5_model_small.png $DST/component/battmon/ioniq5_wire_bg.png && sync && mount -o remount,ro / && md5sum $DST/HomeScreen/BatteriePage.qml $DST/HomeScreen/QHMI_HomeScreenMain_Advanced.qml $DST/component/BatterieTile.qml $DST/component/battmon/BattMon.qml $DST/component/battmon/qmldir $DST/component/battmon/ioniq5_model_small.png $DST/component/battmon/ioniq5_wire_bg.png"
echo "-- md5 locaux attendus --"
md5sum "$HERE"/qml/HomeScreen/BatteriePage.qml "$HERE"/qml/HomeScreen/QHMI_HomeScreenMain_Advanced.qml "$HERE"/qml/component/BatterieTile.qml \
       "$HERE"/qml/component/battmon/BattMon.qml "$HERE"/qml/component/battmon/qmldir \
       "$HERE"/qml/component/battmon/ioniq5_model_small.png "$HERE"/qml/component/battmon/ioniq5_wire_bg.png

echo "== 7. redemarrage UI (kill -15 uniquement) =="
ssh $K $H "kill -15 \$(ps | grep AppHomeScreen | grep -v grep | awk '{print \$1}') && echo UI_RELANCEE"

echo "== 8. a verifier a l'ecran =="
echo "- pas d'ecran noir, tuile Batterie presente (a la place de battery SCOURGE)"
echo "- ouvrir la page : graphe T°, session, cout, pastille preheat toujours visible"
echo "- jour : fond filaire visible, boxes blanches translucides"
echo "- nuit : fond masque, boxes et boutons en gris (pas de blanc eblouissant)"
echo "- en charge AC : estimés 80/100 % qui descendent en continu + heure de fin"
echo "- pendant un preheat actif : ETA 'consigne 21 °C dans ...' sur la ligne du graphe T°"

ssh $K $H "rm -rf $Z /tmp/tuile_page.log /tmp/tuile_tile.log /tmp/tuile_err.txt" || true
echo "Nettoyage /tmp fait. Termine."
