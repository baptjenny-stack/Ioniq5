import QtQuick 2.0
import "../common"
import HMIEVENTS 1.0

Item {
    /******************************************************************************
      ID
      *****************************************************************************/
    id: root

    property bool isOnTop: false

    property bool isScreenReady: false  // For prevent multiple touch for internal transition
    property bool isEnabled: true
    enabled: isScreenReady && isEnabled

    /******************************************************************************
      Signal(s)
      *****************************************************************************/

    function _DLT_HIGH(){
        var dataLog = ""
        for(var cnt = 0; cnt < arguments.length; cnt++){
            dataLog += " -> "+arguments[cnt]
        }
        dataLog = "[3]" + "QML: >>> " + dataLog
        console.log(dataLog)
    }

    MouseArea{
        anchors.fill: parent
        z:1000
        propagateComposedEvents: true
        onPressed: {
            //QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MOVE_FOCUS_STATE_TO_THIS_APP)
            mouse.accepted = false
        }
    }

    Timer {
        id: timerDelayScreenReady
        interval: 150
        repeat: false
        onTriggered: {
            isScreenReady = true;
            AppHomeModel.disableTouch = false
        }
    }

    Component.onCompleted: {
        timerDelayScreenReady.start()
        AppHomeModel.disableTouch = true
    }
    Component.onDestruction: {
        isScreenReady = false;
    }
}
