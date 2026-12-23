import QtQuick 2.1
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../../component/common"

Item{
    width: 105
    height: 330
    property int levelTemp: isTempDragging || isWaitingForFeedback ? tempLevel : curLevel
    property int tempLevel: 0
    property bool isTouchAndDrag: appClimateModel.isTouchAndDrag
    property bool isTempDragging: false;
    property int longPress: AppClimateEnum.E_PRESS_NONE
    property int tempY: 0
    property bool isFrontSYNC: appClimateModel.syncDisp == 1
    property bool feedBackUpdate: false
    property bool isShortPress: false
    property int curLevel: isPassenger? appClimateModel.levelPassenger : appClimateModel.levelDriver
    property bool isWaitingForFeedback: false
    property bool isPassenger: false

    function resetLevelTemp(){
        if (tempDisp_Sts == 1){
            // TYPE-B
            // 0x01 : LO, 0xFE : HI
            if(!isEV){
                if (tempCtr.angleValue <= 0x5){
                    tempCtr.angleValue = 0x1;
                } else if(tempCtr.angleValue >= 0x1B){
                    tempCtr.angleValue = 0xFE;
                }
            }
            else{
                if (tempCtr.angleValue <= 0x6){
                    tempCtr.angleValue = 0x6;
                } else if(tempCtr.angleValue >= 0x1A){
                    tempCtr.angleValue = 0x1A;
                }
            }
        }
        else{ //type-A
            if(!isEV){
                if(isEU){
                    if(tempUnit == 2){
                        if (tempCtr.angleValue <= 0x2){
                            tempCtr.angleValue = 0x1;
                        } else if(tempCtr.angleValue >= 0x1F){
                            tempCtr.angleValue = 0xFE;
                        }
                    }
                    else{
                        if (tempCtr.angleValue <= 0x2){
                            tempCtr.angleValue = 0x1;
                        } else if(tempCtr.angleValue >= 0x20){
                            tempCtr.angleValue = 0xFE;
                        }
                    }
                }
                else{
                    if(tempUnit == 2){
                        if (tempCtr.angleValue <= 0x6){
                            tempCtr.angleValue = 0x1;
                        } else if(tempCtr.angleValue >= 0x22){
                            tempCtr.angleValue = 0xFE;
                        }
                    }
                    else{
                        if (tempCtr.angleValue <= 0x6){
                            tempCtr.angleValue = 0x1;
                        } else if(tempCtr.angleValue >= 0x24){
                            tempCtr.angleValue = 0xFE;
                        }
                    }
                }
            }
            else{
                if(isEU){
                    if(tempUnit == 2){
                        if (tempCtr.angleValue <= 0x2){
                            tempCtr.angleValue = 0x2;
                        } else if(tempCtr.angleValue >= 0x1F){
                            tempCtr.angleValue = 0x1F;
                        }
                    }
                    else{
                        if (tempCtr.angleValue <= 0x2){
                            tempCtr.angleValue = 0x2;
                        } else if(tempCtr.angleValue >= 0x20){
                            tempCtr.angleValue = 0x20;
                        }
                    }
                }
                else{
                    if(tempUnit == 2){
                        if (tempCtr.angleValue <= 0x6){
                            tempCtr.angleValue = 0x6;
                        } else if(tempCtr.angleValue >= 0x22){
                            tempCtr.angleValue = 0x22;
                        }
                    }
                    else{
                        if (tempCtr.angleValue <= 0x6){
                            tempCtr.angleValue = 0x6;
                        } else if(tempCtr.angleValue >= 0x25){
                            tempCtr.angleValue = 0x25;
                        }
                    }
                }

            }
        }
    }

    function passTmpChangeDriverOnly(){
        if(appClimateModel.driverOnly == 1){
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DR_ONLY, 0)
        }
    }

    //Delay 300ms if not respone from CAN, reset isShortPress = false
    Timer {
        id: resetTimer
        interval: 300
        running: false
        repeat: false
        onTriggered: {
            if(isShortPress == true){
                isShortPress = false
            }
        }
    }

    //background
    Q_ThemeImage {
        id: image_tempbg
        anchors.horizontalCenter:btnTemp_Down.horizontalCenter
        themeSource: defineModel.clm_bg_gauge_v_02
    }

    //Temp Down Button
    Item {
        id: btnTemp_Down
        anchors{
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.bottom
        }
        width: 94
        height: 94
        z: 1
        QHMI_Button {
            id: temp_down
            btnWidth: 94
            btnHeight: 94
            outputBeepOnPressAndHold: true
            icons: ["", "", ""]
            leftImages: [defineModel.clm_btn_temp_minus_n, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_f, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_d]
            mountEnable: true //levelTemp >= appClimateModel.minTemp
            btnDisable: isClimateOff //levelTemp <= appClimateModel.minTemp
            onButtonClicked: {
                if((levelTemp > appClimateModel.minTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                    isShortPress = true
                    resetTimer.restart()
                    if (isPassenger) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                        passTmpChangeDriverOnly()
                    } else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                    }

                }
            }
            onButtonCanceled: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonRealeased: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonPressedAndHold: {
                longPress = AppClimateEnum.E_PRESS_DOWN
                if (isPassenger) {
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                    passTmpChangeDriverOnly()
                } else {
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                }
            }
        }
    }

    //Temp Up Button
    Item {
        id: btnTemp_Up
        //anchors.horizontalCenter:btnTemp_Down.horizontalCenter
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.top
        }
        width: 94
        height: 94
        z: 1
        QHMI_Button {
            id: temp_up
            btnWidth: 94
            btnHeight: 94
            outputBeepOnPressAndHold: true
            icons: ["", "", ""]
            leftImages: [defineModel.clm_btn_temp_plus_n, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_f, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_d]
            mountEnable: true //levelTemp <= appClimateModel.maxTemp
            btnDisable: isClimateOff //levelTemp >= appClimateModel.maxTemp
            onButtonClicked: {
                if((levelTemp < appClimateModel.maxTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress) {
                    isShortPress = true
                    resetTimer.restart()
                    if (isPassenger) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_UP)
                        passTmpChangeDriverOnly()
                    } else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_UP)
                    }
                }
            }
            onButtonCanceled: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonRealeased: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonPressedAndHold: {
                longPress = AppClimateEnum.E_PRESS_UP
                if (isPassenger) {
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_UP)
                    passTmpChangeDriverOnly()
                } else {
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_UP)
                }
            }
        }
    }
    // Temp Level ATC Drag
    Item {
       //y: 74-30//44
        z: isTempDragging || isWaitingForFeedback? btnTemp_Up.z + 1 : 0
        anchors.verticalCenter: image_tempbg.verticalCenter
        anchors.horizontalCenter:btnTemp_Down.horizontalCenter
        width: 105
        height: 330
        QHMI_Temperature_Front_New{
            id: front_temp
            width: 105
            height: heightSlide
            anchors.verticalCenter: parent.verticalCenter
            anchors.topMargin: margintopSlide
            level: levelTemp
            templateUnit: tempUnit
            isDrag: isTempDragging
            iconY: tempY
            statusOff: isClimateOff
            isDriveCtrl: !isPassenger
//            visible: !condition && !isPassenger
        }
        QHMI_DragAndTouchFront {
            id: tempCtr
            width: 185
            height: 330 //heightSlide
           // anchors.top: parent.top
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            visible: isTouchAndDrag
            mountEnable: true //!isClimateOff
            onValueChange: {
                resetLevelTemp()
                tempLevel = tempCtr.angleValue;
                tempY = tempCtr.coordY
            }
            onButtonRelease: {
                isTempDragging = false
                isWaitingForFeedback = true
                feedbackTimer.restart()
                resetLevelTemp()
                if (isPassenger) {
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_DRAG, tempCtr.angleValue);
                    passTmpChangeDriverOnly()
                } else {
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtr.angleValue);
                }
            }
            onButtonPress: {
                isTempDragging = true;
            }
        }
    }
    Timer {
        id: feedbackTimer
        interval: 2000
        running: false
        onTriggered: {
            isWaitingForFeedback = false
        }
    }

    onCurLevelChanged: {
        if(isWaitingForFeedback){
            isWaitingForFeedback = false
            feedbackTimer.stop()
            tempLevel = curLevel
        }
        //Case long press:
        if(longPress > AppClimateEnum.E_PRESS_NONE){
            if (isPassenger) {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, longPress)
                passTmpChangeDriverOnly()
            } else {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, longPress)
            }
        }

        //Case short press:
        if(isShortPress == true){
            isShortPress = false
            resetTimer.stop()
        }
    }
}
