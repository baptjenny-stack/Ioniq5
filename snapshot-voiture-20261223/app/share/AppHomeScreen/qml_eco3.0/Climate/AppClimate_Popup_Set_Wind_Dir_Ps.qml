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
    
    property int modePs: appClimateModel.psModeDisp
    property bool isMTC: appClimateModel.isMTC
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower
    property string fontType: "HKMC_FONT_B"
    property string fontColor: isDay? "#000000"  : "#b6c1c8"
    property bool isPassengerDatcDual: false

    function finishCurrentAction() {
        if(appClimateModel.currentAction == AppClimateEnum.E_USER_ACTION_SAVE_SETTINGS_MICOM){
            if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_OK){
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_LOADING_CLIMATE)
            }
            else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_FAIL){
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_LOADING_CLIMATE)
                if(appClimateModel.isShowPopupError()){
                    //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_CAN_CLIMATE)
                }
            }else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_LOADING){
                if(appClimateModel.isShowPopupError()){
                    //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_LOADING_CLIMATE)
                }
            }
        }
    }

    function btnWindDirSelect(level) {
//        appClimateModel.addTempSettings(AppClimateEnum.E_SETTING_MODE_FRONT_PS, level);
//        appClimateModel.currentAction = AppClimateEnum.E_USER_ACTION_SAVE_SETTINGS_MICOM;
//        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_SET_CAN_CLIMATE, AppClimateEnum.E_SETTING_MODE_FRONT_PS)
        setCANValueControl(AppClimateEnum.E_SETTING_MODE_FRONT_PS, level)

        timer.restart()
    }

//    Connections {
//        target: appClimateModel
//        onCurrentActionCompleted:{
//            finishCurrentAction()
//        }
//    }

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
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_PS_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        MouseArea{
            width: DEVICE_WIDTH - 1280
            height: 90
            x: 1280
            y: -90
            onPressed: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_PS_CLIMATE)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        
        Item {
            id: item_root
            x: !condition ? 697 : -41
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
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_PS_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
            }


            QHMI_WindDirection_popup_btn4mode{
                model: modePs
                onBtnSelect:{
                    btnWindDirSelect(btnSendData)
                }
            }
            //Passenger
            Q_ThemeImage {
                x: 216
                y: 247
                themeSource: defineModel.clm_popup_img_sync
                visible: isPassengerDatcDual
                MouseArea{
                    id:mouseCenter
                    anchors.fill: parent
                    onClicked: {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_PS_CLIMATE)
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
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
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_WIND_DIR_PS_CLIMATE)
        }
    }
    onModePsChanged: {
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

