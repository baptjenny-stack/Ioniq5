import QtQuick 2.1
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../../component/common"

Item{
    width: 300
    height: 445

    property int levelTemp: isTempDragging || isWaitingForFeedback ? tempLevelPassenger : appClimateModel.levelPassenger
    property int tempLevelPassenger: 0
    property int tempLongPress: appClimateModel.levelPassenger
    property bool isTouchAndDrag: appClimateModel.isTouchAndDrag
    property bool isTempDragging: false;
    property int longPress: AppClimateEnum.E_PRESS_NONE
    property int tempY: 0
    property bool isDisablePsg: appClimateModel.driverOnly == 1 ? true : false
    property bool feedBackUpdate: false
    property bool isShortPress: false
    property int curLevel: appClimateModel.levelPassenger
    property bool isWaitingForFeedback: false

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
    onTempLongPressChanged: {
        //Case long press:
        if(longPress > AppClimateEnum.E_PRESS_NONE){
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, longPress)
        }

        //Case short press:
        if(isShortPress == true){
            isShortPress = false
            resetTimer.stop()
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
        y: 74-36
        anchors.horizontalCenter:btnTemp_Down.horizontalCenter
        themeSource: (isClimateOff || isDisablePsg) ? defineModel.clm_side_temp_bg_d : defineModel.clm_side_temp_bg_n
    }
    //Temp Down Button
    Item {
        id: btnTemp_Down
        x: 6
        y: 351-16 //335
        width: 91
        height: 91
        z: 1
        QHMI_Button {
            id: temp_down
            btnWidth: 91
            btnHeight: 91
            outputBeepOnPressAndHold: true
            icons: ["", "", ""]
            leftImages: [defineModel.clm_btn_temp_minus_n, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_f, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_d]
            mountEnable: true //levelTemp >= appClimateModel.minTemp /*&& !isDisablePsg*/
            btnDisable: isDisablePsg || isClimateOff
            onButtonClicked: {
                if((levelTemp > appClimateModel.minTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && levelTemp > 0 && !isShortPress){
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                    passTmpChangeDriverOnly()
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
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                passTmpChangeDriverOnly()
            }
        }
    }
    //Temp Up Button
    Item {
        id: btnTemp_Up
        //anchors.horizontalCenter: btnTemp_Down.horizontalCenter
        x: 6
        width: 91
        height: 91
        z: 1
        QHMI_Button {
            id: temp_up
            btnWidth: 91
            btnHeight: 91
            icons: ["", "", ""]
            outputBeepOnPressAndHold: true
            leftImages: [defineModel.clm_btn_temp_plus_n, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_f, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_d]
            mountEnable: true //levelTemp <= appClimateModel.maxTemp /*&& !isDisablePsg*/
            btnDisable: isDisablePsg || isClimateOff
            onButtonClicked: {
                if((levelTemp < appClimateModel.maxTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress) {
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_UP)
                    passTmpChangeDriverOnly()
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
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_UPDOWN, AppClimateEnum.E_PRESS_UP)
                passTmpChangeDriverOnly()
            }
        }
    }
    // Temp Level ATC Drag
    Item {
        y: 74-30 //44
        z: isTempDragging || isWaitingForFeedback ? btnTemp_Up.z + 1 : 0
        //anchors.verticalCenter: parent.verticalCenter
        //anchors.horizontalCenter:btnTemp_Down.horizontalCenter
        width: 105
        height: 330
        QHMI_Temperature_front_left{
            id: front_temp_for_variantRHD
            width: 105
            height: heightSlide
            anchors.top: parent.top
            anchors.topMargin: margintopSlide
            level: levelTemp
            templateUnit: tempUnit
            isDrag: isTempDragging
            iconY: tempY
            statusOff: isClimateOff || isDisablePsg
            isDriveCtrl: false
            visible: condition
        }
        QHMI_Temperature_front_right{
            id: front_temp
            width: 105
            height: heightSlide
            anchors.top: parent.top
            anchors.topMargin: margintopSlide
            level: levelTemp
            templateUnit: tempUnit
            isDrag: isTempDragging
            iconY: tempY
            statusOff: isClimateOff || isDisablePsg
            isDriveCtrl: false
            visible: !condition
        }
        QHMI_DragAndTouchFront {
            id: tempCtr
            width: 185
            height: 330 //heightSlide
            anchors.top: parent.top
            //anchors.topMargin: margintopSlide
            anchors.horizontalCenter: parent.horizontalCenter
            visible: isTouchAndDrag
            //mountEnable: !isDisablePsg
            onValueChange: {
                resetLevelTemp()
                tempLevelPassenger = tempCtr.angleValue;
                tempY = tempCtr.coordY
            }
            onButtonRelease: {
                isTempDragging = false
                isWaitingForFeedback = true
                feedbackTimer.restart()
                resetLevelTemp()
                if(tempCtr.angleValue == appClimateModel.levelPassenger){
                    finishTempDragAction()
                }
                appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_PS_DRAG, tempCtr.angleValue);
                passTmpChangeDriverOnly()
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
            tempLevelPassenger = curLevel
        }
    }
}
