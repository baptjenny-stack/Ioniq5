import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 1280
    height: 630

    property int mode: 1
    property int type: 1
    property int levelTemp: 1
    property bool is_MTC_Model: false
    property int typeTemp: is_MTC_Model ? (levelTemp <= 4 ? 1 : 3 ) : (levelTemp <= 16 ? 1 : 3) // 1. cool   2. nor   3. warm
    property int mainBlowerDisp: appClimateModel.rearBlowerDisp
    property int modeAutoDisp: appClimateModel.modeAutoDisp

    property bool isEU: appClimateModel.countryVariant != 12
    property bool isRearOnOff: mainBlowerDisp > 0 && appClimateModel.isRearOnOff == 1
    property bool isClimateOff: mainBlowerDisp == 0 || appClimateModel.isRearOnOff == 0
    property bool isClimateOffPlus: isClimateOff && mode > 0

    property var arrayListWind: [
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: true, isDisplayBottom: false},
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: true, isDisplayBottom: true},
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_ic_dir_front_heat", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_ic_dir_front_heat_auto", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: false},
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: true},
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false},
    ]

    function getSourceImageMidRight(typeTemp, level){
        if(level === 10){
            level = 5
        }else if(level > 9){
            level = 9
        }else if((level <= 1) && (!isClimateOffPlus)) //Not show image
        {
            return "" //Not show image
        }else{
            //Do nothing
        }

        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_r_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_r_g_0"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_r_r_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageMidLeft(typeTemp, level){
        if(level === 10){
            level = 5
        }else if(level > 9){
            level = 9
        }else if((level <= 1) && (!isClimateOffPlus)) //Not show image
        {
            return "" //Not show image
        }else{
            //Do nothing
        }

        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_l_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_l_g_0"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_console_l_r_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageBotRight(typeTemp, level){
        if(level === 10){
            level = 5
        }else if(level > 9){
            level = 9
        }else if((level <= 1) && (!isClimateOffPlus)) //Not show image
        {
            return "" //Not show image
        }else{
            //Do nothing
        }

        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_r_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_r_g_0"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_r_r_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageBotLeft(typeTemp, level){
        if(level === 10){
            level = 5
        }else if(level > 9){
            level = 9
        }else if((level <= 1) && (!isClimateOffPlus)) //Not show image
        {
            return "" //Not show image
        }else{
            //Do nothing
        }

        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_l_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_l_g_0"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_rear_wind_b_l_r_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    Q_ThemeImage {
        x: 0
        y: 110
        themeSource: getSourceImageMidLeft(typeTemp, mainBlowerDisp)
        visible: mode != 0 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        x: 600
        y: 110
        themeSource: getSourceImageMidRight(typeTemp, mainBlowerDisp)
        visible: mode != 0 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        x: 91
        y: 417
        themeSource: getSourceImageBotLeft(typeTemp, mainBlowerDisp)
        visible: mode != 0 && arrayListWind[mode - 1].isDisplayBottom
    }
    Q_ThemeImage {
        x: 710
        y: 417
        themeSource: getSourceImageBotRight(typeTemp, mainBlowerDisp)
        visible: mode != 0 && arrayListWind[mode - 1].isDisplayBottom
    }
}
