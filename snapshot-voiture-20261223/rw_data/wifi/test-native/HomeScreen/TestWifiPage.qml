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
