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

    Flickable
    {
        id: flk
        width: 905
        height: 540
        contentHeight: idUsedLocation.height + idLocSetting.height + idScheduleInOnlyLoc.height + currentCharge.height > 540 ?
                           idUsedLocation.height + idLocSetting.height + idScheduleInOnlyLoc.height + currentCharge.height : 540
        clip: true
        boundsBehavior: contentHeight === 540 ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds

        QEVChargeHorizontalListButton {
            id: idUsedLocation
            cbVisible: true
            btnWidth: 905
            btnHeight: 108
            txtWidth: 767
            label: TranslationsModel.STR_EV_USE_LOCATION_BASED_CHARGING
            percent: ""
            cbSource: AppPHEVModel.scheLocState ? [defineModel.co_btn_check_on_n,defineModel.co_btn_check_on_f, defineModel.co_btn_check_on_p, defineModel.co_btn_check_on_d] : [defineModel.co_btn_check_off_n, defineModel.co_btn_check_off_f, defineModel.co_btn_check_off_p, defineModel.co_btn_check_off_d]
            arrowSource: ["","","",""]
            onReleased:{
                if(AppPHEVModel.currentChargeLocation !== "")
                {
                    AppPHEVModel.scheLocState = !AppPHEVModel.scheLocState
                }else
                {
                    AppPHEVModel.popupInfoText = "STR_EV_SET_CHARGING_LOCATION_FIRST_POP_UP"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    AppPHEVModel.scheLocState = false
                }
            }
        }

        QEVChargeHorizontalListButton {
            id: idLocSetting
            anchors.top: idUsedLocation.bottom
            usingArrow: true
            btnWidth: 905
            txtWidth: 689
            label: TranslationsModel.STR_EV_LOCATION_SETTINGS
            percent: AppPHEVModel.currentChargeLocation === "" ? TranslationsModel.STR_EV_LOCATION_NOT_SET : AppPHEVModel.currentChargeLocation
            percent_elide: Text.ElideRight
            percent_wrapMode: Text.Wrap
            onReleased: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI_LOCATION_SETTING)
            }
        }

        QEVChargeHorizontalListButton {
            id: idScheduleInOnlyLoc
            anchors.top: idLocSetting.bottom
            mouseEnable: AppPHEVModel.scheLocState && AppPHEVModel.vcuReady === 1
            usingArrow: true
            btnWidth: 905
            txtWidth: 749
            label: TranslationsModel.STR_EV_SCHEDULED_CHARGING_CLIMATE_IN_LOCATION
            percent: AppPHEVModel.scheLocUsed ? TranslationsModel.STR_EV_USE : TranslationsModel.SET_EV_DO_NOT_USE
            onReleased: {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_ONLY_LOCATION
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }

        QEVChargeHorizontalListButton {
            id: currentCharge
            anchors.top: idScheduleInOnlyLoc.bottom
            usingArrow: true
            mouseEnable: AppPHEVModel.scheLocState && AppPHEVModel.obcReady === 1
            btnWidth: 905
            txtWidth: 749
            label: TranslationsModel.STR_EV_CHARGING_CURRENT_IN_LOCATION
            percent: chargingText[AppPHEVModel.BatChgLvlCurrLoc]
            onReleased: {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_CURR_LOCATION
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }
    }

    /*Sctroll bar*/
    Q_ThemeImage {
        id: scrollbarArea
        x: 890
        y: 0
        width: scrollbar.width
        height: flk.height
        clip: true
        visible: idUsedLocation.height + idLocSetting.height + idScheduleInOnlyLoc.height + currentCharge.height > 540
        Q_StraightScrollBar{
            id: scrollbar
            listContentY:flk.contentY
            listContentHeight:flk.contentHeight
            listHeight: flk.height
            heightSet: 540
            visible: true
        }
    }
    /*Sctroll bar end*/
}
