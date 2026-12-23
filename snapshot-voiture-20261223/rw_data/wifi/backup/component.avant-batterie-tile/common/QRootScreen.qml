import QtQuick 2.0
import "../common"
import HMIEVENTS 1.0

Item {
    id: root
    property bool isOnTop: false
    property bool isEnable: true // for other component to use.
    enabled: isEnable

    MouseArea{
        anchors.fill: parent
        z:1000
        propagateComposedEvents: true
        onPressed: {
            mouse.accepted = false
        }
        onReleased: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
        }
    }

    Component.onCompleted: {
    }
    Component.onDestruction: {
    }
}
