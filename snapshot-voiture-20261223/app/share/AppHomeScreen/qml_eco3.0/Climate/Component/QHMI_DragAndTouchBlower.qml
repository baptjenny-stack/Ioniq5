import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: root
    width: is_MTC ? 521 : 701
    height: 390
    property bool is_MTC: false
    property int retValue: 0
    property bool checkPress: true

    signal valueChange()
    signal buttonRelease()
    signal buttonPress()

    function angle(x) {
//        console.log("[KURT] X = " + x)
        if(x > root.width) return

        var mValue = 71+19
        var rValue = mValue

        if( x <= rValue ) {
            retValue = 2
        }else if( x >= rValue && x < (rValue+mValue) ) {
            retValue = 3
        }else if( x >= (rValue+mValue) && x < (rValue+(mValue*2)) ) {
            retValue = 4
        }else if( x >= (rValue+(mValue*2)) && x < (rValue+(mValue*3)) ) {
            retValue = 5
        }else if( x >= (rValue+(mValue*3)) && x < (rValue+(mValue*4)) ) {
            retValue = 6
        }else if( x >= (rValue+(mValue*4)) && x < (rValue+(mValue*5)) ) {
            retValue = 7
        }else if( x >= (rValue+(mValue*5)) && x < (rValue+(mValue*6)) ) {
            retValue = 8
        }else if( x >= (rValue+(mValue*6)) && x < (rValue+(mValue*7)) ) {
            retValue = 9
        }

        valueChange()
//        console.log("[KURT] retValue = " + retValue)
    }

    MouseArea {
        id: area_blower
        anchors.fill: parent
        propagateComposedEvents: true
        onClicked: {
            angle(mouse.x)
        }

        onPressed: {
            checkPress = true;
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonPress()
                angle(mouse.x)
                if (!timerBlower.running && checkPress) {
                    timerBlower.start()
                }
        }
        onReleased: {
            if(checkPress){
                timerBlower.stop()
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonRelease()
            }
        }
    }
    Timer {
        id: timerBlower
        interval: 5; running: false; repeat: true
        onTriggered: {
            if (area_blower.enabled && area_blower.pressed) {
                angle(area_blower.mouseX)
            }
        }
    }
}
