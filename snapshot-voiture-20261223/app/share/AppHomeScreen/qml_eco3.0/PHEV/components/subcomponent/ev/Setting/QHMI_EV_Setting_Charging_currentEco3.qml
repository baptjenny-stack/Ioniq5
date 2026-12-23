import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

Item{
    id: currrent
    width: 905
    height: 540
    property int batChgLV: AppPHEVModel.BatChgLvl
    property int guideTextIdx: 0

    onBatChgLVChanged: {
       currrent.guideTextIdx = AppPHEVModel.BatChgLvl - 1
    }

    Item {
        id: topLabel
        anchors {
            left: parent.left
            top: parent.top
        }
        width: parent.width
        height: 216

        QText{
            id: ac_charger
            width: 330
            anchors.left: parent.left
            anchors.leftMargin: 33
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 40
            lineHeight: 39
            text:TranslationsModel.STR_EV_NORMAL
            fontSize: 39
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            color: HomeThemeHelper.normalTextRadioBtnColor
        }

        QText{
            id: guide
            width: 839
            anchors {
                left: parent.left
                leftMargin: 33
                verticalCenter: parent.top
                verticalCenterOffset: guide.lineCount > 3 ? 85 + 33 * (guide.lineCount -1) /2
                                                          : 102 + 33 * (guide.lineCount -1) /2
            }
            fontSize: 32
            lineHeight:  33
            lineHeightMode: Text.FixedHeight
            text: (currrent.guideTextIdx === APPENUMS.EV_SETTING_CHARGE_CURRENT_MINIMUM ? TranslationsModel.STR_EV_INCREASING_CHARGING_WARNING : TranslationsModel.STR_EV_CHARGING_PROBLEM_WARNING)
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            color: HomeThemeHelper.normalDescTextRadioBtnColor
        }
    }
    Q_ListViewButton_Runtime_PHEV {
        id: lsvBtn
        width: 905
        height: 324
        anchors {
            left: parent.left
            top: topLabel.bottom
        }
        model: AppPHEVModel.evSettingChargingCurrentModel
        itemSelected: AppPHEVModel.BatChgLvl - 1
        onNotifyInteractItem: {
            currrent.guideTextIdx = id
            AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_CHARGE_CURRENT_ECO_SETTING
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_STATION, id + 1)
            AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
        }
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
        case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET ){
                    //20170617001_Add Begin: hide status bar when popup is showing
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SAVED)
                }
            }
            else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                if (AppPHEVModel.vcuReady === 0)
                {
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                } else
                {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                }
                currrent.guideTextIdx = AppPHEVModel.BatChgLvl - 1
            }
            break
        default:
            break
        }
    }

    Connections{
        target: AppPHEVModel
        onCurrentActionCompleted:{
            console.log("4 onCurrentActionCompleted: ",result)
            currrent.finishCurrentAction()
        }
    }

    Component.onCompleted: {
        lsvBtn.currentIndex = AppPHEVModel.BatChgLvl - 1
        AppPHEVModel.clearTempSettings()
        currrent.guideTextIdx = AppPHEVModel.BatChgLvl - 1
        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_CHARGINGCURRENT)
    }
}
