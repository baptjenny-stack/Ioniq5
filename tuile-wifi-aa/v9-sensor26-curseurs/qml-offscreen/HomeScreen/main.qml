import QtQuick 2.0
Rectangle {
    width: 1920
    height: 720
    color: "#101418"
    WifiPage { anchors.fill: parent }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: {} }
}
