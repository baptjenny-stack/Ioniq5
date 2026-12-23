import QtQuick 2.0
import "../../component/common"

Item {
    property int model: appClimateModel.drModeDisp
    signal btnSelect(var btnSendData)
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property int mainBlowerDisp: appClimateModel.mainBlower
    property int modeDefType: appClimateModel.getModeDefType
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
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_01.png"
            visible: model == 1 || pressBtnID == 1
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible? getSourceImageWind(true,"m"):getSourceImageWind(false,"m")
        }
    }
    QHMI_Button {
        id: btn_2
        sourceX: 393
        sourceY: 143
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(7)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 7
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect2
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02.png"
            visible: (modeDefType == 0? model == 7 : model == 11) || pressBtnID == 7
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible? "image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible? getSourceImageWind(true,"m"):getSourceImageWind(false,"m")
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible ?getSourceImageWindOrDef(true) : getSourceImageWindOrDef(false)
        }
    }
    QHMI_Button {
        id: btn_3
        sourceX: 440
        sourceY: 296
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
            id: effect3
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_03.png"
            visible: model ==2 || pressBtnID == 2
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible? getSourceImageWind(true,"m"):getSourceImageWind(false,"m")
        }
    }
    QHMI_Button {
        id: btn_4
        sourceX: 342
        sourceY: 422
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(9)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 9
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect4
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_04.png"
            visible: (modeDefType == 0? model == 9 : model == 13) || pressBtnID == 9
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible? getSourceImageWind(true,"m"):getSourceImageWind(false,"m")
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ?getSourceImageWindOrDef(true) : getSourceImageWindOrDef(false)
        }

    }
    QHMI_Button {
        id: btn_5
        sourceX: 180
        sourceY: 422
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
            id: effect5
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_05.png"
            visible: model == 3 || pressBtnID == 3
        }
        Q_ThemeImage {
            x: btn_5.sourceX
            y: btn_5.sourceY
            themeSource: effect5.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_5.sourceX
            y: btn_5.sourceY
            themeSource: effect5.visible? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
    }

    QHMI_Button {
        id: btn_6
        sourceX: 82
        sourceY: 296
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
            id: effect6
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_06.png"
            visible: (modeDefType == 0? model == 4 : model == 12) || pressBtnID == 4
        }
        Q_ThemeImage {
            x: btn_6.sourceX
            y: btn_6.sourceY
            themeSource: effect6.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_6.sourceX
            y: btn_6.sourceY
            themeSource: effect6.visible ? getSourceImageWind(true,"b"):getSourceImageWind(false,"b")
        }
        Q_ThemeImage {
            x: btn_6.sourceX
            y: btn_6.sourceY
            themeSource: effect6.visible ?getSourceImageWindOrDef(true) : getSourceImageWindOrDef(false)
        }
    }

    QHMI_Button {
        id: btn_7
        sourceX: 129
        sourceY: 143
        btnWidth: imgWidth
        btnHeight: imgHeight
        mouseAreaScale: 1.2
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(10)
            pressBtnID = -1
        }
        onButtonPressed: {
            pressBtnID = 10
        }
        onButtonCanceled: {
            pressBtnID = -1
        }
        Q_ThemeImage{
            id: effect7
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_07.png"
            visible: (modeDefType == 0? model == 10 : model == 14) || pressBtnID == 10
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible ?getSourceImageWindOrDef(true) : getSourceImageWindOrDef(false)
        }
    }
}
