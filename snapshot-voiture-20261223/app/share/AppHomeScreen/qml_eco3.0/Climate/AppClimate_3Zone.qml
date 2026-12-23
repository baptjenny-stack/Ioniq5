import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../component/common"
import "../component"

Rectangle {
    id: root
    color: !isDay? "#000000"  : "#FFFFFF"
    width: 1280
    height: 630
    y: 90
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property bool isFullMode: AppHomeModel.isFullMode && AppHomeModel.isWideScr
    property bool isMTC: appClimateModel.isMTC
    property bool condition: appClimateModel.variantRHD == 1 //RHD
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower

    property string ambientTemp: appClimateModel.ambienTemp

    property int drModeDisp: appClimateModel.drModeDisp
    property bool driverOnly: appClimateModel.driverOnly == 1 ? true : false
    property bool isHeat: appClimateModel.heat == 1 ? true : false
    property bool isFrontAuto: appClimateModel.displayAuto == 1
    property bool isFrontAC: appClimateModel.displayAC == 1
    property bool isFrontSYNC: appClimateModel.syncDisp == 1

    property int tempUnit: appClimateModel.tempUnit == 2 ? 2 : 1
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isEV: appClimateModel.getEcoType() == 0x08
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
                        heightSlide = 145
                        margintopSlide = 50+14+28
                        stepSlide  = 29
                        stepPixel = 5
                        minTemp = 15.5
                    }//for temp F
                    else{
                        heightSlide = 140
                        margintopSlide = 50+17+28
                        stepSlide  = 28
                        stepPixel = 5
                        minTemp = 59
                    }
                }
                else{ //AU
                    //for temp C
                    if(tempUnit == 1){
                        heightSlide = 145
                        margintopSlide = 50+14+28
                        stepSlide  = 29
                        stepPixel = 5
                        minTemp = 17.5
                    }//for temp F
                    else{
                        heightSlide = 140
                        margintopSlide = 50+17+28
                        stepSlide  = 28
                        stepPixel = 5
                        minTemp = 63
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
        width: 1280
        height: 630
        clip: true
        y: 0
        opacity: 1
        Q_ThemeImage{
            x: 0
            y: 0
            themeSource: "image://AppHomeScreen/climate/clm_car_bg.png"
            visible: true
        }
        QHMI_CO2Item{
            x: 183
            y: 36
            width: 129
            height: 66
            visible: visibleCo2
            mountEnable: false
        }

        QHMI_OutsideTemp {
            id: ambientTemp_item
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 69
            anchors.right: parent.right
            anchors.rightMargin: 171
            temperatureValue: ambientTemp
            templateUnit: tempUnit
            visible: true
        }

        QHMI_WindDirection_drv_background { //Climate Mode DRIVER (Left)
            id: driver_mode
            visible: isClimateOn || isOffPlus
            topVisible: true
            x: 0
            y: 0
            mode: drModeDisp
            isClimateOffPlus: isOffPlus
            levelTemp: levelDriver
        }

        QHMI_WindDirection_psg_background { //Climate Mode Passenger (Right)
            id: driver_Psmode
            visible: isClimateOn && !driverOnly || isOffPlus
            topVisible: false
            x: 0
            y: 0
            mode: drModeDisp
            isClimateOffPlus: isOffPlus
            levelTemp: levelDriver
        }

        QHMI_Temperature_Ctrl_Left{ //LHD driver
            x: !condition ? 42 : 1145
            y: 16
        }
        QHMI_Temperature_Ctrl_Right{
            x: !condition ? 1145 : 42
            y: 16
        }
        QHMI_Button_Blower {
            id: btn_front_blower
            visible: true
            anchors {
                left: parent.left
                leftMargin: 29
                top: parent.top
                topMargin: 532
            }
            level: blowerDisp
            mntEnable: true //!isClimateOff
            onButton: isClimateOn
            isFront: true
            isAutoDisp: appClimateModel.frontBlwAutoDisp == 2
            stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt
            autoStep: appClimateModel.getAutoStep
            onBtnClicked:
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_BLOWER_FRONT_CLIMATE)
            }
        }
        QHMI_Button_Driver_Only{
            id: btn_driver_only
            visible: true
            anchors {
                left: parent.left
                leftMargin: 29
                top: parent.top
                topMargin: 442
            }
            mntEnable: true //!isClimateOff
            onButton: driverOnly//isClimateOn && driverOnly
            onBtnClicked:
            {
                var data = driverOnly ? 0 : 1;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DR_ONLY, data)
            }
        }

        QHMI_Button_AUTO {
            id: btn_front_auto
            visible: true
            anchors {
                top: parent.top
                topMargin: 532
                left: parent.left
                leftMargin: 259
            }
            isAuto: isFrontAuto//isClimateOn && isFrontAuto
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DATC_AUTO, 1)
            }
        }
        QHMI_Button_AC {
            id: btn_front_ac
            visible: true
            anchors {
                top: parent.top
                topMargin: 532
                right: parent.right
                rightMargin: 259
            }
            isAuto: isFrontAC//isClimateOn && isFrontAC
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                var data = isFrontAC ? 0 : 1;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_AC, data)
            }
        }
        QHMI_Button_SYNC {
            id: btn_front_sync
            visible: true
            anchors {
                top: parent.top
                topMargin: 532
                right: parent.right
                rightMargin: 29
            }
            isAuto: isFrontSYNC//isClimateOn && isFrontSYNC
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                var data = isFrontSYNC ? 0 : 1;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_SYNC, data)
            }
        }
        QHMI_Button_HEAT{
            anchors {
                top: parent.top
                topMargin: 442
                right: parent.right
                rightMargin: 29
            }
            onButton: isHeat//isClimateOn && isHeat
            visible: true
            mntEnable: true //!isClimateOff
            onBtnClicked:
            {
                var data = isHeat ? 0 : 1;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_HEAT, data)
            }
        }

        QHMI_Button { //Button "Wind Direction"
            id: btn_wind_direction
            x: 505
            y: 450
            btnWidth: 270
            btnHeight: 180
            mountEnable: true //!isClimateOff
            icons: ["", "", ""]
            leftImages: ["image://AppHomeScreen/climate/clm_dic_bottom_btn_n.png", "image://AppHomeScreen/climate/clm_dic_bottom_btn_p.png","","",""]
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
