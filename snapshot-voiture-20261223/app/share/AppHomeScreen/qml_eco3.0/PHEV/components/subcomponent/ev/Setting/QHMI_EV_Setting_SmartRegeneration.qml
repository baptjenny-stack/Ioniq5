import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

Item{
    id: currrent
    width: 1545
    height: 540
    property int guideTextIdx: 0

    function getCheckIcon(idx){
        switch(idx){
        case AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_BASE_NAVI:
            return AppPHEVModel.naviBasedRecuperation === APPENUMS.E_CHECKBOX_STATUS_CHECKED
        default:
            return false
        }
    }

    Q_ListViewButton_Runtime_PHEV {
        id: lsvBtn
        width: 905
        height: 540
        anchors {
            left: parent.left
            top: parent.top
        }
        model: AppPHEVModel.smart_Recuperation_Model
        idRadioBtn: AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_STRONG
        itemSelected: AppPHEVModel.smart_Recuperation_Index - idRadioBtn
        onNotifyInteractItem: {
            console.log("QHMI_EV_Setting_Smart_Regeneration.qml onNotifyInteractItem " + id)
            AppPHEVModel.clearTempSettings()
            currrent.guideTextIdx = id
            if(id === AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_BASE_NAVI){
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NAVI_BASE_RECUPERATION
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_NAVI_BASE_RECUPERATION, AppPHEVModel.naviBasedRecuperation === APPENUMS.E_CHECKBOX_STATUS_CHECKED ? APPENUMS.E_CHECKBOX_STATUS_UNCHECKED : APPENUMS.E_CHECKBOX_STATUS_CHECKED)
            }
            else{
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SMART_RECUPERATION_OPT
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_SMART_RECUPERATION_OPT, id)
            }
            AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
        }
    }

    QEV_RightMenuGuides{
        id: rightGuide
        width: 640
        height: parent.height
        anchors.left: lsvBtn.right
        description: TranslationsModel.STR_SETTING_USM_ECO_VEHICLE_SMART_REGENERATION_SYSTEM_DESC
        visibleDescription: true
        imgSource: getRightImages()
    }

    function getRightImages(){
        switch(currrent.guideTextIdx){
        case AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_BASE_NAVI:
            return AppPHEVModel.naviBasedRecuperation ? defineModel.usm_ed_011 : defineModel.usm_ed_011_off
        case AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_STRONG:
            return defineModel.usm_ed_011_faster
        case AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_MEDIUM:
            return defineModel.usm_ed_011_normal
        case AppHome_Enum.E_EV_ECO3_SMART_RECUPERATION_SOFT:
            return defineModel.usm_ed_011_slow
        default:
            return ""
        }
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
        case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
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
        lsvBtn.currentIndex = AppPHEVModel.smart_Recuperation_Index - idRadioBtn
        AppPHEVModel.clearTempSettings()
    }
}
