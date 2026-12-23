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

    QEVChargeHorizontalListButton {
        id: fastCharge
        usingArrow: true
        btnWidth: 905
        txtWidth: 717
        label: TranslationsModel.STR_EV_CHARGE_LIMIT_FAST
        percent: AppPHEVModel.batChgLvlFast === -1 ? TranslationsModel.STR_EV_PERCENTAGE.replace("##", "---") : TranslationsModel.STR_EV_PERCENTAGE.replace("##", AppPHEVModel.batChgLvlFast)
        onReleased: {
            if(AppPHEVModel.batChgLvlFast === -1)
            {
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }else
            {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_FAST
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }
    }
    QEVChargeHorizontalListButton {
        id: normalCharge
        usingArrow: true
        anchors.top: fastCharge.bottom
        btnWidth: 905
        txtWidth: 717
        label: TranslationsModel.STR_EV_CHARGE_LIMIT_NORMAL
        percent: AppPHEVModel.batChgLvlNormal === -1 ? TranslationsModel.STR_EV_PERCENTAGE.replace("##", "---") : TranslationsModel.STR_EV_PERCENTAGE.replace("##", AppPHEVModel.batChgLvlNormal)
        onReleased: {
            if(AppPHEVModel.batChgLvlNormal === -1)
            {
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }else
            {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_NORMAL
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }
    }

}
