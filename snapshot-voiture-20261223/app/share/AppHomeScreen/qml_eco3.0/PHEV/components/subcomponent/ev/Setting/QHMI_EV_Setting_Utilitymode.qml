import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id : root
    height : 540
    width : DEVICE_WIDTH === 1920 ? 1545 : 905

    //********************************PROPERTY**********************************
    property bool isCheck: true
    property bool checkMouseArea: false
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    /********************************FUNCTION***********************************/
    property bool isExit: linetab.isExit

    QEVChargeHorizontalListButtonSetting{
        id: utility_mode
        anchors.top: parent.top
        anchors.left: parent.left
        btnWidth: 905
        txtWidth: 689
        label: TranslationsModel.STR_EV_ACTIVATE_UTILITY_MODE
        percent: TranslationsModel.STR_EV_UTILITY_MODE + " : " +(AppPHEVModel.utilityMode === 2 ? TranslationsModel.STR_ON : TranslationsModel.STR_OFF)
        percent_elide: Text.ElideRight
        percent_wrapMode: Text.Wrap
        mouseEnable: AppPHEVModel.utilityMode !== 2
        onReleased: {
            console.log("onReleasedButton Utility")
            if (AppPHEVModel.utilityMode !== 0)
            {
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_UTILITY_MODE, (AppPHEVModel.utilityMode === 2 ? 1 : 2));
                AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_UTILITY_MODE
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
//                visibleLoadingIcon = true
            } else
            {
                AppPHEVModel.popupInfoText = "STR_EV_NOT_CONDITION_UTILTIY_MODE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }
        }
    }

//    MouseArea
//    {
//        anchors.fill: parent
//        enabled: utility_mode.visibleLoadingIcon
//    }

    QText {
        id : textDescript
        anchors.top:utility_mode.bottom
        anchors.topMargin:32
        anchors.left: parent.left
        anchors.leftMargin: 45
        width: 815
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 45
        text : TranslationsModel.STR_EV_UTILITY_MODE_GUIDE
        font.pixelSize: ConstantModel.FONT_SIZE_33
    }
    Component.onCompleted: {
        // clear temp settings
        AppPHEVModel.clearTempSettings()
        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_UTILITYMODE)
    }
}
