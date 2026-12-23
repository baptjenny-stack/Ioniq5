import QtQuick          2.0
import HMIEVENTS        1.0
import AppHome_Enum     1.0
import AppClimateEnum       1.0
import "../component/common"
import "./Component"

QRootScreen {
    id: root
    y: 90
    width: 1280
    height: 630
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing
    property int modeRear: appClimateModel.modeRear
    property bool isMTC: appClimateModel.isMTC
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.rearBlowerDisp >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.rearBlowerDisp
    property string fontType: "HKMC_FONT_B"
    property string fontColor: isDay? "#000000"  : "#FFFFFF"

    function btnWindDirSelect(level) {
        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_MODE_REAR, level)
        timer.restart()
    }

    Component.onCompleted: {
        timer.start()
    }

    Rectangle {
        id: rec
        width: 1280
        height: 630
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
    }

    Item{
        width: 1280
        height: 630
        MouseArea{
            width: 1280
            height: 720
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        MouseArea{
            width: DEVICE_WIDTH - 1280
            height: 90
            x: 1280
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }

        Item {
            id: item_root
            x: 328
            y: 79
            width: 624
            height: 551
            Q_ThemeImage {
                themeSource: "image://AppHomeScreen/climate/clm_popup_bg.png"
            }

            QHMI_Circle_MouseArea {
                id: circleMouse
                recWidth: item_root.width - 57*2 //Auto detect size and anchors of square around the circle approximately
                recHeight: item_root.height - 21 //r ~ 265

                anchors {
                    top: parent.top
                    topMargin: 20
                    left: parent.left
                    leftMargin: 57
                }

                onInsideCircleMouseAreaClicked: {
                    timer.restart()
                }

                onOutsideCircleMouseAreaClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
            }

            QHMI_Button {  //Btn Rear Top
                id: rear_top
                sourceX: 262
                sourceY: 56
                btnWidth: 100
                btnHeight: 60
                icons: ["", "", ""]
                onButtonClicked: {
                    btnWindDirSelect(1)
                }
                Q_ThemeImage{
                    id: effect4
                    themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_01.png"
                    visible: modeRear == 1
                }
                Q_ThemeImage {
                    x: rear_top.sourceX
                    y: rear_top.sourceY
                    themeSource: effect4.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
                }
                Q_ThemeImage {
                    x: rear_top.sourceX
                    y: rear_top.sourceY
                    themeSource: effect4.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_m_08_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_08_n.png"
                }
            }


            QHMI_Button {  //Btn Rear Top
                id: rear_middle
                sourceX: 65
                sourceY: 251
                btnWidth: 100
                btnHeight: 60
                icons: ["", "", ""]
                onButtonClicked: {
                    btnWindDirSelect(2)
                }
                Q_ThemeImage{
                    id: effect
                    themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_07.png"
                    visible:modeRear == 2
                }
                Q_ThemeImage {
                    x: rear_middle.sourceX
                    y: rear_middle.sourceY
                    themeSource: effect.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
                }
                Q_ThemeImage {
                    x: rear_middle.sourceX
                    y: rear_middle.sourceY
                    themeSource: effect.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_n.png"
                }
            }


            QHMI_Button {  //Btn Rear Top
                id: rear_bottom
                sourceX: 459
                sourceY: 251
                btnWidth: 100
                btnHeight: 60
                icons: ["", "", ""]
                onButtonClicked: {
                    btnWindDirSelect(3)
                }
                Q_ThemeImage{
                    id: effect2
                    themeSource: "image://AppHomeScreen/climate/clm_popup_btn_a_effect_02_07.png"
                    visible: modeRear == 3
                }
                Q_ThemeImage {
                    x: rear_bottom.sourceX
                    y: rear_bottom.sourceY
                    themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_man_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_man_n.png"
                }
                Q_ThemeImage {
                    x: rear_bottom.sourceX
                    y: rear_bottom.sourceY
                    themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_b_04_n.png"
                }
                Q_ThemeImage {
                    x: rear_bottom.sourceX
                    y: rear_bottom.sourceY
                    themeSource: effect2.visible?"image://AppHomeScreen/climate/clm_popup_ic_wind_m_08_s.png":"image://AppHomeScreen/climate/clm_popup_ic_wind_m_08_n.png"
                }
            }


            QHMI_WindDirection_new_popup {
                id:rear_drv_dir
                anchors {
                    left: parent.left ; leftMargin: 222
                    top: parent.top ; topMargin: 240
                }
                visible: true
                mode: modeRear
                mainBlowerDisp: blowerDisp

                MouseArea{
                    id: mouseCenter
                    anchors.fill: parent
                    onClicked: {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_CLIMATE)
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    }
                }
            }
            //text Rear deleted HKGENVW-71463
        }
    }

    Timer {
        id: timer
        interval: 3000
        running: false
        onTriggered: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_CLIMATE)
        }
    }
    onModeRearChanged: {
        timer.restart()
    }
    onBlowerDispChanged: {
        timer.restart()
    }

    onIsSysPopupShowingChanged: {
        if(isSysPopupShowing)
        {
            root.opacity = 0
        }
        else
        {
            root.opacity = 1
        }
    }
}

