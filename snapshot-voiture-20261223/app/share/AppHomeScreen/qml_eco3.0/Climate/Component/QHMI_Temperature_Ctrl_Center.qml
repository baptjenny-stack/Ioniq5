import QtQuick 2.1
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../../component/common"

Item{
    id: root
    width: 574
    height: 100
    property int levelTemp: isTempDragging || isWaitingForFeedback ? tempLevelDriver : appClimateModel.levelDriver
    property int tempLevelDriver: 0
    property int tempLongPress: appClimateModel.levelDriver
    property bool isTouchAndDrag: appClimateModel.isTouchAndDrag
    property bool isTempDragging: false;
    property int longPress: AppClimateEnum.E_PRESS_NONE
    property int tempX: 0
    property bool isFrontSYNC: appClimateModel.syncDisp == 1
    property bool isShortPress: false
    property int curLevel: appClimateModel.levelDriver
    property bool isWaitingForFeedback: false

    property bool feedBackUpdate: false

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
            }else{
                if (tempCtr.angleValue <= 0x6){
                    tempCtr.angleValue = 0x6;
                } else if(tempCtr.angleValue >= 0x1A){
                    tempCtr.angleValue = 0x1A;
                }
            }
        }
        else{ //type-A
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
    }
    onTempLongPressChanged: {
        //Case long press:
        if(longPress > AppClimateEnum.E_PRESS_NONE){
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, longPress)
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
        x: 91
        y: 0
        themeSource: (isClimateOff) ? defineModel.clm_top_temp_bg_d : defineModel.clm_top_temp_bg_n
    }
    //Temp Down Button
    Item {
        id: btnTemp_Down
        anchors{
            left: parent.left
            leftMargin: 0
            top: parent.top
            topMargin: 0
        }
        width: 94
        height: 94
        visible: true
        QHMI_Button {
            id: temp_down
            btnWidth: 94
            btnHeight: 94
            icons: ["", "", ""]
            outputBeepOnPressAndHold: true
            leftImages: [defineModel.clm_btn_temp_minus_ + "n.png",
                         defineModel.clm_btn_temp_minus_ + "p.png",
                         defineModel.clm_btn_temp_minus_ + "f.png",
                         defineModel.clm_btn_temp_minus_ + "p.png",
                         defineModel.clm_btn_temp_minus_ + "d.png"]
            mountEnable: true //levelTemp >= appClimateModel.minTemp
            btnDisable: isClimateOff //levelTemp <= appClimateModel.minTemp
            onButtonClicked: {
                if((levelTemp > appClimateModel.minTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && levelTemp > 0 && !isShortPress){
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                }
            }
            onButtonRealeased: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonPressedAndHold: {
                longPress = AppClimateEnum.E_PRESS_DOWN
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
            }
        }
    }


    //Temp Up Button
    Item {
       width: 94
       height: 94
        anchors{
            left: parent.left
            leftMargin: 479
            top: parent.top
            topMargin: 0
        }

        visible: true

        QHMI_Button {
            id: temp_up
            btnWidth: 94
            btnHeight: 94
            icons: ["", "", ""]
            outputBeepOnPressAndHold: true
            leftImages: [defineModel.clm_btn_temp_plus_ + "n.png",
                         defineModel.clm_btn_temp_plus_ + "p.png",
                         defineModel.clm_btn_temp_plus_ + "f.png",
                         defineModel.clm_btn_temp_plus_ + "p.png",
                         defineModel.clm_btn_temp_plus_ + "d.png"]
            //isAuto: isClimateOn
            mountEnable: true //levelTemp <= appClimateModel.maxTemp
            btnDisable: isClimateOff //levelTemp >= appClimateModel.maxTemp
            onButtonClicked: {
                if((levelTemp < appClimateModel.maxTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && levelTemp > 0 && !isShortPress) {
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_UP)
                }
            }
            onButtonRealeased: {
                longPress = AppClimateEnum.E_PRESS_NONE
            }
            onButtonPressedAndHold: {
                longPress = AppClimateEnum.E_PRESS_UP
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_UPDOWN, AppClimateEnum.E_PRESS_UP)
            }
        }
    }

    // Temp Level ATC Drag
    Item {
        id: idATC
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: 382
        height: 100
        visible: !isMTC
        QHMI_Temperature_new_Rear {
            id: fatc_temp
            level: levelTemp
            anchors.verticalCenter: parent.verticalCenter
            templateUnit: tempUnit
            isDrag: isTempDragging
            iconX: tempX
            statusOff: isClimateOff
        }
        QHMI_DragAndTouch_TypeA{
            id: tempCtrTypeA
            width: 276
            height: 100
            anchors.centerIn: fatc_temp
            visible: !isMTC && isTouchAndDrag && !tempDisp_Sts
            isEuro: isEU
            isCelcius: tempUnit == 1
            isGeneral: !isEV
            is_MTC: isMTC

            onValueChange: {
                // 0x01 : LO, 0xFE : HI
                tempLevelDriver = tempCtrTypeA.angleValue;
                tempX = tempCtrTypeA.coordX
            }
            onButtonRelease: {
                isTempDragging = false
                isWaitingForFeedback = true
                feedbackTimer.restart()
                var temp = 0;
                // 0x01 : LO, 0xFE : HI
                if(!isEV){
                    if(isEU){
                        if(tempUnit == 1){
                            if (tempCtrTypeA.angleValue <= 2){
                                tempCtrTypeA.angleValue = 0x01;
                            } else if(tempCtrTypeA.angleValue >= 32){
                                tempCtrTypeA.angleValue = 0xFE;
                            }
                        }else{
                            if (tempCtrTypeA.angleValue <= 2){
                                tempCtrTypeA.angleValue = 0x01;
                            } else if(tempCtrTypeA.angleValue >= 31){
                                tempCtrTypeA.angleValue = 0xFE;
                            }
                        }

                        appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtrTypeA.angleValue);
                    }else{
                        if(tempUnit == 1){
                            if (tempCtrTypeA.angleValue <= 6){
                                tempCtrTypeA.angleValue = 0x01;
                            } else if(tempCtrTypeA.angleValue >= 36){
                                tempCtrTypeA.angleValue = 0xFE;
                            }
                        }else{
                            if (tempCtrTypeA.angleValue <= 6){
                                tempCtrTypeA.angleValue = 0x01;
                            } else if(tempCtrTypeA.angleValue >= 35){
                                tempCtrTypeA.angleValue = 0xFE;
                            }
                        }

                        appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtrTypeA.angleValue);
                    }
                }else{
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtrTypeA.angleValue);
                }
            }
            onButtonPress: {
                isTempDragging = true;
            }
        }
        QHMI_DragAndTouch {
            id: tempCtr
            width: 276
            height: 100
            anchors.centerIn: fatc_temp
            visible: !isMTC && isTouchAndDrag && tempDisp_Sts
            is_MTC: isMTC
            onValueChange: {
                resetLevelTemp()
                tempLevelDriver = tempCtr.angleValue;
                tempX = tempCtr.coordX
            }
            onButtonRelease: {
                isTempDragging = false
                isWaitingForFeedback = true
                feedbackTimer.restart()
                var temp = 0;
                resetLevelTemp()
                appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtr.angleValue);
            }
            onButtonPress: {
                isTempDragging = true;
            }
        }
    }

    Item { // Temp Level MTC
        x: 393
        y: 76
        width: 501
        height: 51
        visible:  isMTC

        QHMI_Temperature_new_MTC {
            level: levelTemp
            isOff: !isClimateOff
        }

        QHMI_DragAndTouch {
            id: tempCtr_MTC
            width: 501
            height: 51
            visible: isMTC && isTouchAndDrag  && !isClimateOff
            is_MTC:  isMTC
            //mountEnable: isRearOnOff == 1

            onValueChange: {
                tempLevelDriver = tempCtr_MTC.angleValue;
            }

            onButtonRelease: {
                isTempDragging = false
                isWaitingForFeedback = true
                feedbackTimer.restart()
                appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_FRONT_DR_DRAG, tempCtr_MTC.angleValue);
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
            tempLevelDriver = curLevel
        }
    }
}
