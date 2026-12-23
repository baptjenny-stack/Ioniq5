import QtQuick          2.1
import HMIEVENTS        1.0
import AppClimateEnum       1.0
import AppHome_Enum 1.0
import "../component/common"
import "Component"

QRootScreen {
    id: root
    y: 90
    width: 1280
    height: 630
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing
    property bool isMTC: appClimateModel.isMTC
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int tempFrontBlowerDisp: 0
    property bool isBlowerDragging: false;
    property bool isWaitingForFeedback: false
    property int blowerDisp: isBlowerDragging || isWaitingForFeedback? tempFrontBlowerDisp : (appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower)
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0 ) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property int blowerStep: blowerDisp >= 10 ? 8 : blowerDisp - 1
    property int longPress: AppClimateEnum.E_PRESS_NONE
    property int blowerlongPress: appClimateModel.mainBlower
    property bool isShortPress: false
    property bool feedBackUpdate: false
    property bool isTouchAndDrag: appClimateModel.isTouchAndDrag
    property int blowerLevel: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower
    property bool isEV: appClimateModel.getEcoType() === 0x08
    property int txtWidth: 71
    property string fontType: "HKMC_FONT_B"
    property string fontColor: isDay ? "#62797f" : "#b6c1c8"
    property string fontColor_Sel: getColorSelect()
    property bool isAutoDisp: appClimateModel.frontBlwAutoDisp == 2
    property int stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt
    property bool isTextAUTOShow: ((appClimateModel.mainBlower == 1 && isAutoDisp) || (appClimateModel.mainBlower == 10))
    property bool displayAutoStep: (stateOfAutoBlrower >= 2 && stateOfAutoBlrower <= 4)
    property bool isShowTextTop: isTextAUTOShow && displayAutoStep && appClimateModel.getMultiAutoTextDisplay != 0
    property string stateAutoBlwText: stateOfAutoBlrower == 2 ? "Low" :
                                      stateOfAutoBlrower == 3 ? "Medium" :
                                      stateOfAutoBlrower == 4 ? "High" : ""
    property bool isEcoNewUI: AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_NE || AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_CE

    function getColorSelect(){
        if(isDay){
            return AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? "#07a8df" : "#17beb0"
        } else{
            return AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? "#07a8df" : "#15757e"
        }
    }

    onBlowerlongPressChanged: {
        //case long press:
        if(longPress > AppClimateEnum.E_PRESS_NONE){
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, longPress)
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

    Component.onCompleted: {
        timer.start()
    }

    Rectangle {
        id: rec
        width: isEcoNewUI? 1920 : 1280
        height: 630
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: AppHomeModel.currentOnScreen != 46 ? 0 : ConstantModel.GENERAL_OPACITY_PERCENT_70
    }

    Item {
        width: isEcoNewUI? 1920 : 1280
        height: 630
        MouseArea{
            width: isEcoNewUI? 1920 : 1280
            height: 720
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_BLOWER_FRONT_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        MouseArea{
            width: DEVICE_WIDTH - 1280
            height: 90
            x: 1280
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_BLOWER_FRONT_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }

        Item {
            id: itemMain
            y: 84
            width: isMTC ? 789 : 969
            anchors.horizontalCenter: parent.horizontalCenter
            height: 390
            Q_ThemeImage {
                themeSource: isMTC ? defineModel.clm_fan_popup_s_bg : defineModel.clm_fan_popup_bg
            }
            Q_ThemeImage {
                themeSource: (isTextAUTOShow && !isBlowerDragging && !isWaitingForFeedback) ? (isMTC ? "image://AppHomeScreen/climate/clm_fan_popup_level_s_00.png" :
                                                                              "image://AppHomeScreen/climate/clm_fan_popup_level_00.png" ) :
                                                                     (isMTC ? ("image://AppHomeScreen/climate/clm_fan_popup_level_s_0" + (blowerStep < 0 ? 0 : blowerStep)  + ".png") :
                                                                             ("image://AppHomeScreen/climate/clm_fan_popup_level_0" + (blowerStep < 0 ? 0 : blowerStep) + ".png"))
            }
            //Mouse area for keep popup show when touch in popup graph
            MouseArea {
                anchors.fill: parent
                onReleased: {
                    timer.restart()
                }
            }

            //AUTO text
            Item {
                id: centerArea
                width: parent.width - 176 - 72
                height: parent.height
                anchors {
                    left: parent.left
                    leftMargin: 176
                    top: parent.top
                }
                visible: (isTextAUTOShow && !isBlowerDragging && !isWaitingForFeedback)

                Item {
                    width: 234 //60+24+150
                    height: parent.height
                    anchors {
                        top: parent.top ; topMargin: 0
                        horizontalCenter: parent.horizontalCenter
                    }

                    Q_Text {
                        id: autoADS
                        visible: isShowTextTop
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            verticalCenter: parent.top
                            verticalCenterOffset: 132
                        }
                        width: paintedWidth
                        font.pixelSize: ConstantModel.FONT_SIZE_36
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.family: "HKMC_FONT_R"
                        text: stateAutoBlwText
                        color: fontColor
                    }

                    Q_ThemeImage {
                        id: iconFan
                        anchors {
                            left: parent.left
                            leftMargin: 0
                            top: parent.top
                            topMargin: isShowTextTop ? 156 : 126
                        }
                        themeSource: defineModel.clm_ic_pop_fan_2
                    }
                    Q_Text {
                        id: autoText
                        width: paintedWidth
                        anchors {
                            left: iconFan.right
                            leftMargin: 24
                            verticalCenter: iconFan.verticalCenter
                        }
                        font.pixelSize: ConstantModel.FONT_SIZE_54
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.family: "HKMC_FONT_R"
                        text: TranslationsModel.STR_CLIMATE_AUTO
                        color: fontColor
                    }
                }
            }
            //end AUTO

            Item {
                width: 186
                height: 390

                // Fan Up
                QHMI_Button
                {
                    id: fan_up
                    width: 84
                    height: 84
                    btnWidth: 84
                    btnHeight: 84
                    x: 47
                    y: 69
                    icons: ["", "", ""]
                    leftImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    middleImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    rightImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    outputBeepOnPressAndHold: true
                    onButtonClicked: {
                        if((blowerDisp <= maxBlowerDisp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                            isShortPress = true
                            resetTimer.restart()

                            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
                        }
                    }
                    onButtonCanceled: {
                        longPress = AppClimateEnum.E_PRESS_NONE
                        timer.restart()
                    }
                    onButtonRealeased: {
                        longPress = AppClimateEnum.E_PRESS_NONE
                        timer.restart()
                    }

                    onButtonPressed: {
                        timer.stop()
                    }

                    onButtonPressedAndHold: {
                        longPress = AppClimateEnum.E_PRESS_UP
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
                    }
                }

                Q_ThemeImage
                {
                    anchors.centerIn: fan_up
                    themeSource: defineModel.clm_ic_pop_fan_speed_up_n //always show image normal state
                }

                // Fan Down
                QHMI_Button
                {
                    id: fan_down
                    width: 84
                    height: 84
                    btnWidth: 84
                    btnHeight: 84
                    x: 47
                    y: 198 //69+129
                    icons: ["", "", ""]
                    leftImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    middleImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    rightImages: [defineModel.clm_btn_pop_n, defineModel.clm_btn_pop_p, "", "", ""]
                    outputBeepOnPressAndHold: true
                    onButtonClicked: {
                        if((longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                            isShortPress = true
                            resetTimer.restart()

                            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                        }
                    }
                    onButtonCanceled: {
                        longPress = AppClimateEnum.E_PRESS_NONE
                        timer.restart()
                    }
                    onButtonRealeased: {
                        longPress = AppClimateEnum.E_PRESS_NONE

                        timer.restart()
                    }

                    onButtonPressedAndHold: {
                        longPress = AppClimateEnum.E_PRESS_DOWN
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                    }

                    onButtonPressed: {
                        timer.stop()
                    }
                }

                Q_ThemeImage
                {
                    anchors.centerIn: fan_down
                    themeSource: defineModel.clm_ic_pop_fan_speed_down_n
                }

            }

            QHMI_DragAndTouchBlower {
                id: dragBlower
                x: 186
                is_MTC: isMTC
                visible: appClimateModel.isTouchAndDrag
                onValueChange: {
                    tempFrontBlowerDisp = dragBlower.retValue;
                }
                onButtonRelease: {
                    isBlowerDragging = false
                    isWaitingForFeedback = true
                    feedbackTimer.restart()
                    timer.restart()
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_FAN_FRONT_DRAG, blowerDisp);
                }
                onButtonPress: {
                    timer.stop()
                    isBlowerDragging = true;
                }
            }

            ListView{
                id: lv
                width: 701
                spacing: 19
                anchors {
                    verticalCenter: parent.top ; verticalCenterOffset: 337
                    left: parent.left; leftMargin: 186
                }
                model: !isMTC ? 8 : 6
                orientation: ListView.Horizontal
                interactive: false
                delegate: Text {
                    id: text_level
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -4
                    width: txtWidth
                    text: index+1
                    font.pixelSize: (isTextAUTOShow && !isBlowerDragging && !isWaitingForFeedback) ? ConstantModel.FONT_SIZE_36 : ((blowerStep == index+1) ? ConstantModel.FONT_SIZE_48 : ConstantModel.FONT_SIZE_36)
                    color: (isTextAUTOShow && !isBlowerDragging && !isWaitingForFeedback) ? fontColor : ((blowerStep == index+1) ? fontColor_Sel : fontColor)
                    opacity: (isTextAUTOShow && !isBlowerDragging && !isWaitingForFeedback) ? 0.3 : ((isClimateOn && blowerStep == index+1) ? 1 : 0.3)
                    font.family: fontType
                    horizontalAlignment: Text.AlignHCenter
                }

            }

        }
    }

    Item {
        width: 1280
        height: 630
        x: 0
        y: 0
        visible: !isEcoNewUI

        QHMI_Button_Blower {
            id: btn_front_blower
            LayoutMirroring.enabled: appClimateModel.variantRHD == 1
            anchors {
                left: parent.left
                leftMargin: 791
                top: parent.top
                topMargin: 532
            }
            level: blowerLevel
            mntEnable: true //!isClimateOff
            onButton: isClimateOn
            isFront: true
            isAutoDisp: appClimateModel.frontBlwAutoDisp == 2
            stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt
            autoStep: appClimateModel.getAutoStep
            onBtnClicked:
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_BLOWER_FRONT_CLIMATE)
            }
        }
    }

    Timer {
        id: timer
        interval: 3000
        running: false
        onTriggered: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_BLOWER_FRONT_CLIMATE)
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

    Connections {
        target: appClimateModel
        onMainBlowerChanged: {
            if (!isBlowerDragging) {
                timer.restart()
            }
            if(isWaitingForFeedback){
                isWaitingForFeedback = false
                feedbackTimer.stop()
                tempFrontBlowerDisp = appClimateModel.mainBlower
            }
        }
    }

    onIsSysPopupShowingChanged: {
        if(isSysPopupShowing)
        {
            root.opacity = 0
        }
        else
        {
            root.opacity = 1
        }
    }
}

