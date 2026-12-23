import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../components/common"

QPopupMessage{
    y: 90
    popupType: _e_POPUP_TYPE_MIDDLE
    infoText: getMessage()
    onCloseRequested: {
        console.log("onCloseRequested")
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_KO)
    }

    function getMessage(){
        switch(AppPHEVModel.currentActionResult){
        case APPENUMS.E_ACTION_RESULT_FAIL:
            failPopupFlag = true
            return TranslationsModel.STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE
        case APPENUMS.E_ACTION_RESULT_DUPLICATED:
            return TranslationsModel.STR_EV_SAME_TIME_SET_WARNING
        default:
            return ""
        }
    }
}
