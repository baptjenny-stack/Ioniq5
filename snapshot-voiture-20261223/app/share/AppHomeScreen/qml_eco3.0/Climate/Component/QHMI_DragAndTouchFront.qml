import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: root
    property var cir_height: root.height

    property int angleValue: 0
    property bool checkPress: true
    property int coordY: 0
    property bool mountEnable: true

    signal valueChange()
    signal buttonRelease()
    signal buttonPress()

    function angle(y) {
//        console.log("[KURT] Y = " + y)
        var mPoint = heightSlide/2%stepPixel == 0 ? heightSlide/2 : (heightSlide-stepPixel)/2
        var mValue = stepPixel
        var level = stepSlide%2 == 0 ? (stepSlide)/2 +subLevel : (stepSlide-1)/2+subLevel
//        console.log("level check"+level)
        // temp +
        if(y > mPoint) {
            if( y <= (mPoint + mValue) ) {
                angleValue = level
            }else if( (y <= (mPoint + mValue*2)) && (y > (mPoint + mValue)) ) {
                angleValue = level - 1
            }else if( (y <= (mPoint + mValue*3)) && (y > (mPoint + mValue*2)) ) {
                angleValue = level - 2
            }else if( (y <= (mPoint + mValue*4)) && (y > (mPoint + mValue*3)) ) {
                angleValue = level - 3
            }else if( (y <= (mPoint + mValue*5)) && (y > (mPoint + mValue*4)) ) {
                angleValue = level - 4
            }else if( (y <= (mPoint + mValue*6)) && (y > (mPoint + mValue*5)) ) {
                angleValue = level - 5
            }else if( (y <= (mPoint + mValue*7)) && (y > (mPoint + mValue*6)) ) {
                angleValue = level - 6
            }else if( (y <= (mPoint + mValue*8)) && (y > (mPoint + mValue*7)) ) {
                angleValue = level - 7
            }else if( (y <= (mPoint + mValue*9)) && (y > (mPoint + mValue*8)) ) {
                angleValue = level - 8
            }else if( (y <= (mPoint + mValue*10)) && (y > (mPoint + mValue*9)) ) {
                angleValue = level - 9
            }else if( (y <= (mPoint + mValue*11)) && (y > (mPoint + mValue*10)) ) {
                angleValue = level - 10
            }else if( (y <= (mPoint + mValue*12)) && (y > (mPoint + mValue*11)) ) {
                angleValue = level - 11
            }else if( (y <= (mPoint + mValue*13)) && (y > (mPoint + mValue*12)) ) {
                angleValue = level - 12
            }else if( (y <= (mPoint + mValue*14)) && (y > (mPoint + mValue*13)) ) {
                angleValue = level - 13
            }else if( (y <= (mPoint + mValue*15)) && (y > (mPoint + mValue*14)) ) {
                angleValue = level - 14
            }else if( (y <= (mPoint + mValue*16)) && (y > (mPoint + mValue*15)) ) {
                angleValue = level - 15
            }else if( (y <= (mPoint + mValue*17)) && (y > (mPoint + mValue*16)) ) {
                angleValue = level - 16
            }
        }

        // temp +
        if(y < mPoint) {
            if( y >= (mPoint - mValue) ) {
                angleValue = level + 1
            }else if( (y >= (mPoint - mValue*2)) && (y < (mPoint - mValue)) ) {
                angleValue = level + 2
            }else if( (y >= (mPoint - mValue*3)) && (y < (mPoint - mValue*2)) ) {
                angleValue = level + 3
            }else if( (y >= (mPoint - mValue*4)) && (y < (mPoint - mValue*3)) ) {
                angleValue = level + 4
            }else if( (y >= (mPoint - mValue*5)) && (y < (mPoint - mValue*4)) ) {
                angleValue = level + 5
            }else if( (y >= (mPoint - mValue*6)) && (y < (mPoint - mValue*5)) ) {
                angleValue = level + 6
            }else if( (y >= (mPoint - mValue*7)) && (y < (mPoint - mValue*6)) ) {
                angleValue = level + 7
            }else if( (y >= (mPoint - mValue*8)) && (y < (mPoint - mValue*7)) ) {
                angleValue = level + 8
            }else if( (y >= (mPoint - mValue*9)) && (y < (mPoint - mValue*8)) ) {
                angleValue = level + 9
            }else if( (y >= (mPoint - mValue*10)) && (y < (mPoint - mValue*9)) ) {
                angleValue = level + 10
            }else if( (y >= (mPoint - mValue*11)) && (y < (mPoint - mValue*10)) ) {
                angleValue = level + 11
            }else if( (y >= (mPoint - mValue*12)) && (y < (mPoint - mValue*11)) ) {
                angleValue = level + 12
            }else if( (y >= (mPoint - mValue*13)) && (y < (mPoint - mValue*12)) ) {
                angleValue = level + 13
            }else if( (y >= (mPoint - mValue*14)) && (y < (mPoint - mValue*13)) ) {
                angleValue = level + 14
            }else if( (y >= (mPoint - mValue*15)) && (y < (mPoint - mValue*14)) ) {
                angleValue = level + 15
            }else if( (y >= (mPoint - mValue*16)) && (y < (mPoint - mValue*15)) ) {
                angleValue = level + 16
            }
        }
        coordY = y
        valueChange()
//        console.log("[KURT] angleValue = " + angleValue)
    }
    function sendEvtKey(){
        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
        buttonPress()
        if (!timerCirTemp.running && checkPress) {
            timerCirTemp.start()
        }
    }
    MouseArea {
        id: cir_temp
        anchors.fill: parent
        propagateComposedEvents: true
        enabled: mountEnable
        onClicked: {
            if(mouse.y-margintopSlide > 0 && mouse.y <= cir_height-margintopSlide) {
                angle(mouse.y-margintopSlide)
            }
        }

        onPressed: {
//            console.log("[KURT] angleValue " + angleValue)
            checkPress = true;
            if(mouse.y-margintopSlide > 0 && mouse.y <= cir_height-margintopSlide) {
                angle(mouse.y-margintopSlide)
                sendEvtKey()

            }
            else if(mouse.y < margintopSlide && mouse.y > margintopSlide-28){
                angle(0)
                sendEvtKey()
            }
            else if(mouse.y > heightSlide + margintopSlide && mouse.y < heightSlide + margintopSlide+28){
                angle(heightSlide)
                sendEvtKey()
            }else {
                checkPress = false;
            }
        }

        onReleased: {
//            console.log("[KURT] angleValue = " + coordY)
            if(checkPress){
                if(mouse.y < margintopSlide ){
                    angle(0)
                }
                else if(mouse.y > heightSlide + margintopSlide){
                    angle(heightSlide)
                }
                timerCirTemp.stop()
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonRelease()
            }
        }
    }

    Timer {
        id: timerCirTemp
        interval: 5; running: false; repeat: true
        onTriggered: {
            if (cir_temp.enabled && cir_temp.pressed) {
                if(cir_temp.mouseY-margintopSlide > 0 && cir_temp.mouseY <= cir_height-margintopSlide) {
                    angle(cir_temp.mouseY-margintopSlide)
                }else{
                    if(cir_temp.mouseY < margintopSlide ){
                        angle(0)
                    }else if(cir_temp.mouseY > (heightSlide + margintopSlide)){
                        angle(heightSlide)
                    }
                }
            }
        }
    }
}
