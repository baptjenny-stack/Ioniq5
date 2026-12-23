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

    Q_ListViewButton_Runtime_PHEV {
        id: lsvBtn
        width: 905
        height: 540
        anchors {
            left: parent.left
            top: parent.top
        }
        model: AppPHEVModel.trailer_Mode_Model
        itemSelected: AppPHEVModel.trailer_Mode_Index
        onNotifyInteractItem: {
            currrent.guideTextIdx = id
            AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_TRAILER_MODE
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_TRAILER_MODE, id)
            AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
        }
    }

    QEV_RightMenuGuides{
        id: rightGuide
        width: 640
        height: parent.height
        anchors.left: lsvBtn.right
        description: TranslationsModel.STR_SETTING_USM_ECO_VEHICLE_TRAILER_MODE_DESC
        visibleDescription: true
        imgSource: getRightImages()

    }

    function getRightImages(){
        switch(currrent.guideTextIdx){
        case AppHome_Enum.E_EV_ECO3_TRAILER_MODE_AUTO :
            return defineModel.usm_ed_010_01_trailer_mode
        case AppHome_Enum.E_EV_ECO3_TRAILER_MODE_HIGH:
            return defineModel.usm_ed_010_04_trailer_mode
        case AppHome_Enum.E_EV_ECO3_TRAILER_MODE_MEDIUM:
            return defineModel.usm_ed_010_03_trailer_mode
        case AppHome_Enum.E_EV_ECO3_TRAILER_MODE_LIGHT:
            return defineModel.usm_ed_010_02_trailer_mode
        case AppHome_Enum.E_EV_ECO3_TRAILER_MODE_OFF:
            return defineModel.usm_ed_010_00_trailer_mode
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
        lsvBtn.currentIndex = AppPHEVModel.trailer_Mode_Index
        AppPHEVModel.clearTempSettings()
    }
}
