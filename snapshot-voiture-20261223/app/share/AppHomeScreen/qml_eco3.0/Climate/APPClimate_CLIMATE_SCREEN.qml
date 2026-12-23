import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import "../component/common"

Rectangle {
    id: idClimateAppMain
    color: !isDay? "#000000"  : "#FFFFFF"
    width: (AppHomeModel.isFullMode && AppHomeModel.isWideScr)? 1920 : 1280
    height: 720

    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int mainBlower: appClimateModel.mainBlower
    property int tempUnit: appClimateModel.tempUnit
    property int drModeDisp: appClimateModel.drModeDisp
    property int psModeDisp: appClimateModel.psModeDisp
    property int displayAUTO: appClimateModel.displayAuto
    property int displayAC: appClimateModel.displayAC
    property int datc_OpSts: appClimateModel.datcOpSts
    property int variant_Temp: appClimateModel.variantTemp
    property int variant_RHD: appClimateModel.variantRHD
    property int co2Warning: appClimateModel.co2Warning
    property int diagMode: appClimateModel.diagMode
    property int selfDiagDisp: appClimateModel.seftDiagDisp
    property int countryVariant: appClimateModel.countryVariant
    property int smartVentDisp: appClimateModel.smartVentDisp
    property int autoDefSystemStatus: appClimateModel.autoDefSystemStatus
    property int autoDefSystemBlink: appClimateModel.autoSystemBlink
    property int datcOption1Ads: appClimateModel.datcOption1Ads
    property int rearBlowerDisp: appClimateModel.rearBlowerDisp
    property string driver1 : TranslationsModel.STR_CLIMATE_DRIVER
    property string rear1  : TranslationsModel.STR_CLIMATE_REAR
    property string passenger1 : TranslationsModel.STR_CLIMATE_PASSENGER
    property string outside : "Outside" // TranslationsModel.STR_CLIMATE_OUTSIDE
    property int syncDisp: appClimateModel.syncDisp
    property string ambientTemp: appClimateModel.ambienTemp
    property bool isDriverOnly: appClimateModel.driverOnly == 1
    property int levelDriver: appClimateModel.levelDriver
    property int levelPassenger: appClimateModel.levelPassenger
    property int levelRear: appClimateModel.levelRear
    property bool isFullMode: AppHomeModel.isFullMode && AppHomeModel.isWideScr
    property bool isEU: appClimateModel.countryVariant != 12
    property bool condition: appClimateModel.variantRHD
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    //property bool isUSMOnOff: AppHomeModel.vehicleExternalFlag
    //property bool isUSMOnOff: AppHomeModel.isVehicleHide
    property bool datcOption1: appClimateModel.datcOption1 != 0xFF
    property bool datcOption3: appClimateModel.datcOption3 != 0xFF
    property bool datcOption5: appClimateModel.datcOption5 != 0xF
    property bool supportRearScreen: AppRearSeatModel.isSupportRCC
    property bool isRearClimateScn: false
    property bool visibleRearClimateControl: false
    property bool visibleSeatHeating: (appClimateModel.seatHeatingValue >= 1 && appClimateModel.seatHeatingValue <= 8) && appClimateModel.seatHeatingValue != 5 && appClimateModel.seatHeatingValue != 8
    property bool visibleRearSeatHeating: (appClimateModel.rearSeatHeatingVal >= 1 && appClimateModel.rearSeatHeatingVal <= 5)

    property bool visibleWasherFluid: !datcOption3 ? false : appClimateModel.datcOption3WshFluid == 1
    property bool visibleAutoDehumidify: !datcOption3 ? false : appClimateModel.datcoption3AutoDehumidify == 1
    property bool visibleSmartVentialtion: !datcOption1 ? false : appClimateModel.datcOption1SmartVent == 1
    property bool visibleDefogDefrost: !datcOption3 ? false : appClimateModel.datcOption3DefoggingLogic == 1
    property bool visibleAutoDefog: !datcOption1 ? false : appClimateModel.datcOption1Ads == 1
    property bool visibleLockRearClimateControl:  appClimateModel.isRearClimateShow || (!datcOption1 ? false : appClimateModel.datcOption1RearLock == 0x01)
    property bool visibleAutoDry: !datcOption5 ? false : appClimateModel.datcOption5AutoDry == 1
    property bool isSetVisible: (visibleWasherFluid || visibleAutoDehumidify || visibleSmartVentialtion || visibleDefogDefrost || visibleAutoDefog || visibleLockRearClimateControl || visibleAutoDry)

    property bool isFrontControl: appClimateModel.getControllable == 1
    property int stateOfAutoBlrDri: appClimateModel.getDatcMltAutoBlrTxt
    property int stateOfAutoBlwPas: appClimateModel.getDatcMltAutoBlrTxt_Ps
    property int stateOfAutoBlwRear: appClimateModel.getDatcMltAutoBlrTxt_Rr
    property var listOptionMenu: []
    property bool isAirCleaningControllable: appClimateModel.airPurifierButton == 0 && appClimateModel.getControllable == 1
    property bool isFrench: AppHomeModel.language == AppHome_Enum.E_LANGUAGE_FR
    property bool isEcoNewUI: AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_NE || AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_CE
    property bool visibleClimateSetting: !(appClimateModel.diagMode == 1 && !appClimateModel.statusLcdType) && !(isEcoNewUI && appClimateModel.vehicleMode == 1 && isFrontControl && (variant_Temp == 0))
    property int steeringWheelHeatingSWInf: appClimateModel.steeringWheelHeatingSWInf
    property int steeringWheelHeatingOpt: appClimateModel.steeringWheelHeatingOpt

    // Main Menu BG
    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
    }


    function getlistOptionMenu(){
        listOptionMenu = [
                    {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                ]
        if(supportRearScreen){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_REAR_CLIMATE_SCREEN,   label:  TranslationsModel.STR_CLIMETE_REAR_CLIMATE_CONTROL_TITME, isItemSelect: false, isEnabled: true})
        }
        if(visibleSeatHeating && !isEcoNewUI){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_FRONT_HEAT,  label: TranslationsModel.getDefineLocalize(appClimateModel.getLabelFrontSeat()), isItemSelect: false, isEnabled: true})
        }
        if(visibleRearSeatHeating && !isEcoNewUI){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_REAR_SEAT_HEATING,  label: TranslationsModel.getDefineLocalize(appClimateModel.getLabelRearSeat()), isItemSelect: false, isEnabled: true})
        }
        if(isSetVisible){
            listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_CLIMATE_SETTING,   label: TranslationsModel.STR_CLIMATE_MENU_CLIMATE_SETTING, isItemSelect: false, isEnabled: true})
        }
        listOptionMenu.push({indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + TranslationsModel.STR_CLIMATE_TITLE, isItemSelect: false, isEnabled: true})
        return listOptionMenu
    }

    onVisibleSeatHeatingChanged: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    onVisibleRearSeatHeatingChanged: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    Component.onCompleted: {
        console.log("appClimateModel.datcOption1 = " + appClimateModel.datcOption1 +
                    ", appClimateModel.datcOption3 = " + appClimateModel.datcOption3 +
                    ", datcOption1 = " + datcOption1 + 
                    ", datcOption3 = " + datcOption3 +
                    ", visibleWasherFluid = " + visibleWasherFluid +
                    ", visibleAutoDehumidify = " + visibleAutoDehumidify +
                    ", visibleSmartVentialtion = " + visibleSmartVentialtion +
                    ", visibleDefogDefrost = " + visibleDefogDefrost +
                    ", visibleAutoDefog = " + visibleAutoDefog +
                    ", visibleLockRearClimateControl = " + visibleLockRearClimateControl +
                    ", isSetVisible = " + isSetVisible +
                    ", isEcoNewUI = " + isEcoNewUI)
        // display off for @5w.master
        AppHomeModel.listOptMenu = Qt.binding(function(){return getlistOptionMenu()})
    }

    AppClimate_ClimateSetting {
        x: 1280
        y: 90
        isRearClimateScn: false
        visible: visibleClimateSetting
        visibleRearClimateControl: false //HKGENVW-62306 remove rear climate button on climate full screen
    }

    // Vehicle Mode loader
    Loader {
        id: idVehicleModeLoader
        source: {
            console.log("Test screen: diagMode = "+appClimateModel.diagMode+", statusLcdType = "+appClimateModel.statusLcdType+", vehicleMode = "+appClimateModel.vehicleMode+",isFrontControl = "+isFrontControl)
            if((appClimateModel.diagMode == 1 || appClimateModel.datcOpSts == 3) && !appClimateModel.statusLcdType)
                return "AppClimate_Dialog.qml"
            else if (appClimateModel.vehicleMode == 0 && !isFrontControl)
                return "AppClimate_FATC_DisplayOnly.qml"
            else if (appClimateModel.vehicleMode == 0 && isFrontControl)
                return "AppClimate_FATC_Screen.qml"
            else if (appClimateModel.vehicleMode == 2 && !isFrontControl)
                return "AppClimate_3Zone_DisplayOnly.qml"
            else if (appClimateModel.vehicleMode == 2 && isFrontControl)
                return "AppClimate_3Zone.qml"
            else if (appClimateModel.vehicleMode == 1 && !isFrontControl)
                return "AppClimate_DATC_DisplayOnly.qml"
            else if (appClimateModel.vehicleMode == 1 && isFrontControl){
                if(variant_Temp == 0)
                    if (isEcoNewUI)
                        return "AppClimate_DATC_New.qml"
                    else
                        return "AppClimate_DATC.qml"
                else if(variant_Temp == 1)
                    return "AppClimate_DATC_DUAL.qml"
                else if(variant_Temp == 2 || variant_Temp == 4 || variant_Temp == 5)
                    return "AppClimate_DATC_RearBlower_Screen.qml"
            }
            else
                return "AppClimate_DATC.qml"
        }
    }
}

