#!/bin/sh
# Test statique qmlscene du candidat WifiPage natif (aucune ecriture dans /app)
D=/rw_data/wifi/test-native
SRC=/app/share/AppHomeScreen/qml_eco3.0/component
rm -rf $D/HomeScreen $D/component $D/stubs
mkdir -p $D/HomeScreen $D/component/common $D/stubs/HMIEVENTS $D/stubs/AppHome_Enum
for f in $SRC/*; do ln -s "$f" "$D/component/$(basename $f)"; done
for f in $SRC/common/*; do ln -s "$f" "$D/component/common/$(basename $f)"; done
rm -f $D/component/WifiButton.qml $D/component/WifiSwitch.qml
cp $D/cand/WifiButton.qml $D/component/WifiButton.qml
cp $D/cand/WifiSwitch.qml $D/component/WifiSwitch.qml
cat > $D/stubs/HMIEVENTS/qmldir << 'EOF'
module HMIEVENTS
singleton HMIEVENTS 1.0 HMIEVENTS.qml
EOF
cat > $D/stubs/HMIEVENTS/HMIEVENTS.qml << 'EOF'
pragma Singleton
import QtQuick 2.0
QtObject {
    property int evt_goto: 1
    property int evt_home_sound_beep_play: 2
    property int evt_main_list_itemclicked: 3
}
EOF
cat > $D/stubs/AppHome_Enum/qmldir << 'EOF'
module AppHome_Enum
singleton AppHome_Enum 1.0 AppHome_Enum.qml
EOF
cat > $D/stubs/AppHome_Enum/AppHome_Enum.qml << 'EOF'
pragma Singleton
import QtQuick 2.0
QtObject {
    property int list_all_menus: 10
}
EOF
cat > $D/HomeScreen/TestWifiPage.qml << 'EOF'
import QtQuick 2.0
Rectangle {
    width: 1920; height: 720
    visible: false
    color: "#E8ECEF"
    WifiPage {
        id: wp
        x: 0; y: 90; width: 1920; height: 630
    }
    Timer { interval: 4000; running: true; repeat: false
        onTriggered: {
            console.log("WIFITEST currentTab=" + wp.currentTab + " serviceOk=" + wp.serviceOk
                        + " pageNight=" + wp.pageNight + " mode=" + wp.mode)
            Qt.quit()
        } }
}
EOF
cp $D/cand/WifiPage.qml $D/HomeScreen/WifiPage.qml
cd $D/HomeScreen
/usr/bin/qt5/qmlscene -platform offscreen -I $D/stubs TestWifiPage.qml > $D/test.log 2>&1 &
PID=$!
sleep 12
kill -9 $PID 2>/dev/null
echo "=== erreurs pertinentes (filtrees) ==="
grep -iE "error|warning|WifiPage|TestWifi|WIFITEST|syntax" $D/test.log | grep -vE "DEVICE_HEIGHT|AppHomeModel|ConstantModel|HomeThemeHelper|GL|OpenGL|libEGL" | head -30
echo "=== dernieres lignes du log ==="
tail -6 $D/test.log
echo "=== fin ==="
