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
    property bool condition: appClimateModel.variantRHD == 1 //RHD
    property bool isDualMode: appClimateModel.variantTemp != 0
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing
    
    property int modeDr: appClimateModel.drModeDisp
    property bool isMTC: appClimateModel.isMTC
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower
    property string fontType: "HKMC_FONT_B"
    property string fontColor: isDay? "#000000"  : "#b6c1c8"
    property int isUserTouch: -1
    property bool isEcoNewUI: AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_NE || AppHomeModel.vehicleVariant == AppHome_Enum.E_VEHICLE_CE

    function btnWindDirSelect(level) {
        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_MODE_FRONT, level)
        if (appClimateModel.getModeDefType > 0) {
            switch (level) {
            case 4:
                level = 12;
                break;
            case 7:
                level = 11;
                break;
            case 9:
                level = 13;
                break;
            case 10:
                level = 14;
                break;
            default:
                break;
            }
        }
        isUserTouch = level
        timer.restart()
    }

    Component.onCompleted: {
        timer.start()
    }

    Rectangle{
        width: isEcoNewUI? 1920 : 1280
        height: 630
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: AppHomeModel.currentOnScreen != 44 ? 0 : ConstantModel.GENERAL_OPACITY_PERCENT_70
    }
    Item {
        id: popup_content
        width: isEcoNewUI? 1920 : 1280
        height: 630
        MouseArea{
            width: isEcoNewUI? 1920 : 1280
            height: 720
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_DR_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        MouseArea{
            width: DEVICE_WIDTH - 1280
            height: 90
            x: 1280
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_DR_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        
        Item {
            id: item_root
            x: isDualMode ? (!condition ?-41: 697) : isEcoNewUI? 648 :328
            y: 79 //169-90 (statusbar)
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
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_DR_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
            }

            Loader {
                source: {
                    if(appClimateModel.getFrontModeType == 0)
                        return "Component/QHMI_WindDirection_popup_btn4mode.qml"
                    else if (appClimateModel.getFrontModeType == 1)
                        return "Component/QHMI_WindDirection_popup_btn6mode.qml"
                    else if (appClimateModel.getFrontModeType == 2)
                        return "Component/QHMI_WindDirection_popup_btn7mode.qml"
                    else
                        return ""
                }
            }

            QHMI_WindDirection_popup_center {
                id:front_drv_dir
                anchors{
                    left: parent.left
                    leftMargin: 222
                    top: parent.top
                    topMargin: 240
                }
                mode: modeDr
                mainBlowerDisp: blowerDisp
                MouseArea{
                    anchors.fill: parent
                    onPressed: {
                        timer.restart()
                    }
                }
            }
        }
    }

    Timer {
        id: timer
        interval: 3000
        running: false
        onTriggered: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_DR_CLIMATE)
        }
    }
    onModeDrChanged: {
        if (isUserTouch == modeDr) {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_DR_CLIMATE)
        }
        else {
            timer.restart()
        }
        isUserTouch = -1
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

