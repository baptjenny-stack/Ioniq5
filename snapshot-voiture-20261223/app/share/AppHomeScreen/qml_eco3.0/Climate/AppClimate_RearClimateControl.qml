import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../component/common"
import "../component"

Rectangle {
    id: root
    x: 0
    y: 90
    color: !isDay? "#000000"  : "#FFFFFF"
    width: 1280
    height: 630
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool isFullMode: AppHomeModel.isFullMode && AppHomeModel.isWideScr
    property bool isMTC: appClimateModel.isMTC
    property bool isTempDragging: false;
    property int valueTemp: isTempDragging ? tempValueTempRear : appClimateModel.valueTempRear // Temp MTC
    property int tempValueTempRear : 0
    property int modeRear: appClimateModel.modeRear
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.rearBlowerDisp >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.rearBlowerDisp
    property int isRearAuto: appClimateModel.isRearAuto
    property bool isRearOnOff: appClimateModel.rearBlowerDisp >= 1 || appClimateModel.isRearOnOff == 1
    property int isRearLock: appClimateModel.isRearLock
    property int tempUnit:  appClimateModel.tempUnit == 2 ? 2 : 1
    property string ambientTemp: appClimateModel.ambienTemp
    property int levelTemp: isTempDragging ? tempLevelRear : appClimateModel.levelRear
    property int tempLevelRear: 0
    property int tempLongPress: appClimateModel.levelRear
    property bool isClimateOff: appClimateModel.rearBlowerDisp == 0 || appClimateModel.isRearOnOff == 0
    property bool isClimateOn: appClimateModel.rearBlowerDisp > 0 && appClimateModel.isRearOnOff == 1
    property bool isOffPlus: isClimateOff && appClimateModel.modeRear > 0
    property int tempLevel: levelTemp <= 12 ? 1 : (levelTemp >= 22 ? 3 : 2) // 1. cool   2. nor   3. warm
    property bool isDisplayAutoWin: isMTC ? false : isRearAuto
    property bool isEV: appClimateModel.getEcoType() === 0x08
    property bool isEU: appClimateModel.countryVariant != 12
    property int tempTemparateATC: -1
    property int tempTemparateMTC: -1
    property int tempBlower: -1
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isTouchAndDrag: appClimateModel.isTouchAndDrag
    property bool feedBackUpdate: false
    property int longPress: AppClimateEnum.E_PRESS_NONE
    property bool isShortPress: false
    property string on_src: "image://AppHomeScreen/climate/clm_btn_led_on.png"
    property string off_src: "image://AppHomeScreen/climate/clm_btn_led_off.png"
    property int tempX: 0
    property int variantMode: appClimateModel.variantModeValue

    property bool datcOption1: appClimateModel.datcOption1 != 0xFF
    property bool datcOption3: appClimateModel.datcOption3 != 0xFF

    property bool visibleWasherFluid: appClimateModel.datcOption3WshFluid == 1
    property bool visibleAutoDehumidify: appClimateModel.datcoption3AutoDehumidify == 1
    property bool visibleSmartVentialtion: appClimateModel.datcOption1SmartVent == 1
    property bool visibleDefogDefrost: appClimateModel.datcOption3DefoggingLogic == 1
    property bool visibleAutoDefog: appClimateModel.datcOption1Ads == 1
    property bool visibleLockRearClimateControl: appClimateModel.isRearClimateShow || appClimateModel.datcOption1RearLock == 0x01
    property bool isSetVisible: (visibleWasherFluid || visibleAutoDehumidify || visibleSmartVentialtion || visibleDefogDefrost || visibleAutoDefog || visibleLockRearClimateControl)
    property int stateOfAutoBlwRear: appClimateModel.getDatcMltAutoBlrTxt_Rr
    property bool supportFrontScreen: !AppHomeModel.isLcdExist;
    property bool isRearClimateScn: true
    property bool visibleRearClimateControl: false
    property bool visibleSeatHeating: (appClimateModel.seatHeatingValue >= 1 && appClimateModel.seatHeatingValue <= 8) && appClimateModel.seatHeatingValue != 5 && appClimateModel.seatHeatingValue != 8
    property bool visibleRearSeatHeating: (appClimateModel.rearSeatHeatingVal >= 1 && appClimateModel.rearSeatHeatingVal <= 5)

    property var listOptionMenu: []
    property bool isFrench: AppHomeModel.language == AppHome_Enum.E_LANGUAGE_FR

    function getlistOptionMenu(){
        listOptionMenu = [
                    {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                ]
        if(supportFrontScreen){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_FRONT_CLIMATE_SCREEN,  label: TranslationsModel.STR_CLIMATE_FRONT_CLIMATE_BUTTON, isItemSelect: false, isEnabled: true})
        }
        if(visibleSeatHeating){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_FRONT_HEAT,  label: TranslationsModel.getDefineLocalize(appClimateModel.getLabelFrontSeat()), isItemSelect: false, isEnabled: true})
        }
        if(visibleRearSeatHeating){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_REAR_SEAT_HEATING,  label: TranslationsModel.getDefineLocalize(appClimateModel.getLabelRearSeat()), isItemSelect: false, isEnabled: true})
        }
        if(!datcOption1 || !datcOption3 || isSetVisible){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_CLIMATE_SETTING,   label: TranslationsModel.STR_CLIMATE_MENU_CLIMATE_SETTING, isItemSelect: false, isEnabled: true})
        }
        listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + TranslationsModel.STR_CLIMETE_REAR_CLIMATE_CONTROL_TITME, isItemSelect: false, isEnabled: true})
        return listOptionMenu
    }

    onVisibleSeatHeatingChanged: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    onVisibleRearSeatHeatingChanged: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    onTempLongPressChanged: {
        //Case long press:
        if(longPress > AppClimateEnum.E_PRESS_NONE){
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_REAR_UPDOWN, longPress)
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

    // Main Menu BG
    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
        // display off for @5w.master
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    function getSourceImageM(typeTemp, level, typeM){
        if(level <= 1)
        {
            return "" //Not show image
        } else if(level === 10){ // AUTO
            level = 5
        } else if(level > 9 && level !== 10){
            level = 9
        } else{
            //Do nothing
        }
        var pathImage = ""
        if(typeTemp === 1){
            pathImage = typeM ? "image://AppHomeScreen/climate/clm_ic_rear_cool_m_0" : "image://AppHomeScreen/climate/clm_ic_rear_cool_b_0"
        }else if(typeTemp === 2){
            pathImage = typeM ? "image://AppHomeScreen/climate/clm_ic_rear_normal_m_0" : "image://AppHomeScreen/climate/clm_ic_rear_normal_b_0"
        }else{
            pathImage = typeM ? "image://AppHomeScreen/climate/clm_ic_rear_warm_m_0" : "image://AppHomeScreen/climate/clm_ic_rear_warm_b_0"
        }
        return (pathImage + (level - 1) + ".png")
    }

    function getSourceImageMTC(typeTemp, level, typeM){
        if(level <= 1){
            return "" //Not show image
        } else if(level === 7)
        {
            level = 5
        } else if(level > 7 && level !== 7){
            level = 7
        } else{
            //Do nothing
        }
        var pathImage = ""
        if(typeTemp >= 2 && typeTemp <= 4){
            pathImage = typeM ? "image://AppHomeScreen/climate/clm_ic_rear_cool_m_0" : "image://AppHomeScreen/climate/clm_ic_rear_cool_b_0"
        }else if(typeTemp >= 5 && typeTemp <= 7){
            pathImage = typeM ? "image://AppHomeScreen/climate/clm_ic_rear_warm_m_0" : "image://AppHomeScreen/climate/clm_ic_rear_warm_b_0"
        }
        return (pathImage + (level - 1) + ".png")
    }

    function finishTempDragAction(){
        if(isTempDragging == true){
            isTempDragging = false
            tempValueTempRear = appClimateModel.valueTempRear
            tempLevelRear = appClimateModel.levelRear
        }
    }

    function finishCurrentAction() {
        if(appClimateModel.currentAction == AppClimateEnum.E_USER_ACTION_SAVE_SETTINGS_MICOM) {
            if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_OK) {
                if(isTempDragging == true){
                    isTempDragging = false
                    tempValueTempRear = appClimateModel.valueTempRear
                    tempLevelRear = appClimateModel.levelRear
                }
                feedBackUpdate = true
            }
            else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_FAIL) {
                feedBackUpdate = false
                //longPress = AppClimateEnum.E_PRESS_NONE
                temp_up.btnPressed = false
                temp_down.btnPressed = false

                if(isTempDragging == true){
                    isTempDragging = false
                    tempValueTempRear = appClimateModel.valueTempRear
                    tempLevelRear = appClimateModel.levelRear
                }
            }
            else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_LOADING) {
                if(appClimateModel.isShowPopupError()) {
                    temp_up.btnPressed = false
                    temp_down.btnPressed = false
                }
            }
        }
    }

    AppClimate_ClimateSetting {
        anchors{
            left: parent.right
            top: parent.top
        }
        isRearClimateScn: true
    }

    Connections{
        target: appClimateModel
        onCurrentActionCompleted:{
            finishCurrentAction()
        }
        onTempDragActionCompleted:{
            finishTempDragAction()
        }
        onSignalAnimationScr: {
            right_left_animation.startAnimation()
        }
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }

    Item
    {
        id: contentArea
        width: 1280
        height: 630
        y: 0
        opacity: 1
        Q_ThemeImage { // Main Menu BG
            id: main_menu_bg
            anchors{
                left: parent.left
                top: parent.top
            }

            themeSource: defineModel.clm_car_rear_bg
        }
        //  visible:  !isMTC
        Q_ThemeImage {
            id: imgBgSlide
            x: 452
            y: 18
            visible: !isMTC
            themeSource: (isClimateOff) ? defineModel.clm_top_temp_bg_d : defineModel.clm_top_temp_bg_n
        }
        //Temp Down Button
        QHMI_Button {
            id: temp_down
            anchors{
                left: parent.left
                leftMargin: 360
                top: parent.top
                topMargin: 22
            }
            visible: !isMTC
            btnWidth: 94
            btnHeight: 94
            icons: ["", "", ""]
            outputBeepOnPressAndHold: true
            leftImages: [defineModel.clm_btn_temp_minus_n, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_f, defineModel.clm_btn_temp_minus_p, defineModel.clm_btn_temp_minus_d]
            mountEnable: true //levelTemp >= appClimateModel.minTemp
            btnDisable: isClimateOff //levelTemp <= appClimateModel.minTemp
            onButtonClicked: {
                if((levelTemp > appClimateModel.minTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && levelTemp > 0 && !isShortPress){
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_REAR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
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
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_REAR_UPDOWN, AppClimateEnum.E_PRESS_DOWN)
            }
        }

        //Temp Up Button
        QHMI_Button {
            id: temp_up
            anchors{
                left: parent.left
                leftMargin: 839
                top: parent.top
                topMargin: 22
            }
            visible: !isMTC
            btnWidth: 94
            btnHeight: 94
            icons: ["", "", ""]
            outputBeepOnPressAndHold: true
            leftImages: [defineModel.clm_btn_temp_plus_n, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_f, defineModel.clm_btn_temp_plus_p, defineModel.clm_btn_temp_plus_d]
            mountEnable: true //levelTemp <= appClimateModel.maxTemp
            btnDisable: isClimateOff //levelTemp >= appClimateModel.maxTemp
            onButtonClicked: {
                if((levelTemp < appClimateModel.maxTemp) && (longPress == AppClimateEnum.E_PRESS_NONE) && !isShortPress) {
                    isShortPress = true
                    resetTimer.restart()

                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_REAR_UPDOWN, AppClimateEnum.E_PRESS_UP)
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
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_TEMP_REAR_UPDOWN, AppClimateEnum.E_PRESS_UP)
            }
        }

        // Temp Level ATC Drag
        Item {
            id: idATC
            x: 456
            y: 18
            width: 382
            height: 100
            visible: !isMTC

            QHMI_Temperature_new_Rear {
                id: rear_temp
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
                anchors.centerIn: rear_temp
                visible: !isMTC && isTouchAndDrag && !tempDisp_Sts
                isEuro: isEU
                isCelcius: tempUnit == 1
                isGeneral: !isEV
                is_MTC: isMTC

                onValueChange: {
                    // 0x01 : LO, 0xFE : HI
                    tempLevelRear = tempCtrTypeA.angleValue;
                    tempX = tempCtrTypeA.coordX
                }
                onButtonRelease: {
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

                            appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_REAR_DRAG, tempCtrTypeA.angleValue);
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

                            appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_REAR_DRAG, tempCtrTypeA.angleValue);
                        }
                    }else{

                        appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_REAR_DRAG, tempCtrTypeA.angleValue);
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
                anchors.centerIn: rear_temp
                visible: !isMTC && isTouchAndDrag && tempDisp_Sts
                is_MTC: isMTC
                //mountEnable: isRearOnOff == 1

                onValueChange: {
                    if(isEV){
                        if(tempCtr.angleValue >= 26){
                            tempCtr.angleValue = 26
                        }else if(tempCtr.angleValue <= 6){
                            tempCtr.angleValue = 6
                        }
                    }

                    tempLevelRear = tempCtr.angleValue;
                    tempX = tempCtr.coordX
                }
                onButtonRelease: {
                    var temp = 0;
                    if(tempDisp_Sts == 1){ // TYPE B
                        // TYPE-B
                        // 0x01 : LO, 0xFE : HI
                        if(isEV){
                            if(tempCtr.angleValue >= 26){
                                tempCtr.angleValue = 26
                            }else if(tempCtr.angleValue <= 6){
                                tempCtr.angleValue = 6
                            }
                        }else{
                            if (tempCtr.angleValue <= 5){
                                tempCtr.angleValue = 0x01;
                            } else if(tempCtr.angleValue >= 27){
                                tempCtr.angleValue = 0xFE;
                            }else{
                                //do nothing
                            }
                        }
                    }
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_REAR_DRAG, tempCtr.angleValue);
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
                level: valueTemp
                isOff: !isClimateOff
            }

            QHMI_DragAndTouch {
                id: tempCtr_MTC
                width: 501
                height: 51
                visible: isMTC && isTouchAndDrag
                is_MTC:  isMTC
                //mountEnable: isRearOnOff == 1
                onValueChange: {
                    tempValueTempRear = tempCtr_MTC.angleValue;
                }

                onButtonRelease: {
                    appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_TEMP_REAR_DRAG, tempCtr_MTC.angleValue);
                }
                onButtonPress: {
                    isTempDragging = true;
                }
            }
        }

        QHMI_OutsideTemp {
            id: ambientTemp_item
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 69
            anchors.right: parent.right
            anchors.rightMargin: 27
            temperatureValue: ambientTemp
            templateUnit: tempUnit
            visible: true
        }

        QHMI_Button_Blower {
            id: item_btn_rear_blower
            LayoutMirroring.enabled: appClimateModel.variantRHD == 1
            anchors {
                right: parent.right
                rightMargin: isMTC ? 259 : 29
                top: parent.top
                topMargin: 532
            }
            level: blowerDisp
            isAutoDisp: false
            mntEnable: true //!isClimateOff
            onButton: isRearOnOff
            isFront: false
            stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt_Rr
            autoStep: appClimateModel.getAutoStep
            onBtnClicked:
            {
                 QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_BLOWER_CLIMATE)
            }
        }

        QHMI_WindDirection_rear_background {
            id: rear_mode_bg
            visible: ((!isClimateOff) || (isOffPlus)) ? true : false
            x: 0
            y: 0
            mode: modeRear
            is_MTC_Model: isMTC
            levelTemp: isMTC ? appClimateModel.valueTempRear : appClimateModel.levelRear
            mainBlowerDisp: blowerDisp
        }

        QHMI_Button { //Button "Wind Direction"
            id: btn_wind_direction
            x: 505
            y: 450
            btnWidth: 270
            btnHeight: 180
            icons: ["", "", ""]
            leftImages: ["image://AppHomeScreen/climate/clm_dic_bottom_btn_n.png", "image://AppHomeScreen/climate/clm_dic_bottom_btn_p.png", "", "", ""]

            onButtonClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_WIND_DIR_CLIMATE)
            }

            QHMI_WindDirection_new {
                id:rear_drv_dir
                visible: true
                mode: modeRear
                mainBlowerDisp: blowerDisp
                isClimateOff: root.isClimateOff
                isOffPlus: root.isOffPlus
            }
        }

        QHMI_Button //Button "Auto"
        {
            id: offAuto
            LayoutMirroring.enabled: appClimateModel.variantRHD == 1
            anchors {
                left: parent.left
                leftMargin: 29
                top: parent.top
                topMargin: 532
            }
            width: 230
            height: 90
            btnWidth: 230
            btnHeight: 90
            icons: ["", "", ""]
            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, "", "", ""]
            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, "", "", ""]
            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, "", "", ""]
            label: TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_AUTO
            txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            labelSize: ConstantModel.FONT_SIZE_36
            visible: !isMTC
            isVisibleToggle: true
            sourceToggle_n: off_src
            sourceToggle_p: on_src
            isAuto: isRearAuto == 1
            onButtonClicked: {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_REAR_AUTO, isRearAuto == 1 ? 0 : 1)
            }
        }

        QHMI_Button //Button "OFF"
        {
            id: btn_Off
            LayoutMirroring.enabled: appClimateModel.variantRHD == 1
            anchors {
                left: parent.left
                leftMargin: isMTC ? 259 : 1021
                top: parent.top
                topMargin: isMTC ? 532 : 442
            }
            width: 230
            height: 90
            btnWidth: 230
            btnHeight: 90
            icons: ["", "", ""]
            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, "", "", ""]
            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, "", "", ""]
            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, "", "", ""]
            label: TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
            txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            labelSize: ConstantModel.FONT_SIZE_36
            onButtonClicked: {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_REAR_BLOWER_OFF, 0)
            }
        }
    }
}
