import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../components/common"

QPopupMessage{
    y: 90
    popupType: infoText === TranslationsModel.STR_EV_DELETED ? _e_POPUP_TYPE_MINI : _e_POPUP_TYPE_MIDDLE
    infoText: TranslationsModel.getDefineLocalize(AppPHEVModel.popupInfoText)
    opacityBg: AppHomeModel.sysPopupShowing || (AppHomeModel.isOnScrShowing && 37 !== AppHomeModel.currentOnScreen)? 0 : 0.7
    onCloseRequested: {
        console.log("onCloseRequested")
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_INFO)
    }
}
