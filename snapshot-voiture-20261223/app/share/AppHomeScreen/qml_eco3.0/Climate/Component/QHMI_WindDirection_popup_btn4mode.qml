import QtQuick 2.0
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../../component/common"

Item {
    property int model: appClimateModel.drModeDisp
    property bool isSYNC: appClimateModel.syncDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property int mainBlowerDisp: appClimateModel.mainBlower
    property int modeDefType: appClimateModel.getModeDefType
    signal btnSelect(var btnSendData)
    readonly property int imgWidth: 102
    readonly property int imgHeight: 84
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property int pressBtnID: -1

    onBtnSelect:{
        btnWindDirSelect(btnSendData)
    }

    function getSourceImageWindOrDef(effectVisible){
        var pathImage = ""
        if(effectVisible){
            pathImage = "image://AppHomeScreen/climate/clm_popup_ic_wind_" + (modeDefType == 0? "def": "t") + "_s.png"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_popup_ic_wind_" + (modeDefType == 0? "def": "t") + "_n.png"
        }
        return pathImage
    }

    function getSourceImageWind(effectVisible, position){
        var pathImage = ""
        if(effectVisible){
            pathImage = "image://AppHomeScreen/climate/clm_popup_ic_wind_" + position + "_s.png"
        }else{
            pathImage = "image://AppHomeScreen/climate/clm_popup_ic_wind_" + position + "_n.png"
        }
        return pathImage
    }
    QHMI_Button {
        id: btn_1
        sourceX: 261
        sourceY: 80
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        leftImages: ["", "", "", "", ""]
        onButtonClicked: {
            btnSelect(1)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 1
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect1
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_01.png"
            visible: model == 1 || pressBtnID == 1
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible? "image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible? getSourceImageWind(true,"m") : getSourceImageWind(false,"m")
        }
    }

    QHMI_Button {
        id: btn_2
        sourceX: 440
        sourceY: 258
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(2)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 2
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect2
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_03.png"
            visible: model == 2 || pressBtnID == 2
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible ? getSourceImageWind(true,"m") : getSourceImageWind(false,"m")
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible ? getSourceImageWind(true,"b") : getSourceImageWind(false,"b")
        }
    }
    QHMI_Button {
        id: btn_3
        sourceX: 261
        sourceY: 436
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(3)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 3
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect3
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_05.png"
            visible: model == 3 || pressBtnID == 3
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible ? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
    }

    QHMI_Button {
        id: btn_4
        sourceX: 82
        sourceY: 258
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
             btnSelect(4)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 4
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect4
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_07.png"
            visible: (modeDefType == 0? model == 4 : model == 12) || pressBtnID == 4
        }

        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ? getSourceImageWindOrDef(true) : getSourceImageWindOrDef(false)
        }
    }
}
