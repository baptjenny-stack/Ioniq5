import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0
import AppClimateEnum       1.0
import "../../component/common"

Item {
    id: root
    width: 480
    height: 120
    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int level: 1
    property bool mntEnable: false
    property bool onButton: false
    property int smartVentDisp: appClimateModel.smartVentDisp
    property int datcOption1Ads: appClimateModel.datcOption1Ads
    property int autoDefSystemStatus: appClimateModel.autoDefSystemStatus
    property bool isAdsOff: smartVentDisp <= 0 && datcOption1Ads == 0x1 && autoDefSystemStatus == 0
    property bool isAutoDisp: fasle
    property bool isSmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOff: !(isSmartVent) && ((appClimateModel.mainBlower == 0 ) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool valueBLOWER_AUTO: level == 10
    property bool isFront: true
    property int stateOfAutoBlower: 0
    property bool isTxtAutoShow : (isAutoDisp && (level > 1) &&  (!valueBLOWER_AUTO))
    property bool isShowTextTop: isTxtAutoShow || displayAutoStep || (isAdsOff || isSmartVent)
    property string stateAutoBlwText: stateOfAutoBlower == 2 ? "LOW" :
                                                                stateOfAutoBlower == 3 ? "MEDIUM" :
                                                                                          stateOfAutoBlower == 4 ? "HIGH" : ""
    property int autoStep: 0
    property bool displayAutoStep: (stateOfAutoBlower >= 2 && stateOfAutoBlower <= 4) && (appClimateModel.getMultiAutoTextDisplay != 0)
    //condition show button:
    property bool show1Text2line: (level != 0) && (isTxtAutoShow || displayAutoStep) && (isAdsOff)
    property bool show1Text1line: isSmartVent || ((level != 0) &&  ((isTxtAutoShow || displayAutoStep) || (isAdsOff)))
    property int blowerlongPress: appClimateModel.mainBlower
    property bool isShortPress: false
    property int longPress: AppClimateEnum.E_PRESS_NONE

    signal btnClicked()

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

    Loader{
        id: loader_btn_blower
        anchors.fill: parent
        sourceComponent:
        {
            if(show1Text2line){
                return btn_front_blowerTxt2
            }else if(show1Text1line){
                return btn_front_blowerTxt1
            }
            else{
                return btn_front_blower
            }
        }
    }

    Component {
        id: btn_front_blower
        Item {
            width: root.width
            height: root.height
            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_bg_fan, defineModel.clm_bg_fan]
                rightImages: ["",""]
                onButtonClicked: {
                    btnClicked()
                }
            }

            QHMI_Button {
                id: fanDownBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.left: parent.left
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01]
                rightImages: ["",""]
                onButtonClicked: {
                    if((longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                }
            }

            QHMI_Button {
                id: fanUpBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.right: parent.right
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02]
                rightImages: ["",""]
                onButtonClicked: {
                    if((blowerDisp <= maxBlowerDisp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
                }
            }

            Item {
                id: item
                width: 216
                height: 120
                anchors.centerIn: parent

                Text {
                    id: blowerLevel
                    anchors {
                        verticalCenter: parent.verticalCenter
                        horizontalCenter: parent.horizontalCenter
                    }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 66
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: level - 1
                    visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto.visible
                }

                Text {
                    id: blowerAuto
                    anchors {
                        verticalCenter: parent.verticalCenter
                        horizontalCenter: parent.horizontalCenter
                    }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 66
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                    visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                }
            }

        }

    }

    Component {
        id: btn_front_blowerTxt1
        Item {
            width: root.width
            height: root.height
            //Button handle
            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_bg_fan, defineModel.clm_bg_fan]
                rightImages: ["",""]
                onButtonClicked: {
                    btnClicked()
                }
            }

            QHMI_Button {
                id: fanDownBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.left: parent.left
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01]
                rightImages: ["",""]
                onButtonClicked: {
                    if((longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                }
            }

            QHMI_Button {
                id: fanUpBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.right: parent.right
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02]
                rightImages: ["",""]
                onButtonClicked: {
                    if((blowerDisp <= maxBlowerDisp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
                }
            }
            //content of button:
            Item {
                id: item01
                width: 216
                height: 120
                anchors.centerIn: parent
                //1 text on top of blower level:
                Item{
                    id: textOnTop1
                    width: idAdsText01.visible ? idAdsText01.width : autoState1.width
                    height: idAdsText01.visible ? idAdsText01.height : autoState1.height
                    anchors{
                        verticalCenter: parent.top
                        verticalCenterOffset: 30
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: autoState1
                        anchors.centerIn: parent
                        text: displayAutoStep ? stateAutoBlwText : "AUTO"
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        visible: (isTxtAutoShow || displayAutoStep) && !isSmartVent
                    }
                    Text { // ADS Text(AUTO OFF)
                        id: idAdsText01
                        text: isSmartVent ? TranslationsModel.STR_CLIMATE_SMART_VENT : TranslationsModel.STR_CLIMATE_ADSOFF
                        anchors.centerIn: parent
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        visible: (isAdsOff || isSmartVent)
                    }
                }
                //Blower level number:
                Item{
                    width: 216
                    height: 72
                    anchors{
                        top: parent.top
                        topMargin: 36
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: blowerLevel1
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset:5
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 66
                        font.family: "HKMC_FONT_R"
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        text: level - 1
                        visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto1.visible
                    }
                }
                //Text show OFF/AUTO
                Item{
                    width: 216
                    height: 72
                    anchors{
                        top: parent.top
                        topMargin: 36
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: blowerAuto1
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset:5
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 66
                        font.family: "HKMC_FONT_R"
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                        visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                    }
                }
            }

        }

    }

    Component {
        id: btn_front_blowerTxt2

        Item {
            width: root.width
            height: root.height
            //button handle:
            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_bg_fan, defineModel.clm_bg_fan]
                rightImages: ["",""]
                onButtonClicked: {
                    btnClicked()
                }
            }

            QHMI_Button {
                id: fanDownBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.left: parent.left
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01, defineModel.clm_ic_top_fan_01]
                rightImages: ["",""]
                onButtonClicked: {
                    if((longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
                }
            }

            QHMI_Button {
                id: fanUpBtn
                width: 120
                height: 120
                mountEnable: mntEnable
                anchors.right: parent.right
                btnHeight: 120
                btnWidth: 120
                icons: ["", defineModel.clm_btn_top_fan_push]
                leftImages: ["", ""]
                middleImages: [defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02, defineModel.clm_ic_top_fan_02]
                rightImages: ["",""]
                onButtonClicked: {
                    if((blowerDisp <= maxBlowerDisp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress){
                        isShortPress = true
                        resetTimer.restart()
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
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
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FAN_FRONT_UPDOWN, AppClimateEnum.E_PRESS_UP)
                }
            }
            //content of button:
            Item {
                id: item02
                width: 216
                height: 120
                anchors.centerIn: parent

                //2 text on top
                Item{
                    id: textOnTop2
                    width: 216
                    height: 24
                    anchors{
                        top: parent.top
                        topMargin: 18
                        horizontalCenter: parent.horizontalCenter
                    }

                    Q_ThemeImage {
                        id: clm_blower_divide
                        anchors {
                            horizontalCenter: textOnTop2.horizontalCenter
                            top:textOnTop2.top
                        }
                        themeSource: "image://AppHomeScreen/climate/clm_btn_line.png"
                    }

                    Text {
                        id: autoState2
                        anchors{
                            right: clm_blower_divide.left
                            rightMargin: 5
                            verticalCenter: parent.verticalCenter
                        }
                        text: displayAutoStep ? stateAutoBlwText : "AUTO"
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    }

                    Text { // ADS Text(AUTO OFF)
                        id: idAdsText02
                        text: isSmartVent ? TranslationsModel.STR_CLIMATE_SMART_VENT : TranslationsModel.STR_CLIMATE_ADSOFF
                        anchors {
                            left: clm_blower_divide.right
                            leftMargin: 4
                            verticalCenter: parent.verticalCenter
                        }
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    }

                }
                //Text of blower level:
                Item{
                    width: 216
                    height: 72
                    anchors{
                        top: parent.top
                        topMargin: 36
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: blowerLevel2
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset:5
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 66
                        font.family: "HKMC_FONT_R"
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        text: level - 1
                        visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto2.visible
                    }
                }
                //Text show OFF/AUTO
                Item{
                    id:recBlowerAuto2
                    width:216
                    height: 72
                    anchors{
                        top: parent.top
                        topMargin: 36
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: blowerAuto2
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset:5
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 66
                        font.family: "HKMC_FONT_R"
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                        visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                    }

                }
            }

        }
    }
}
