import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 180
    height: 120

    property int mode: 1
    property int type: 1
    property int levelTemp: 1
    property int typeTemp: levelTemp <= 12 ? 1 : (levelTemp >= 22 ? 3 : 2) // 1. cool   2. nor   3. warm
    property int mainBlowerDisp: appClimateModel.mainBlower
    property int modeAutoDisp: appClimateModel.modeAutoDisp
    property int isFrontOnOff: 1
    property int modeDefType: appClimateModel.getModeDefType
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus

    property var arrayListWind: [
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_popup_wind_man",     isDisplayHeat: true,  isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_ic_set_heater",      isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_ic_set_heater_auto", isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: true,  isDisplayTop: false,isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: true,  isDisplayTop: false,isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_popup_wind_man",     isDisplayHeat: true,  isDisplayTop: false,isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: true, isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: true, isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_popup_wind_man",     isDisplayHeat: false, isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false}
    ]

    function getSourceImageT(typeTemp, level){
        if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            return "image://AppHomeScreen/climate/clm_popup_wind_t_n.png"
        }
    }


    function getSourceImageM(typeTemp, level){
        if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            return "image://AppHomeScreen/climate/clm_popup_wind_m_n.png"
        }
    }

    function getSourceImageB(typeTemp, level){
        if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            return "image://AppHomeScreen/climate/clm_popup_wind_b_n.png"
        }
    }

    Q_ThemeImage {
        themeSource: defineModel.clm_popup_wind_auto
        visible: (mode == 8)
    }
    Q_ThemeImage {
        themeSource: "image://AppHomeScreen/climate/" + ((mode == 0 || mode == 15) ? "clm_popup_wind_man" : arrayListWind[mode -1].image) + ".png"
        visible: (mode != 5 && mode != 6)
    }
    Q_ThemeImage {
        anchors.centerIn: parent
        themeSource: "image://AppHomeScreen/climate/" +  arrayListWind[mode -1].image + ".png"
        visible: (mode == 5 || mode == 6)
    }
    Q_ThemeImage {
        id: imgTopArrow
        themeSource: getSourceImageT(typeTemp, mainBlowerDisp)
        visible: isFrontOnOff == 1 ? (mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayTop) : false
    }
    Q_ThemeImage {
        themeSource: defineModel.clm_popup_wind_def
        visible: isFrontOnOff == 1 ? ( mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayHeat) : false
    }
    Q_ThemeImage {
        themeSource: getSourceImageM(typeTemp, mainBlowerDisp)
        visible: isFrontOnOff == 1 ? (mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden) : false
    }
    Q_ThemeImage {
        themeSource: getSourceImageB(typeTemp, mainBlowerDisp)
        visible: isFrontOnOff == 1 ? (mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayBottom) : false
    }
}
