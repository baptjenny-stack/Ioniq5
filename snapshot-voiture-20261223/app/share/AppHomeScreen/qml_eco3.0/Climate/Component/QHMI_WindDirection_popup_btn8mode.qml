import QtQuick 2.0
import "../../component/common"

Item {
    property int model: appClimateModel.drModeDisp
    signal btnSelect(var btnSendData)
    readonly property int imgWidth: 102
    readonly property int imgHeight: 84

    QHMI_Button {
        id: btn_1
        sourceX: 261
        sourceY: 80
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(1)
        }
        Q_ThemeImage{
            id: effect1
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_01.png"
            visible: model == 1
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible? "image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_1.sourceX
            y: btn_1.sourceY
            themeSource: effect1.visible? "image://AppHomeScreen/climate/clm_popup_ic_wind_m_01_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_01_n.png"
        }
    }
    QHMI_Button {
        id: btn_2
        sourceX: 393
        sourceY: 133
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(2)
        }
        Q_ThemeImage{
            id: effect2
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_02.png"
            visible: model == 2
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_02_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_02_n.png"
        }
        Q_ThemeImage {
            x: btn_2.sourceX
            y: btn_2.sourceY
            themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_m_02_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_02_n.png"
        }
    }
    QHMI_Button {
        id: btn_3
        sourceX: 440
        sourceY: 258
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(3)
        }
        Q_ThemeImage{
            id: effect3
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_03.png"
            visible: model == 3
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_3.sourceX
            y: btn_3.sourceY
            themeSource: effect3.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_03_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_03_n.png"
        }
    }
    QHMI_Button {
        id: btn_4
        sourceX: 393
        sourceY: 383
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(4)
        }
        Q_ThemeImage{
            id: effect4
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_04.png"
            visible: model ==4
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_n.png"
        }
        Q_ThemeImage {
            x: btn_4.sourceX
            y: btn_4.sourceY
            themeSource: effect4.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_def_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_def_n.png"
        }
    }

    QHMI_Button {
        id: btn_5
        sourceX: 261
        sourceY: 436
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(7)
        }
        Q_ThemeImage{
            id: effect5
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_05.png"
            visible: model == 7
        }
        Q_ThemeImage {
            x: btn_5.sourceX
            y: btn_5.sourceY
            themeSource: effect5.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_5.sourceX
            y: btn_5.sourceY
            themeSource: effect5.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_m_05_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_05_n.png"
        }
        Q_ThemeImage {
            x: btn_5.sourceX
            y: btn_5.sourceY
            themeSource: effect5.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_def_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_def_n.png"
        }
    }

    QHMI_Button {
        id: btn_6
        sourceX: 129
        sourceY: 383
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(8)
        }
        Q_ThemeImage{
            id: effect6
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_06.png"
            visible: model == 8
        }
        Q_ThemeImage {
            x: btn_6.sourceX
            y: btn_6.sourceY
            themeSource: effect6.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_6.sourceX
            y: btn_6.sourceY
            themeSource: effect6.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_auto_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_auto_n.png"
        }
    }
    QHMI_Button {
        id: btn_7
        sourceX: 82
        sourceY: 258
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(9)
        }
        Q_ThemeImage{
            id: effect7
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_07.png"
            visible: model == 9
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_07_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_07_n.png"
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_m_07_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_07_n.png"
        }
        Q_ThemeImage {
            x: btn_7.sourceX
            y: btn_7.sourceY
            themeSource: effect7.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_def_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_def_n.png"
        }
    }
    QHMI_Button {
        id: btn_8
        sourceX: 129
        sourceY: 133
        btnWidth: imgWidth
        btnHeight: imgHeight
        icons: ["", "", ""]
        onButtonClicked: {
            btnSelect(10)
        }
        Q_ThemeImage{
            id: effect8
            themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_08.png"
            visible: model == 10
        }
        Q_ThemeImage {
            x: btn_8.sourceX
            y: btn_8.sourceY
            themeSource: effect8.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
        }
        Q_ThemeImage {
            x: btn_8.sourceX
            y: btn_8.sourceY
            themeSource: effect8.visible ?"image://AppHomeScreen/climate/clm_popup_ic_wind_def_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_def_n.png"
        }
    }
}
