import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id : root
    height : 540
    width : DEVICE_WIDTH === 1920 ? 1545 : 905

    //********************************PROPERTY**********************************
    property var chargingText: [TranslationsModel.STR_EV_MAXIMUM, TranslationsModel.STR_EV_DECELERATION, TranslationsModel.STR_EV_LOW]

    QEVChargeHorizontalListButton {
        id: fastCharge
        usingArrow: true
        btnWidth: 905
        txtWidth: 775
        label: TranslationsModel.STR_EV_CHARGING_CURRENT_NORMAL_STATION
        percent: chargingText[AppPHEVModel.BatChgLvl]
        onReleased: {
            // Check Obc state
            if (AppPHEVModel.obcReady !== 0) {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_NORMAL_STATION
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
            else
            {
                // show Error Popup
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }
        }
    }
    QEVChargeHorizontalListButton {
        id: normalCharge
        usingArrow: true
        anchors.top: fastCharge.bottom
        btnWidth: 905
        txtWidth: 775
        label: TranslationsModel.STR_EV_CHARGING_CURRENT_NORMAL_POTABLE
        percent: chargingText[AppPHEVModel.BatAsstPwrLvl]
        onReleased: {
            // Check Obc state
            if (AppPHEVModel.obcReady !== 0) {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
            else
            {
                // show Error Popup
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }
        }
    }

}
