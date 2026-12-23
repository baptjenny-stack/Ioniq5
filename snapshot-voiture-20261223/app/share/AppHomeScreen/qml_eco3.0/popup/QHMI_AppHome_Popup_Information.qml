import QtQuick 2.0
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    y: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? 0 : 90
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : (DEVICE_HEIGHT - 90)
    focus: true
    property int osd_Id: 24 // #define ONSID_HOME_POPUP_INFO 25 refer to AppHome_ScreenDef.h
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing

    MouseArea{
        id: mou1
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: DEVICE_HEIGHT
        anchors{
            top: parent.top
            topMargin: -90
            left: parent.left
        }
        onPressed: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            if(AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VOICE_MEMO_WHEN_CALL
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_IGN_OFF
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_SEAT_STARTING_VEHICLE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_W_PHONE_SMS_POP_I008
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_UPDATE_COMPLETE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_USM_VCUREADY
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_DRIVER_TALK_WHEN_ON
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_DRIVING_REGULATION
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_INFO_ERROR_SPEED_VALUE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_SAVE_ERROR
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_CONTROLLER_ERROR
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_PERFORMANCE_OPTIONS_TO_DEFAULT
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_NOT_SUPPORTED_CURRENT_LANGUAGE)
            {
                bgr.forceQuitFunc()
            }
            else
            {
                bgr.forceQuitFunc_3s()
            }
        }
    }
    MouseArea{
        id:mou2
        width: AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH - parent.width : ConstantModel.SCREEN_WIDTH - parent.width
        height: 90
        anchors{
            top: mou1.top
            left: mou1.right
        }
        onPressed: {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            if(AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VOICE_MEMO_WHEN_CALL
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_IGN_OFF
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_SEAT_STARTING_VEHICLE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_W_PHONE_SMS_POP_I008
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_UPDATE_COMPLETE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_USM_VCUREADY
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_DRIVER_TALK_WHEN_ON
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_DRIVING_REGULATION
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_INFO_ERROR_SPEED_VALUE
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_SAVE_ERROR
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_CONTROLLER_ERROR
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_PERFORMANCE_OPTIONS_TO_DEFAULT
                    || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_NOT_SUPPORTED_CURRENT_LANGUAGE)
            {
                bgr.forceQuitFunc()
            }
            else
            {
                bgr.forceQuitFunc_3s()
            }
        }
    }

    Item {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : (DEVICE_HEIGHT - 90)

        Rectangle {
            id: bg1
            anchors.fill: parent
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
        }
        QPopupAnimationItem {
            id: bgr
            visible: !AppHomeModel.sysPopupShowing
            focus:true
            anchors.centerIn: parent
            width: 972
            height: 162 + textInfo.lineCount *45
            Item{
                id: rect
                width: parent.width
                Q_ThemeImage{
                    id: top_image
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mid_t
                }
                Q_ThemeImage{
                    id: mid_image
                    fillMode: Image.TileVertically
                    verticalAlignment: Image.AlignTop
                    anchors.top: top_image.bottom
                    width: sourceSize.width
                    height: bgr.height - top_image.height - bot_image.height
                    themeSource: defineModel.co_bg_popup_mid_m
                }
                Q_ThemeImage {
                    id: bot_image
                    anchors.top: mid_image.bottom
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mid_b
                }
            }
            Q_ThemeImage{
                id : ico
                anchors.horizontalCenter: parent.horizontalCenter
                y: 27
                themeSource: defineModel.co_ic_info
            }

            QText{
                id: textInfo
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: ico.bottom ; anchors.topMargin: 42 - (39/2)
                font.pixelSize: ConstantModel.FONT_SIZE_39
                color: HomeThemeHelper.normalTextColor
                wrapMode: Text.Wrap
                width: 888
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
                text: getTextConfirm()
            }
            Timer{
                id: timerID
                interval: 3000
                running: (AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VCU_EVREADY
                         || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_IGN_OFF
                         || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_TO_DEFAULT
                         || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_GAUGE_RESET_COMPLETED
                         || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE)? false : true
                repeat: false
                onTriggered: {
                    if(AppHomeModel.isAtOtherApp)
                    {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
                    }
                    else
                    {
                        bgr.startCloseAnimation()
                    }
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
//                    root.visible = false
                }
            }
            Timer {
                id: forceQuit
                interval: 3000
                running: (AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VCU_EVREADY
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_IGN_OFF
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_TO_DEFAULT
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_GAUGE_RESET_COMPLETED
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE)? false : true
                repeat: false
                onTriggered:{
                    bgr.forceQuitFunc()
                    //                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id);
                }
            }
            Timer{
                id: timerID_3s
                interval: 3000 // This time should be smaller than time under C++
                running: (AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VCU_EVREADY
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_IGN_OFF
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_TO_DEFAULT
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_GAUGE_RESET_COMPLETED
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE)? true : false
                repeat: false
                onTriggered: {
                    if(AppHomeModel.isAtOtherApp)
                    {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
                    }
                    else
                    {
                        bgr.startCloseAnimation()
                    }
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
//                    root.visible = false
                }
            }
            Timer {
                id: forceQuit_3s
                interval: 3000 // This time should be smaller than time under C++
                running: (AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VCU_EVREADY
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_IGN_OFF
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_RESET_TO_DEFAULT
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_GAUGE_RESET_COMPLETED
                          || AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE)? true : false
                repeat: false
                onTriggered:{
                    bgr.forceQuitFunc_3s()
                    //                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id);
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    console.log("[3] Click on Popup")
                }
            }
            Behavior on opacity {
                SequentialAnimation{
                    id: dimedID
                    NumberAnimation{ duration: 500}
                    onRunningChanged: {
                        if(running == false){
                            if(AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VOICE_MEMO_WHEN_CALL
                                    ||AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_IGN_OFF
                                    ||AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_SEAT_STARTING_VEHICLE
                                    ||AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_UPDATE_COMPLETE
                                    ||AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_USM_VCUREADY
                                    ||AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_DRIVING_REGULATION)
                            {
                                bgr.forceQuitFunc()
                            }
                            else
                            {
                                bgr.forceQuitFunc_3s()
                            }
                            //                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id);
                        }
                    }
                }
            }
//            Component.onDestruction: {
//                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
//                forceQuit.stop()
//                forceQuit_3s.stop()
//            }
            function forceQuitFunc(){
                if(timerID.running === false){
                    return
                }
                bgr.startCloseAnimation()
//                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
                timerID.stop()
                forceQuit.stop()
            }
            function forceQuitFunc_3s(){
                if(timerID_3s.running === false){
                    return
                }
                bgr.startCloseAnimation()
//                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
                timerID_3s.stop()
                forceQuit_3s.stop()
            }
            onClosePopupFinish: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, osd_Id)
            }
        }
    }

    Component.onCompleted: {
        bgr.startOpenAnimation()
    }
    Component.onDestruction: {
        if(AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_IGN_OFF ||
           AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_SEAT_STARTING_VEHICLE ||
           AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_VCU_EVREADY ||
           AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_EV_IGN_OFF  ||
           AppHomeModel.popupInfoType === AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE){
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_IGN_POPUP)
        }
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

    function getTextConfirm(){
        switch(AppHomeModel.popupInfoType) {
        case AppHome_Enum.E_POPUP_W_PHONE_SMS_POP_I008:
            return TranslationsModel.STR_HOME_NOT_AVAILABLE_RECORDING
        case AppHome_Enum.E_POPUP_VOICE_MEMO_WHEN_CALL:
            return TranslationsModel.STR_HOME_PHONE_PROJECTION_DURINGCALL
            //return TranslationsModel.STR_HOME_VM_WHEN_CALL
        case AppHome_Enum.E_POPUP_IGN_OFF:
            return TranslationsModel.STR_HOME_POPUP_VEHICLE_POWER_ADVANCE
        case AppHome_Enum.E_POPUP_EV_SEAT_STARTING_VEHICLE:
            return TranslationsModel.STR_HOME_POP_STARTING_VEHICLE
        case AppHome_Enum.E_POPUP_N_MODE_FEATURE_UNAVAILABLE:
        case AppHome_Enum.E_POPUP_VCU_EVREADY:
            return TranslationsModel.STR_N_MODE_FEATURE_AFTER_STARTING
        case AppHome_Enum.E_POPUP_UPDATE_COMPLETE:
            return TranslationsModel.STR_HOME_POPUP_UPDATE_COMPLETE
        case AppHome_Enum.E_POPUP_USM_VCUREADY:
            return TranslationsModel.STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE
        case AppHome_Enum.E_POPUP_EV_IGN_OFF:
            return TranslationsModel.STR_EV_USE_FEATURE_HELP
        case AppHome_Enum.E_POPUP_DRIVER_TALK_WHEN_ON:
            return TranslationsModel.STR_RSF_DRIVER_TALK_POP_i001
        case AppHome_Enum.E_POPUP_RESET_TO_DEFAULT:
            return TranslationsModel.STR_HOME_RESET_TO_DEFAULT
        case AppHome_Enum.E_POPUP_RESET_PERFORMANCE_OPTIONS_TO_DEFAULT:
            return TranslationsModel.STR_N_MODE_POPUP_PO_RESET
        case AppHome_Enum.E_POPUP_HISTORY_RESET:
            return TranslationsModel.STR_N_MODE_POPUP_HISTORY_RESET
        case AppHome_Enum.E_POPUP_SAVED:
            return TranslationsModel.STR_N_MODE_SAVED
        case AppHome_Enum.E_POPUP_DRIVING_REGULATION:
            return TranslationsModel.STR_HOME_POP_TRY_AGAIN_DRIVING_VEHICLE
        case AppHome_Enum.E_POPUP_INFO_ERROR_SPEED_VALUE:
            return TranslationsModel.STR_HOME_ERROR_SPEED_VALUE
        case AppHome_Enum.E_POPUP_N_MODE_SAVE_ERROR:
            return TranslationsModel.STR_N_MODE_NOT_SAVED_AGAIN_LATER
        case AppHome_Enum.E_POPUP_N_MODE_CONTROLLER_ERROR:
            return TranslationsModel.STR_N_MODE_CONTROLLER_ERROR
        case AppHome_Enum.E_POPUP_N_MODE_GAUGE_RESET_COMPLETED:
            return TranslationsModel.STR_N_MODE_HIS_RESET
        case AppHome_Enum.E_POPUP_NOT_SUPPORTED_CURRENT_LANGUAGE:
            return TranslationsModel.STR_HOME_NOT_SUPPORTED_CURRENT_LANGUAGE
        default:
            return ""
        }
    }
}
