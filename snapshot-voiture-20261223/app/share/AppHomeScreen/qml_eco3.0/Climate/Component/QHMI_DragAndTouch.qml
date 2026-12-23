import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: root
    width: is_MTC ? 501 : 276
    height: is_MTC ? 51 : 100
    property real d_width: is_MTC ? 501 : 276
    property real d_hight: is_MTC ? 51 : 100

    property int angleValue: 0
    property bool checkPress: true
    property int coordX: 0

    property bool mountEnable: true
    property bool is_MTC: false

    signal valueChange()
    signal buttonRelease()
    signal buttonPress()

    function angle(x) {
//        console.log("[KURT] X = " + x)
        var mPoint = d_width / 2
        var mValue = 12  // one step = 12 px
        var rValue = 0


        // ATC
        if(!is_MTC)
        {
            rValue = 16 // step center

            //temp -
            if(x < mPoint)
            {
                if(x >= mPoint - mValue/2){
                    angleValue = rValue
                }else if((x >= (mPoint - (mValue + mValue/2))) && (x < (mPoint - mValue/2))){
                    angleValue = rValue - 1
                }else if((x >= (mPoint - (mValue*2 + mValue/2))) && (x < (mPoint - (mValue + mValue/2)))){
                    angleValue = rValue - 2
                }else if((x >= (mPoint - (mValue*3 + mValue/2))) && (x < (mPoint - (mValue*2 + mValue/2)))){
                    angleValue = rValue - 3
                }else if((x >= (mPoint - (mValue*4 + mValue/2))) && (x < (mPoint - (mValue*3 + mValue/2)))){
                    angleValue = rValue - 4
                }else if((x >= (mPoint - (mValue*5 + mValue/2))) && (x < (mPoint - (mValue*4 + mValue/2)))){
                    angleValue = rValue - 5
                }else if((x >= (mPoint - (mValue*6 + mValue/2))) && (x < (mPoint - (mValue*5 + mValue/2)))){
                    angleValue = rValue - 6
                }else if((x >= (mPoint - (mValue*7 + mValue/2))) && (x < (mPoint - (mValue*6 + mValue/2)))){
                    angleValue = rValue - 7
                }else if((x >= (mPoint - (mValue*8 + mValue/2))) && (x < (mPoint - (mValue*7 + mValue/2)))){
                    angleValue = rValue - 8
                }else if((x >= (mPoint - (mValue*9 + mValue/2))) && (x < (mPoint - (mValue*8 + mValue/2)))){
                    angleValue = rValue - 9
                }else if((x >= (mPoint - (mValue*10 + mValue/2))) && (x < (mPoint - (mValue*9 + mValue/2)))){
                    angleValue = rValue - 10
                }else if((x >= (mPoint - (mValue*11 + mValue/2))) && (x < (mPoint - (mValue*10 + mValue/2)))){
                    angleValue = rValue - 11
                }
            }
            else{
                if(x <= mPoint + mValue/2){
                    angleValue = rValue
                }else if( (x <= (mPoint + mValue + mValue/2)) && (x > (mPoint + mValue/2)) ){
                    angleValue = rValue + 1
                }else if( (x <= (mPoint + mValue*2 + mValue/2)) && (x > (mPoint + mValue + mValue/2)) ){
                    angleValue = rValue + 2
                }else if( (x <= (mPoint + mValue*3 + mValue/2)) && (x > (mPoint + mValue*2 + mValue/2)) ){
                    angleValue = rValue + 3
                }else if( (x <= (mPoint + mValue*4 + mValue/2)) && (x > (mPoint + mValue*3 + mValue/2)) ){
                    angleValue = rValue + 4
                }else if( (x <= (mPoint + mValue*5 + mValue/2)) && (x > (mPoint + mValue*4 + mValue/2)) ){
                    angleValue = rValue + 5
                }else if( (x <= (mPoint + mValue*6 + mValue/2)) && (x > (mPoint + mValue*5 + mValue/2)) ){
                    angleValue = rValue + 6
                }else if( (x <= (mPoint + mValue*7 + mValue/2)) && (x > (mPoint + mValue*6 + mValue/2)) ){
                    angleValue = rValue + 7
                }else if( (x <= (mPoint + mValue*8 + mValue/2)) && (x > (mPoint + mValue*7 + mValue/2)) ){
                    angleValue = rValue + 8
                }else if( (x <= (mPoint + mValue*9 + mValue/2)) && (x > (mPoint + mValue*8 + mValue/2)) ){
                    angleValue = rValue + 9
                }else if( (x <= (mPoint + mValue*10 + mValue/2)) && (x > (mPoint + mValue*9 + mValue/2)) ){
                    angleValue = rValue + 10
                }else if( (x <= (mPoint + mValue*11 + mValue/2)) && (x > (mPoint + mValue*10 + mValue/2)) ){
                    angleValue = rValue + 11
                }
            }



        }
        else
        {
            // MTC
            mValue = 80
            rValue = 4

            // temp -
            if(x < mPoint)
            {
                if( x >= (mPoint - mValue) ) {
                    angleValue = rValue
                }else if( (x >= (mPoint - mValue*2)) && (x < (mPoint - mValue)) ) {
                    angleValue = rValue - 1
                }else if( (x >= (mPoint - mValue*3)) && (x < (mPoint - mValue*2)) ) {
                    angleValue = rValue - 2
                }
            }

            // temp +
            if(x > mPoint)
            {
                if( x <= (mPoint + mValue) ) {
                    angleValue = rValue + 1
                }else if( (x <= (mPoint + mValue*2)) && (x > (mPoint + mValue)) ) {
                    angleValue = rValue + 2
                }else if( (x <= (mPoint + mValue*3)) && (x > (mPoint + mValue*2)) ) {
                    angleValue = rValue + 3
                }
            }
        }
        coordX = x
        valueChange()
        console.log("[KURT] angleValue = " + angleValue)
    }

    MouseArea {
        id: cir_temp
        anchors.fill: parent
        propagateComposedEvents: true
        enabled: mountEnable
        onClicked: {
            if(mouse.x > 0 && mouse.x <= d_width) {
                angle(mouse.x)
            }
        }

        onPressed: {
            checkPress = true;
            if(mouse.x > 0 && mouse.x <= d_width) {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonPress()
                angle(mouse.x)
                if (!timerCirTemp.running && checkPress) {
                    timerCirTemp.start()
                }
            } else {
                checkPress = false;
            }
        }

        onReleased: {
            if(checkPress){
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
                if(cir_temp.mouseX > 0 && cir_temp.mouseX <= d_width) {
                    angle(cir_temp.mouseX)
                }
            }
        }
    }
}
