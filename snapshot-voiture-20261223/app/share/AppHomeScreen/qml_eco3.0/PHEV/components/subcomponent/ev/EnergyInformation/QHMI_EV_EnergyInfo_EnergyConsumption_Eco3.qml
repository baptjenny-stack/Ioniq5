import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

QRootScreen{
    id: root
    property bool isUseWideScreenProperty: true
    property bool isWideScreen: root.isUseWideScreenProperty ? (AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH) : false
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC
    property bool isLowBatery: AppPHEVModel.lowBatteryWarnType !== APPENUMS.E_GREEN_BATTERY
    property string batterySource: isLowBatery ? defineModel.ev_etc_battery_l_red : defineModel.ev_etc_battery_l
    property string batteryLvlSource:batterySource.replace("@", detailSource)
    property string detailSource: {
        if (AppPHEVModel.display_Batlevel < 0){
            return "20"
        }
        else if(AppPHEVModel.batCapacity >= 0 && AppPHEVModel.batCapacity <= 10){
            return (20 -AppPHEVModel.batCapacity).toString()
        }
        else if(AppPHEVModel.batCapacity > 10 && AppPHEVModel.batCapacity < 21){
            return "0" + (20 -AppPHEVModel.batCapacity).toString()
        }
        else{
            return "20"
        }
    }

    property int pwrInstantHeatBattery:
    {
        if(AppPHEVModel.pwrInstantHeat < 0 && AppPHEVModel.pwrInstantBattery < 0)
        {
            return -2
        }else if(AppPHEVModel.pwrInstantHeat < 0)
        {
            return AppPHEVModel.pwrInstantBattery
        }else if(AppPHEVModel.pwrInstantBattery < 0)
        {
            return AppPHEVModel.pwrInstantHeat
        }else
        {
            return AppPHEVModel.pwrInstantHeat + AppPHEVModel.pwrInstantBattery
        }
    }



    /******************************************  FUNCTION ****************************************/

    function getImgType(){
        var imgType = ""
        if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SEDAN){
            imgType = "sedan"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_HATCH){
            imgType = "hatch"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SUV){
            imgType = "suv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_MPV){
            imgType = "mpv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_WAGON){
            imgType = "wagon"
        }else{
            imgType = ""
        }
        return imgType
    }

    /******************************************  UI **********************************************/
    /***********************************************************************************************/

    Item {
        id: content21
        width: 1280
        height: 540
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: isWideScreen ? 156 : 0

        QEVEco3Item_consumption{
            id: drivetrain
            anchors {
                left: parent.left
                leftMargin: 30
                top: parent.top
                topMargin: 24
            }
            name: TranslationsModel.STR_EV_DRIVING
            upValue: AppPHEVModel.pwrInstantDrivingKw >= -512 ? AppPHEVModel.pwrInstantDrivingKw : "0.00"
            upUnit: TranslationsModel.STR_EV_VARI_KW.replace("[#]", "").trim()
            downValue: AppPHEVModel.drivingPercent <= 0 ? "0" : AppPHEVModel.drivingPercent
            downUnit: TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]","").trim()
        }

        QEVEco3Item_consumption{
            id: climate
            anchors {
                left: parent.left
                leftMargin: 339
                top: parent.top
                topMargin: 24
            }
            name: TranslationsModel.STR_EV_CLIMATE
            upValue: AppPHEVModel.consumptionPower >= 0 ? (AppPHEVModel.consumptionPower/ConstantModel.CONVERT_W2KWH).toFixed(2) : "0.00"
            upUnit: TranslationsModel.STR_EV_VARI_KW.replace("[#]", "").trim()
            downValue: AppPHEVModel.climatePercent == -1 ? "---" : (AppPHEVModel.climatePercent <= 0 ? "0" : AppPHEVModel.climatePercent)
            downUnit: TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]","").trim()
        }

        QEVEco3Item_consumption{
            id: electric
            anchors {
                left: parent.left
                leftMargin: 648
                top: parent.top
                topMargin: 24
            }
            name: TranslationsModel.STR_EV_ELECTRONICS
            upValue: AppPHEVModel.pwrInstantEclectric >= 0 ? (AppPHEVModel.pwrInstantEclectric/ConstantModel.CONVERT_W2KWH).toFixed(2) : "0.00"
            upUnit: TranslationsModel.STR_EV_VARI_KW.replace("[#]", "").trim()
            downValue: AppPHEVModel.electronicPercent == -1 ? "---" : (AppPHEVModel.electronicPercent <= 0 ? "0" : AppPHEVModel.electronicPercent)
            downUnit: TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "").trim()
        }

        QEVEco3Item_consumption{
            id: battery_care
            anchors {
                left: parent.left
                leftMargin: 957
                top: parent.top
                topMargin: 24
            }
            name: TranslationsModel.STR_EV_BATTERY_CARE
            upValue: pwrInstantHeatBattery >= 0 ? (pwrInstantHeatBattery/ConstantModel.CONVERT_W2KWH).toFixed(2) : "0.00"
            upUnit: TranslationsModel.STR_EV_VARI_KW.replace("[#]", "").trim()
            downValue: AppPHEVModel.heatBatteryPercent == -1 ? "---" : (AppPHEVModel.heatBatteryPercent <= 0 ? "0" : AppPHEVModel.heatBatteryPercent)
            downUnit: TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "").trim()
        }

        Q_ThemeImage {
            id: carImg
            width: sourceSize.width
            height: sourceSize.height
            anchors {
                left: parent.left
                leftMargin: 378
                top: parent.top
                topMargin: 267
            }
            themeSource: root.isLowBatery ? defineModel.ev_etc_eu_vehicle_war.replace("@", getImgType()) : defineModel.ev_etc_eu_vehicle_nor.replace("@", getImgType())
        }

        Q_ThemeImage {
            id: batteryLvl
            width: sourceSize.width
            height: sourceSize.height
            anchors {
                left: parent.left
                leftMargin: 479
                top: parent.top
                topMargin: 372
            }
            themeSource: batteryLvlSource
        }

        Q_ThemeImage {
            id: batteryCharging
            visible:AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
            width: sourceSize.width
            height: sourceSize.height
            anchors {
                left: parent.left
                leftMargin: 479
                top: parent.top
                topMargin: 372
            }
            themeSource: defineModel.ev_etc_battery_l_charging
        }

        Q_ThemeImage {
            id: batteryCover
            width: sourceSize.width
            height: sourceSize.height
            anchors {
                left: parent.left
                leftMargin: 378
                top: parent.top
                topMargin: 267
            }
            themeSource: defineModel.ev_etc_battery_l_cover.replace("@", getImgType())
        }

        Q_ThemeImage {
            id: link01
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_etc_eu_link_l_01
            anchors {
                left: parent.left
                leftMargin: 169
                top: parent.top
                topMargin: 267
            }
        }

        Q_ThemeImage {
            id: link04
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_etc_eu_link_l_04
            anchors {
                left: parent.left
                leftMargin: 595
                top: parent.top
                topMargin: 267
            }
        }

        Q_ThemeImage {
            id: link02
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_etc_eu_link_l_02
            anchors {
                left: parent.left
                leftMargin: 469
                top: parent.top
                topMargin: 267
            }
        }

        Q_ThemeImage {
            id: link03
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_etc_eu_link_l_03
            anchors {
                left: parent.left
                leftMargin: 639
                top: parent.top
                topMargin: 267
            }
        }

        QText {
            id : sumaryTxt
            fontSize: 28
            color: HomeThemeHelper.normalTextColor
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.top
                verticalCenterOffset: 507
            }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: TranslationsModel.STR_EV_ENERGY_CONSUMPTION_SUMMARY
        }
    }

    Component.onCompleted: {
        console.log("QHMI_EV_EnergyInfo_EnergyConsumption.qml onCompleted!")
        AppPHEVModel.setPowerConsumptionTimer(true)
    }

    Component.onDestruction: {
        AppPHEVModel.setPowerConsumptionTimer(false)
    }

}
