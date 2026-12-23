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
    property bool isClimateOff: appClimateModel.rearBlowerDisp == 0 || appClimateModel.isRearOnOff == 0
    property bool isOffPlus: isClimateOff && mode > 0

    property var arrayListWind: [
        {image : "clm_popup_wind_man", isDisplayHeat: false, isDisplayMidden: true, isDisplayBottom: false},
        {image : "clm_popup_wind_man", isDisplayHeat: false, isDisplayMidden: true, isDisplayBottom: true},
        {image : "clm_popup_wind_man", isDisplayHeat: false, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_popup_wind_man", isDisplayHeat: true, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_ic_set_heater", isDisplayHeat: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_ic_set_heater_auto", isDisplayHeat: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_popup_wind_man", isDisplayHeat: true, isDisplayMidden: true, isDisplayBottom: false},
        {image : "clm_popup_wind_man", isDisplayHeat: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_popup_wind_man", isDisplayHeat: true, isDisplayMidden: true, isDisplayBottom: true},
        {image : "clm_popup_wind_man", isDisplayHeat: true, isDisplayMidden: false, isDisplayBottom: false},
    ]

    function getSourceImageM(typeTemp, level){
        if(isOffPlus){
            level = 8 // Show OFF+ with 8 level
        }
        else if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            level = 8 //HKGENVW-69893 show as level 8
        }

        var pathImage = "image://AppHomeScreen/climate/clm_popup_wind_m_0"
        return (pathImage  + level + ".png")
    }

    function getSourceImageB(typeTemp, level){
        if(isOffPlus){
            level = 8 // Show OFF+ with 8 level
        }
        else if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            level = 8 //HKGENVW-69893 show as level 8
        }

        var pathImage = "image://AppHomeScreen/climate/clm_popup_wind_b_0"
        return (pathImage + level + ".png")
    }

    Q_ThemeImage {
        themeSource: "image://AppHomeScreen/climate/clm_popup_wind_man.png"
        visible: true                             
    }
    Q_ThemeImage {
        themeSource: "image://AppHomeScreen/climate/clm_popup_wind_def.png"
        visible: true //set defog
    }
    Q_ThemeImage {
        themeSource: getSourceImageM(typeTemp, mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        themeSource: getSourceImageB(typeTemp, mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayBottom
    }
}
