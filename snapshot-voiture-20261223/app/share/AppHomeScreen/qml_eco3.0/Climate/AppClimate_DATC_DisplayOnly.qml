import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../component/common"
import "../component"

Item {
    id: idClimateAppMain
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
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower
    property int variant_Temp: appClimateModel.variantTemp
    property string ambientTemp: appClimateModel.ambienTemp
    property int levelDriver: appClimateModel.levelDriver
    property int levelPassenger: appClimateModel.levelPassenger

    property int drModeDisp: appClimateModel.drModeDisp
    property bool isDriverOnly: appClimateModel.driverOnly == 1 ? true : false
    property bool isHeat: appClimateModel.heat == 1 ? true : false
    property bool isFrontAuto: appClimateModel.displayAuto == 1
    property bool isFrontAC: appClimateModel.displayAC == 1
    property bool isFrontSYNC: appClimateModel.syncDisp == 1
    property bool variant_RHD: appClimateModel.variantRHD == 1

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

    Component.onCompleted: {
        right_left_animation.startAnimation()
    }

    Connections{
        target: appClimateModel
        onAutoDefSystemBlinkChanged: {
            if(drModeDisp == 6){
                aniAutoDef.running=true
            }
        }
        onSignalAnimationScr: {
            right_left_animation.startAnimation()
        }
    } //connection

    // Auto Defog Icon Blinking
    SequentialAnimation {
        id:aniAutoDef
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 1.0; duration: 300}
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 1.0; duration: 300}
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: (variant_RHD ? driver_Psmode : driver_mode); property: "opacity"; to: 1.0; duration: 300}
    }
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
        QHMI_OutsideTemp {
            id: ambientTemp_item
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 69
            anchors.left: parent.left
            anchors.leftMargin: 30
            temperatureValue: ambientTemp
            templateUnit: tempUnit
            visible: true
        }

        QHMI_WindDirection_drv_background { //Climate Mode DRIVER (Left)
            id: driver_mode
            visible: (isClimateOn || isOffPlus) && (!variant_RHD || !isDriverOnly)
            topVisible: !variant_RHD
            x: 0
            y: 0
            mode: drModeDisp
            isClimateOffPlus: isOffPlus
            levelTemp: !variant_RHD ? levelDriver : levelPassenger
        }

        QHMI_WindDirection_psg_background { //Climate Mode Passenger (Right)
            id: driver_Psmode
            visible: (isClimateOn || isOffPlus) && ( variant_RHD || !isDriverOnly)
            topVisible: variant_RHD
            x: 0
            y: 0
            mode: drModeDisp
            levelTemp: !variant_RHD ? levelPassenger : levelDriver
            isClimateOffPlus: isOffPlus
        }
        QHMI_TemperatureText { // Driver Temp
            id: inter_items
            visible: isClimateOn
            anchors {
                top: parent.top   ; topMargin: 60
                left: parent.left ; leftMargin: 330
            }
            temperatureName:  variant_RHD ? passenger1 : driver1 // DRIVER
            templateUnit: tempUnit
            level: variant_RHD ? levelPassenger : levelDriver
            statusOff: variant_RHD && isDriverOnly
        }//inter_items
        QHMI_TemperatureText { // Passenger Temp
            id: inter_Psitems
            visible: isClimateOn
            anchors {
                top: parent.top   ; topMargin: 60
                left: parent.left ; leftMargin: 800
            }
            temperatureName: variant_RHD ? driver1 : passenger1//"PASSENGER"
            templateUnit: tempUnit
            level: variant_RHD ? levelDriver : levelPassenger
            statusOff: !variant_RHD && isDriverOnly
        }//inter_items

        QHMI_AirCleaning {
            id: airclean
            anchors{
                top: parent.top
                topMargin: 352
                horizontalCenter: parent.horizontalCenter
            }
            visible: isClimateOn
        }

        QHMI_WindStep_New { // 바람 세기 표기
            anchors {
                top: parent.top   ; topMargin: 441
                left: parent.left ; leftMargin: 490
            }
            windValue: mainBlower
            isSmartVent: smartVentDisp > 0
            isFront: true
            isAdsOff: smartVentDisp <= 0 && datcOption1Ads == 0x1 && autoDefSystemStatus == 0
            stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt
            visible: isClimateOn
        }
        QHMI_DATC_Foster_DisPlayOnly{
            anchors {
                top: parent.top   ; topMargin: 540
                left: parent.left ; leftMargin: 0
            }
        }
        //
        QHMI_Off { //Start DATC OFF
            anchors {
                top: parent.top   ; topMargin: 441
                left: parent.left ; leftMargin: 490
            }
            visible: isClimateOff
        }
    }
}
