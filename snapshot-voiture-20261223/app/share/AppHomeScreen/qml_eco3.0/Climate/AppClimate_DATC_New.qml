import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../component/common"
import "../component"

Item {
    id: root
    width: 1920
    height: 630
    y: 90
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool isSmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(isSmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property bool isFullMode: AppHomeModel.isFullMode && AppHomeModel.isWideScr
    property bool isMTC: appClimateModel.isMTC
    property bool variant_RHD: appClimateModel.variantRHD == 1 //RHD
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower

    property string ambientTemp: appClimateModel.ambienTemp

    property int drModeDisp: appClimateModel.drModeDisp
    property bool isDriverOnly: appClimateModel.driverOnly == 1 ? true : false
    property bool isHeat: appClimateModel.heat == 1 ? true : false
    property bool isFrontAuto: appClimateModel.displayAuto == 1
    property bool isFrontAC: appClimateModel.displayAC == 1
    property bool isFrontSYNC: appClimateModel.syncDisp == 1
    property int variant_Temp: appClimateModel.variantTemp

    property int tempUnit: appClimateModel.tempUnit == 2 ? 2 : 1
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isEV: appClimateModel.getEcoType() === 0x08
    property bool isEU: appClimateModel.countryVariant != 12

    property int tempBlower: -1
    property int variantMode: appClimateModel.variantModeValue
    property bool datcOption1: appClimateModel.datcOption1 != 0xFF
    property bool datcOption3: appClimateModel.datcOption3 != 0xFF

    property bool visibleCo2: appClimateModel.co2Warning == 1
    property bool visibleWasherFluid: appClimateModel.datcOption3WshFluid == 1
    property bool visibleAutoDehumidify: appClimateModel.datcoption3AutoDehumidify == 1
    property bool visibleSmartVentialtion: appClimateModel.datcOption1SmartVent == 1
    property bool visibleDefogDefrost: appClimateModel.datcOption3DefoggingLogic == 1
    property bool visibleAutoDefog: appClimateModel.datcOption1Ads == 1
    property bool visibleLockRearClimateControl: appClimateModel.isRearClimateShow || appClimateModel.datcOption1RearLock == 0x01

    property bool isSetVisible: (visibleWasherFluid || visibleAutoDehumidify || visibleSmartVentialtion || visibleDefogDefrost || visibleAutoDefog || visibleLockRearClimateControl)

    //create value for temperature slide
    property int heightSlide: 0
    property int margintopSlide: 0
    property int stepSlide: 0
    property int stepPixel: 0
    property var minTemp: 0
    property int subLevel: tempUnit == 1 ? 2*(minTemp-14) : ((tempDisp_Sts == 0)?(minTemp-57):(minTemp-56))
    property bool isWaitingForFeedback: false

    property bool isVisibleSWRC: false
    property int drvOption: 0
    property int astOption: 0
    property bool isRHD: false
    property int iconSeatHeatVentStatus: 0

    function getValueForDragAndTouch(){
        if(tempDisp_Sts == 0){ //type A
            if(!isEV){ //general
                if(isEU){
                    //for temp C
                    if(tempUnit == 1){
                        heightSlide = 155
                        margintopSlide = 50+9+28
                        stepSlide  = 31
                        stepPixel = 5
                        minTemp = 15
                    }//for temp F
                    else{
                        heightSlide = 150
                        margintopSlide = 50+12+28
                        stepSlide  = 30
                        stepPixel = 5
                        minTemp = 58
                    }
                }
                else{ //AU
                    //for temp C
                    if(tempUnit == 1){
                        heightSlide = 155
                        margintopSlide = 50+9+28
                        stepSlide  = 31
                        stepPixel = 5
                        minTemp = 17
                    }//for temp F
                    else{
                        heightSlide = 150
                        margintopSlide = 50+12+28
                        stepSlide  = 30
                        stepPixel = 5
                        minTemp = 62
                    }
                }
            }
            else{ // EV
                if(isEU){
                    //for temp C
                    if(tempUnit == 1){
                        heightSlide = 155
                        margintopSlide = 50+9+28
                        stepSlide  = 31
                        stepPixel = 5
                        minTemp = 15
                    }//for temp F
                    else{
                        heightSlide = 150
                        margintopSlide = 50+12+28
                        stepSlide  = 30
                        stepPixel = 5
                        minTemp = 58
                    }
                }
                else{ //AU
                    //for temp C
                    if(tempUnit == 1){
                        heightSlide = 155
                        margintopSlide = 50+9+28
                        stepSlide  = 31
                        stepPixel = 5
                        minTemp = 17
                    }//for temp F
                    else{
                        heightSlide = 150
                        margintopSlide = 50+14+28
                        stepSlide  = 29
                        stepPixel = 5
                        minTemp = 62
                    }
                }
            }
        }
        else{ //type B
            heightSlide = 161
            margintopSlide = 50+6+28
            stepSlide  = 23
            stepPixel = 7
            if(tempUnit == 1){
                minTemp = 16.5
            }//for temp F
            else{
                minTemp = 61
            }
        }
    }

    onIsClimateOnChanged: {
        getValueForDragAndTouch()
    }
    onTempUnitChanged: {
        getValueForDragAndTouch()
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
        getValueForDragAndTouch()

        isVisibleSWRC = (steeringWheelHeatingOpt == 1) && ((steeringWheelHeatingSWInf == 1) || (steeringWheelHeatingSWInf == 2))
        drvOption = appClimateModel.driverSeatOption
        astOption = appClimateModel.assistantSeatOption
        isRHD = appClimateModel.isRHD
        iconSeatHeatVentStatus = appClimateModel.iconSeatStatus
    }

    Timer {
        id: feedbackTimer
        interval: 2000
        running: false
        onTriggered: {
            AppHomeModel.popupInfoType = AppHome_Enum.E_POPUP_USM_VCUREADY
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_SHOW_POPUP, 24)
            isWaitingForFeedback = false
        }
    }

    Connections{
        target: appClimateModel
        onSignalAnimationScr: {
            right_left_animation.startAnimation()
        }
    } //connection

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }
    Item {
        id: contentArea
        anchors.fill: parent

        QHMI_OutsideTemp {
            id: ambientTemp_item
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 30
            anchors.left: parent.left
            anchors.leftMargin: 42
            temperatureValue: ambientTemp
            templateUnit: tempUnit
            visible: true
        }

        QHMI_Button_Blower_New {
            id: btn_front_blower
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
            }
            level: blowerDisp
            mntEnable: true //!isClimateOff
            onButton: isClimateOn
            isFront: true
            isAutoDisp: appClimateModel.frontBlwAutoDisp == 2
            stateOfAutoBlower: appClimateModel.getDatcMltAutoBlrTxt
            autoStep: appClimateModel.getAutoStep
            onBtnClicked:
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_BLOWER_FRONT_CLIMATE)
            }
        }

        QHMI_AirCleaning {
            id: airclean
            anchors{
                left: parent.left
                leftMargin: 583
                top: parent.top
                topMargin: 183
            }
            visible: isClimateOn && !isAirCleaningControllable
        }

        QHMI_AirCleaningButton_New {
            id: aircleanButton
            anchors{
                left: parent.left
                leftMargin: 555
                top: parent.top
                topMargin: 147
            }
            visible: isClimateOn && isAirCleaningControllable
        }

        QHMI_SteeringWheelHeatingButton {
            id: steeringWheelButton
            anchors{
                left: parent.left
                leftMargin: 555
                top: parent.top
                topMargin: 345
            }
            visible: isVisibleSWRC
        }

        QHMI_SeatHeatVentButton {
            id: seatButton
            iconSeatStatus: iconSeatHeatVentStatus
            anchors{
                left: parent.left
                leftMargin: 1236
                top: parent.top
                topMargin: 345
            }
            visible: (iconSeatHeatVentStatus != 0)
        }

        QHMI_Button_SeatHeatVentControl {
            id: btnTopLeft
            isHeatSeat: true
            isLeftImage: true
            level: isRHD ? appClimateModel.assistantSeatControl : appClimateModel.driverSeatControl
            seatOption: isRHD ? astOption : drvOption
            anchors {
                left: parent.left
                leftMargin: 87
                top: parent.top
                topMargin: btnBottomLeft.visible ? 141 : 291
            }
            onHeatVentButtonClicked: {
                if(!isWaitingForFeedback) {
                    isWaitingForFeedback = true
                    feedbackTimer.restart()
                    if(isRHD) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_PS, dataRes)
                    }
                    else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_DR, dataRes)
                    }
                }
            }

            onLevelChanged: {
                if(isWaitingForFeedback){
                    isWaitingForFeedback = false
                    feedbackTimer.stop()
                }
            }
        }

        QHMI_Button_SeatHeatVentControl {
            id: btnBottomLeft
            isHeatSeat: false
            isLeftImage: true
            level: isRHD ? appClimateModel.assistantSeatControl : appClimateModel.driverSeatControl
            seatOption: isRHD ? astOption : drvOption
            anchors {
                left: parent.left
                leftMargin: 87
                top: parent.top
                topMargin: btnTopLeft.visible ? 351 : 291
            }
            onHeatVentButtonClicked: {
                if(!isWaitingForFeedback) {
                    isWaitingForFeedback = true
                    feedbackTimer.restart()
                    if(isRHD) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_PS, dataRes)
                    }
                    else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_DR, dataRes)
                    }
                }
            }

            onLevelChanged: {
                if(isWaitingForFeedback){
                    isWaitingForFeedback = false
                    feedbackTimer.stop()
                }
            }
        }

        QHMI_Button_SeatHeatVentControl {
            id: btnTopRight
            isHeatSeat: true
            isLeftImage: false
            level: isRHD ? appClimateModel.driverSeatControl : appClimateModel.assistantSeatControl
            seatOption: isRHD ? drvOption : astOption
            anchors {
                left: parent.left
                leftMargin: 1662
                top: parent.top
                topMargin: btnBottomRight.visible ? 141 : 291
            }
            onHeatVentButtonClicked: {
                if(!isWaitingForFeedback) {
                    isWaitingForFeedback = true
                    feedbackTimer.restart()
                    if(isRHD) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_DR, dataRes)
                    }
                    else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_PS, dataRes)
                    }
                }
            }

            onLevelChanged: {
                if(isWaitingForFeedback){
                    isWaitingForFeedback = false
                    feedbackTimer.stop()
                }
            }
        }

        QHMI_Button_SeatHeatVentControl {
            id: btnBottomRight
            isHeatSeat: false
            isLeftImage: false
            level: isRHD ? appClimateModel.driverSeatControl : appClimateModel.assistantSeatControl
            seatOption: isRHD ? drvOption : astOption
            anchors {
                left: parent.left
                leftMargin: 1662
                top: parent.top
                topMargin: btnTopRight.visible ? 351 : 291
            }
            onHeatVentButtonClicked: {
                if(!isWaitingForFeedback) {
                    isWaitingForFeedback = true
                    feedbackTimer.restart()
                    if(isRHD) {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_DR, dataRes)
                    }
                    else {
                        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_SEAT_CONTROL_PS, dataRes)
                    }
                }
            }

            onLevelChanged: {
                if(isWaitingForFeedback){
                    isWaitingForFeedback = false
                    feedbackTimer.stop()
                }
            }
        }

        QHMI_Temperature_Ctrl_New{ //LHD driver
            LayoutMirroring.enabled: variant_RHD
            z: 1
            anchors {
               top: parent.top
               topMargin: 120
               left: parent.left
               leftMargin: 315
            }
        }

        Q_ThemeImage {
            anchors {
                top: parent.top
                topMargin: 72
                left: parent.left
                leftMargin: 501
            }
            themeSource: defineModel.clm_bg_line_new
        }

        QHMI_WindDirection_background_New {
            anchors {
                top: parent.top
                topMargin: 123
                left: parent.left
                leftMargin: 720
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_WIND_DIR_DR_CLIMATE)
                }
            }
        }

        Q_ThemeImage {
            anchors {
                top: parent.top
                topMargin: 135
                left: parent.left
                leftMargin: 942
            }
            themeSource: defineModel.clm_bg_seat
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_WIND_DIR_DR_CLIMATE)
                }
            }
        }

        Q_ThemeImage {
            anchors {
                top: parent.top
                topMargin: 72
                left: parent.left
                leftMargin: 1416
            }
            themeSource: defineModel.clm_bg_line_new
        }

        QHMI_Temperature_Ctrl_New{
            LayoutMirroring.enabled: variant_RHD
            z: 1
            isPassenger: true
            anchors {
               top: parent.top
               topMargin: 120
               left: parent.left
               leftMargin: 1500
            }
        }

        QHMI_Button_AUTO {
            id: btn_front_auto
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                topMargin: 532
                left: parent.left
                leftMargin: 45
            }
            isAuto: isFrontAuto
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DATC_AUTO, 1)
            }
        }

        QHMI_Button { //Button OFF
            id: btn_Off
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                topMargin: 532
                left: parent.left
                leftMargin: 276
            }
            width: 230
            height: 90
            btnWidth: 230
            btnHeight: 90
            label: TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
            txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            labelSize: 39
            mountEnable: true //!isClimateOff
            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
            onButtonClicked: {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_BLOWER_OFF, 0)
            }
        }

        QHMI_Button_Driver_Only{
            id: btn_DriverOnly
            LayoutMirroring.enabled: variant_RHD
            visible: isEV && appClimateModel.driverOnlySupport
            anchors {
                top: parent.top
                topMargin: 532
                left: parent.left
                leftMargin: 507
            }
            mntEnable: true //!isClimateOff
            onButton: isDriverOnly
            onBtnClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DR_ONLY, (isDriverOnly ? 0 : 1))
            }
        }

        QHMI_Button_AC {
            id: btn_front_ac
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                topMargin: 532
                right: parent.right
                rightMargin: (btn_Heat.visible) ? 507 : 276
            }
            isAuto: isFrontAC
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_AC, (isFrontAC ? 0 : 1))
            }
        }

        QHMI_Button_HEAT{
            id: btn_Heat
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                topMargin: 532
                right: parent.right
                rightMargin: 276
            }
            onButton: isHeat
            visible: isEV && appClimateModel.heatSupport
            mntEnable: true //!isClimateOff
            onBtnClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_HEAT, (isHeat ? 0 : 1))
            }
        }

        QHMI_Button_SYNC {
            id: btn_front_sync
            LayoutMirroring.enabled: variant_RHD
            anchors {
                top: parent.top
                topMargin: 532
                right: parent.right
                rightMargin: 45
            }
            isAuto: isFrontSYNC
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_SYNC, (isFrontSYNC ? 0 : 1))
            }
        }

        QHMI_Button { //Button "Wind Direction"
            id: btn_wind_direction
            anchors {
                top: parent.top
                topMargin: 450
                horizontalCenter: parent.horizontalCenter
            }
            width: 270
            height: 180
            btnWidth: 270
            btnHeight: 180
            mountEnable: true //!isClimateOff
            icons: ["", "", ""]
            leftImages: ["image://AppHomeScreen/climate/clm_dic_bottom_btn_n.png", "image://AppHomeScreen/climate/clm_dic_bottom_btn_p.png"]
            onButtonClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_WIND_DIR_DR_CLIMATE)
            }
            QHMI_WindDirection_new {
                id: front_drv_dir
                visible: true
                mode: drModeDisp
                mainBlowerDisp: blowerDisp
                isClimateOff: root.isClimateOff
                isOffPlus: root.isOffPlus
            }
        }
    }
}
