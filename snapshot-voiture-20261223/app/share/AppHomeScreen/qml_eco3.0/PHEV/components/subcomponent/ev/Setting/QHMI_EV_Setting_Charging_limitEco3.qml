import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

Item{
    id:root
    width: 905
    height: 540
    property bool checkMouseArea: dc_limit.isMouseEnable || ac_limit.isMouseEnable

    QEVChargeHorizontalListButtonExtend_Eco3{
        id: dc_charger
        btnWidth: 905
        textwidth: 761
        long_button: false
        usingArrow: false
        mouseArrow: false
        anchors.left: parent.left
        anchors.top: parent.top
        label: TranslationsModel.STR_EV_FAST
        percent: AppPHEVModel.batChgLvlFast === -1 ? " ---%" : (AppPHEVModel.batChgLvlFast+"%")
        onReleased: {
            if (AppPHEVModel.batChgLvlFast  !== -1)
            {
                state_updown === 0 ? state_updown = 1 : state_updown = 0
                ac_charger.state_updown = 0
            }
            else
            {
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }

        }
    }
    QEVChargingLimitEco3{
        id: dc_limit
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 108
        visible: dc_charger.state_updown === 1
        perNumber: AppPHEVModel.batChgLvlFast
        help: TranslationsModel.STR_EV_FAST_CHARGING_HELP_ONE_LINE
        isFastCharge: true
    }


    QEVChargeHorizontalListButtonExtend_Eco3{
        id: ac_charger
        btnWidth: 905
        textwidth: 761
        long_button: false
        usingArrow: false
        mouseArrow: false
        anchors.left: parent.left
        anchors.top: dc_charger.bottom
        anchors.topMargin: dc_charger.state_updown === 1 ? 324 : 0
        label: TranslationsModel.STR_EV_NORMAL
        percent: AppPHEVModel.batChgLvlNormal === -1 ? "---%" : (AppPHEVModel.batChgLvlNormal+"%")
        onReleased: {
            if (AppPHEVModel.batChgLvlNormal !== -1)
            {
                state_updown === 0 ? state_updown = 1 : state_updown = 0
                dc_charger.state_updown = 0
            }
            else
            {
                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }
        }
    }

    QEVChargingLimitEco3{
        id: ac_limit
        anchors.left: ac_charger.left
        anchors.top: ac_charger.bottom
        visible: ac_charger.state_updown === 1
        perNumber: AppPHEVModel.batChgLvlNormal
        help: TranslationsModel.STR_EV_NORMAL_CHARGING_HELEP_ONE_LINE
    }

    MouseArea{
        anchors.fill: parent
        enabled: root.checkMouseArea
    }

    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_FAST){
            AppPHEVModel.currentBatChgLvl = AppPHEVModel.batChgLvlFast
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_FAST, AppPHEVModel.currentBatChgLvl);
        }
        else if (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL){
            AppPHEVModel.currentBatChgLvl = AppPHEVModel.batChgLvlNormal
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_NORMAL, AppPHEVModel.currentBatChgLvl);
        }
        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_MAXSOCCHARGE)
    }
}
