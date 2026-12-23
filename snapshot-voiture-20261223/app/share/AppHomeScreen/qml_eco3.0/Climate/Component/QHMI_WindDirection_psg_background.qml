import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 1280
    height: 630

    property int mode: 1
    property int type: 1
    property int levelTemp: 1
    property int typeTemp: levelTemp <= 12 ? 1 : (levelTemp >= 22 ? 3 : 2) // 1. cool   2. nor   3. warm
    property int mainBlowerDisp: appClimateModel.mainBlower
    property int modeAutoDisp: appClimateModel.modeAutoDisp
    property bool topVisible: false

    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0 ) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isEU: appClimateModel.countryVariant != 12

    // Add spec.(Climate off + Mode!=0) .. display winddirection with 1step
    property bool isClimateOffPlus: appClimateModel.isOffPlus
    property bool isFrontControl: appClimateModel.getControllable == 1

    property var arrayListWind: [
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: true, isDisplayBottom: false}, // 0x1
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: true, isDisplayBottom: true},  // 0x2
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: true}, // 0x3
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: true},  // 0x4
        {image : "clm_ic_dir_front_heat", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false}, // 0x5
        {image : "clm_ic_dir_front_heat_auto", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false}, // 0x6
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: false}, // 0x7
        {image : "clm_ic_dir_man", isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false}, // 0x8
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: true}, // 0x9
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false}, // 0xA
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: false}, // 0xB
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: true}, // 0xC
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: true, isDisplayBottom: true}, // 0xD
        {image : "clm_ic_dir_man", isDisplayTop: true, isDisplayMidden: false, isDisplayBottom: false}, // 0xE
    ]

    function getSourceImageTop(typeTemp, level){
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

        // Add spec.(Climate off + not EU)
        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_wind_top_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_wind_top_g_0"
        }else if(typeTemp === 3){
            pathImage = "image://AppHomeScreen/climate/clm_wind_top_r_0"
        }else if(typeTemp === 4){
            pathImage = "image://AppHomeScreen/climate/clm_wind_top_d_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageMid01(typeTemp, level){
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

        // Add spec.(Climate off + not EU)
        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_01_r_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_01_r_g_0"
        }else if(typeTemp === 3){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_01_r_r_0"
        }else if(typeTemp === 4){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_01_r_d_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageMid02(typeTemp, level){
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

        // Add spec.(Climate off + not EU)
        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_02_r_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_02_r_g_0"
        }else if(typeTemp === 3){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_02_r_r_0"
        }else if(typeTemp === 4){
            pathImage = "image://AppHomeScreen/climate/clm_wind_mid_02_r_d_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    function getSourceImageBot(typeTemp, level){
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

        // Add spec.(Climate off + not EU)
        if(isClimateOffPlus)
        {
            level = 2
            typeTemp = 2
        }

        var pathImage = ""
        if(typeTemp === 1){
            pathImage = "image://AppHomeScreen/climate/clm_wind_bot_r_b_0"
        }else if(typeTemp === 2){
            pathImage = "image://AppHomeScreen/climate/clm_wind_bot_r_g_0"
        }else if(typeTemp === 3){
            pathImage = "image://AppHomeScreen/climate/clm_wind_bot_r_r_0"
        }else if(typeTemp === 4){
            pathImage = "image://AppHomeScreen/climate/clm_wind_bot_r_d_0"
        }
        return (pathImage  + (level - 1) + ".png")
    }

    Q_ThemeImage {
        id: idTopBlower
        x: 0
        y: 0
        themeSource: getSourceImageTop(typeTemp, mainBlowerDisp)
        visible: topVisible && mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayTop
    }
    Q_ThemeImage {
        id:idAutoDefogMode
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.top
        anchors.topMargin: 152
        themeSource: "image://AppHomeScreen/climate/clm_ic_bottom_defogauto_n.png"
        visible: topVisible && mode == 6 && !isClimateOffPlus && mainBlowerDisp > 0 && !isFrontControl
    }
    Q_ThemeImage {
        id:idAutoMode
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: root.top
        anchors.topMargin: 152
        themeSource: "image://AppHomeScreen/climate/clm_ic_bottom_modeauto_n.png"
        visible: topVisible && ( (modeAutoDisp != 2 && mode == 8) || ( modeAutoDisp == 2 && mode != 5 && mode != 6 ) ) && !isClimateOffPlus && !isFrontControl
    }
    Q_ThemeImage {
        x: 600
        y: 150
        themeSource: getSourceImageMid01(typeTemp, mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        x: 600
        y: 150
        themeSource: getSourceImageMid02(typeTemp, mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        x: 600
        y: 150
        themeSource: getSourceImageBot(typeTemp, mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayBottom
    }

}
