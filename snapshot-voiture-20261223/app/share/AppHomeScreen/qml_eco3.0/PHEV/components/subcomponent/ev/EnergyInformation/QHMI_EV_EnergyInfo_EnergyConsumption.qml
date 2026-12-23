import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

QSubScreenCenter{
    id: root
    y: ConstantModel.MENU_BAR_HEIGHT
    screenTitle: TranslationsModel.STR_EV_ELECTROCITY_USE
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC
    property bool isLowBatery: AppPHEVModel.batLevel <= AppPHEVModel.percentLowSoc

    property string batterySource: isLowBatery ? (isWideScreen ? "ev/ev_etc_battery_l_red_" : "ev/ev_etc_battery_s_red_") :
                                                 (isWideScreen ?  "ev/ev_etc_battery_l_"   :  "ev/ev_etc_battery_s_")

    property string imgSource:ConstantModel.IMAGE_PROVIDER + batterySource + detailSource

    property string detailSource: switch(AppPHEVModel.batCapacity)
                              {
                               case 0:  return "20.png"
                               case 1:  return "19.png"
                               case 2:  return "18.png"
                               case 3:  return "17.png"
                               case 4:  return "16.png"
                               case 5:  return "15.png"
                               case 6:  return "14.png"
                               case 7:  return "13.png"
                               case 8:  return "12.png"
                               case 9:  return "11.png"
                               case 10: return "10.png"
                               case 11: return "09.png"
                               case 12: return "08.png"
                               case 13: return "07.png"
                               case 14: return "06.png"
                               case 15: return "05.png"
                               case 16: return "04.png"
                               case 17: return "03.png"
                               case 18: return "02.png"
                               case 19: return "01.png"
                               case 20: return "00.png"
                               default: return "20.png"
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
    function getY(data){
        return (data - 90)
    }


    /******************************************  UI **********************************************/
    /***********************************************************************************************/
    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         anchors.left: parent.left
         anchors.top: parent.top
         anchors.topMargin: 90
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
     }

//QEVEco3Item_consumption.qml
    Item {
        id: contentArea
        anchors.fill: parent
        Q_ThemeImage{
            id: vehicle
            themeSource:isWideScreen ? defineModel.ev_etc_eu_vehicle_l : defineModel.ev_etc_eu_vehicle_s
            height: sourceSize.height
            width: sourceSize.width
            x: isWideScreen ? 503 : 276
            y: isWideScreen ? getY(249) : getY(287)
        }

        Q_ThemeImage{
            id: vehicle_battery
            themeSource: imgSource
            height: sourceSize.height
            width: sourceSize.width
            x: isWideScreen ? 753 : 473
            y: isWideScreen ? getY(428) : getY(440)
        }

        Q_ThemeImage{
            id: vehicle_charging
            themeSource:isWideScreen ? defineModel.ev_etc_battery_l_charging : defineModel.ev_etc_battery_s_charging
            height: sourceSize.height
            width: sourceSize.width
            x: isWideScreen ? 753 : 473
            y: isWideScreen ? getY(428) : getY(440)
            visible:AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
        }

        Q_ThemeImage{
            id: vehicle_cover
            themeSource: isWideScreen ? defineModel.ev_etc_battery_l_cover : defineModel.ev_etc_battery_s_cover
            height: sourceSize.height
            width: sourceSize.width
            x: isWideScreen ? 503 : 276
            y: isWideScreen ? getY(249) : getY(287)
        }


        Q_ThemeImage{
            id: link_01
            themeSource:isWideScreen ? defineModel.ev_etc_eu_link_l_01 : defineModel.ev_etc_eu_link_s_01
            height: sourceSize.height
            width: sourceSize.width
            x:isWideScreen ?  462 : 315
            y: getY(252)
        }

        Q_ThemeImage{
            id: link_02
            themeSource:isWideScreen ? defineModel.ev_etc_eu_link_l_02 : defineModel.ev_etc_eu_link_s_02
            height: sourceSize.height
            width: sourceSize.width
            x: isWideScreen ? 1125 : 772
            y: getY(231)
        }

        Q_ThemeImage{
            id: link_03
            themeSource: isWideScreen ? defineModel.ev_etc_eu_link_l_03 : defineModel.ev_etc_eu_link_s_03
            height: sourceSize.height
            width: sourceSize.width
            x:isWideScreen ? 312 : 192
            y: getY(444)
        }

        Q_ThemeImage{
            id: link_04
            themeSource: isWideScreen ? defineModel.ev_etc_eu_link_l_04 : defineModel.ev_etc_eu_link_s_04
            height: sourceSize.height
            width: sourceSize.width
            x:isWideScreen ? 1176 : 801
            y: getY(420)
        }


        QEVEco3Item_consumption{
            id: battery_care
            name: TranslationsModel.STR_EV_BATTERY_CARE

            values:  AppPHEVModel.heatBatteryPercent == -1 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "---") : (AppPHEVModel.heatBatteryPercent <= 0 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "0") : AppPHEVModel.heatBatteryPercent + TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]",''))

            instants: pwrInstantHeatBattery >= 0 ? TranslationsModel.STR_EV_VARI_KW.replace("[#]",(pwrInstantHeatBattery/ConstantModel.CONVERT_W2KWH).toFixed(2))
                                                 : TranslationsModel.STR_EV_VARI_KW.replace("[#]", "0.00")

            iconImg: defineModel.ev_etc_eu_battery_care
            x:isWideScreen ?  264 : 105
            y: getY(177)
        }

        QEVEco3Item_consumption{
            id: climate
            name: TranslationsModel.STR_EV_CLIMATE

            values: AppPHEVModel.climatePercent == -1 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "---") : (AppPHEVModel.climatePercent <= 0 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "0") : AppPHEVModel.climatePercent + TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]",''))

            instants: AppPHEVModel.consumptionPower >= 0 ? TranslationsModel.STR_EV_VARI_KW.replace("[#]",(AppPHEVModel.consumptionPower/ConstantModel.CONVERT_W2KWH).toFixed(2))
                                             : TranslationsModel.STR_EV_VARI_KW.replace("[#]", "0.00")

            iconImg: defineModel.ev_etc_eu_climate
            x:isWideScreen ?  1509 : 969
            y: getY(177)
        }

        QEVEco3Item_consumption{
            id: electric
            name: TranslationsModel.STR_EV_ELECTRONICS

            values: AppPHEVModel.electronicPercent == -1 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "---") : (AppPHEVModel.electronicPercent <= 0 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "0") : AppPHEVModel.electronicPercent + TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]",''))

            instants: AppPHEVModel.pwrInstantEclectric >= 0 ? TranslationsModel.STR_EV_VARI_KW.replace("[#]",(AppPHEVModel.pwrInstantEclectric/ConstantModel.CONVERT_W2KWH).toFixed(2))
                                                            : TranslationsModel.STR_EV_VARI_KW.replace("[#]", "0.00")

            iconImg: defineModel.ev_etc_eu_electronics
            x:isWideScreen ?  140 : 11
            y: getY(439)
        }


        QEVEco3Item_consumption{
            id: drivetrain
            name: TranslationsModel.STR_EV_DRIVING

            values: AppPHEVModel.drivingPercent == -1 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "---") : (AppPHEVModel.drivingPercent <= 0 ? TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]", "0") : AppPHEVModel.drivingPercent + TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]",''))

            instants: AppPHEVModel.pwrInstantDrivingKw >= -512 ? TranslationsModel.STR_EV_VARI_KW.replace("[#]",AppPHEVModel.pwrInstantDrivingKw) : TranslationsModel.STR_EV_VARI_KW.replace("[#]", "0.00")

            iconImg: defineModel.ev_etc_eu_drivetrain
            x:isWideScreen ?  1423 : 987
            y: getY(439)
        }
    }


    Component.onCompleted: {
        console.log("QHMI_EV_EnergyInfo_EnergyConsumption.qml onCompleted!")
        AppPHEVModel.setPowerConsumptionTimer(true)
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                          ]})
    }

}
