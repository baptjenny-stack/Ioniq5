import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../components/common"

QPopupMessage{
    y: 90
    popupType: _e_POPUP_TYPE_MAX
    infoText: getMessage()
    timeExist: 5000
    onCloseRequested: {
        console.log("onCloseRequested")
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SAVED)
    }

    function getMessage(){
        switch(AppPHEVModel.popupCtrl){
        case APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET:
            if( AppPHEVModel.chargingMode == APPENUMS.E_CHARGING_OFFPEAK_PRIORITY ){
                return TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON_HELP
            }else if( AppPHEVModel.chargingMode == APPENUMS.E_CHARGING_OFFPEAK_ONLY ){
                return TranslationsModel.STR_EV_OFF_PEAK_TIME_CHARGING_ON_HELP
            }

            break;
        default:
            break;
        }
    }
}
