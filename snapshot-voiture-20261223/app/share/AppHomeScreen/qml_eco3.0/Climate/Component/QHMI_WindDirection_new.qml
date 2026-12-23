import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 270
    height: 180

    property int mode: appClimateModel.drModeDisp
    property int type: 1
    property int levelTemp: 1
    property int typeTemp: levelTemp <= 12 ? 1 : (levelTemp >= 22 ? 3 : 2) // 1. cool   2. nor   3. warm
    property int mainBlowerDisp: appClimateModel.mainBlower
    property int modeAutoDisp: appClimateModel.modeAutoDisp
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property int modeDefType: appClimateModel.getModeDefType
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property bool isFrontControl: appClimateModel.getControllable == 1

    property var arrayListWind: [
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_btn_wind_man_n", isDisplayHeat: true,  isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: true},
        {image : ""                  , isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : ""                  , isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: true,  isDisplayTop: false, isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: true,  isDisplayTop: false, isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_btn_wind_man_n", isDisplayHeat: true,  isDisplayTop: false, isDisplayMidden: false, isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: true,  isDisplayMidden: true,  isDisplayBottom: false},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: true,  isDisplayMidden: false, isDisplayBottom: true},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: true,  isDisplayMidden: true,  isDisplayBottom: true},
        {image : "clm_btn_wind_man_n", isDisplayHeat: false, isDisplayTop: true,  isDisplayMidden: false, isDisplayBottom: false}
    ]

    function getSourceImageT(level){
        if(isOffPlus){
            level = 8 // Show OFF+ with 8 level
        }
        else if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            level = 8 //HKGENVW-69893 show as level 8
        }

        var pathImage = defineModel.clm_btn_wind_t_0
        return (pathImage  + (level) + ".png")
    }

    function getSourceImageM(level){
        if(isOffPlus){
            level = 8 // Show OFF+ with 8 level
        }
        else if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            level = 8 //HKGENVW-69893 show as level 8
        }

        var pathImage = defineModel.clm_btn_wind_m_0
        return (pathImage  + (level) + ".png")
    }

    function getSourceImageB(level){
        if(isOffPlus){
            level = 8 // Show OFF+ with 8 level
        }
        else if(level === 0 || isClimateOff){
            return "" //Not show image
        }
        else {
            level = 8 //HKGENVW-69893 show as level 8
        }

        var pathImage = defineModel.clm_btn_wind_b_0
        return (pathImage + (level) + ".png")
    }

    Q_ThemeImage {
        id: imgMan
        themeSource: (mode == 0 || mode == 15) ? defineModel.clm_btn_wind_man_n
                                               : "image://AppHomeScreen/climate/" + arrayListWind[mode -1].image + ".png"
        visible: isClimateOn ? (mode >= 0 || modeAutoDisp == 2) : true
    }
    Q_ThemeImage {
        id: imgTopArrow
        themeSource: getSourceImageT(mainBlowerDisp)
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayTop
    }
    Q_ThemeImage {
        id: imgTop
        themeSource: defineModel.clm_btn_wind_def_02_n
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayHeat
    }
    Q_ThemeImage {
        id: imgMid
        themeSource: getSourceImageM(mainBlowerDisp)
        visible: (isClimateOn || isOffPlus) ? (mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden) : false
    }
    Q_ThemeImage {
        id: imgBot
        themeSource: getSourceImageB(mainBlowerDisp)
        visible: (isClimateOn || isOffPlus) ? (mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayBottom) : false
    }
    Q_ThemeImage {
        id: imgAuto
        themeSource: defineModel.clm_btn_wind_auto_n
        visible: mode === 8
    }

    Q_ThemeImage {
        themeSource: defineModel.clm_btn_wind_def_01_n
        visible: mode === 5 && isFrontControl
    }
    Q_ThemeImage {
        id: idAutoDef
        themeSource: defineModel.clm_btn_wind_def_auto_n
        visible: mode === 6 && isFrontControl
    }

    // Auto Defog Icon Blinking
    SequentialAnimation {
        id:aniAutoDef
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 1.0; duration: 300}
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 1.0; duration: 300}
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 0.0; duration: 300}
        NumberAnimation{ target: idAutoDef; property: "opacity"; to: 1.0; duration: 300}
    }

    Connections{
        target: appClimateModel
        onAutoDefSystemBlinkChanged: {
            timer.start()
        }
    }

    Timer {
        id: timer
        interval: 50
        running: false
        repeat: false
        onTriggered: {
            if(appClimateModel.drModeDisp == 6){
                aniAutoDef.running = true
            }
        }
    }
}
