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
    property var nextDeprtTime: AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]
    property var begOffPeakTime: AppPHEVModel.begOffPeakTime
    property var endOffPeakTime: AppPHEVModel.endOffPeakTime
    property var begExpectedTime: AppPHEVModel.begExpectedTime
    property var endExpectedTime: AppPHEVModel.endExpectedTime
    property bool scheChrgState: AppPHEVModel.scheChrgState
    property bool scheClmtState: AppPHEVModel.scheClmtState
    property int index: 0
    property bool checkMouseArea: false
    property var expectedDay: [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
    property var nextDepartMonth: [TranslationsModel.STR_EV_JAN,TranslationsModel.STR_EV_FEB,TranslationsModel.STR_EV_MAR,TranslationsModel.STR_EV_APR,TranslationsModel.STR_EV_MAY,TranslationsModel.STR_EV_JUN,TranslationsModel.STR_EV_JUL, TranslationsModel.STR_EV_AUG, TranslationsModel.STR_EV_SEP, TranslationsModel.STR_EV_OCT, TranslationsModel.STR_EV_NOV, TranslationsModel.STR_EV_DEC]

    Flickable
    {
        id: flk
        width: 905
        height: 540
        contentHeight: 540
        clip: true
        boundsBehavior: contentHeight === 540 ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds
        QEVChargeHorizontalListButtonExtend {
            id: nextDepart
            btnWidth: 905
            leftImages:["","",""]
            label: TranslationsModel.STR_EV_NEXT_DEPARTURE
            percent: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                     ? nextDepartMonth[AppPHEVModel.nextDepartDate.getMonth()] + " " + AppPHEVModel.nextDepartDate.getDate() + (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage ? TranslationsModel.STR_EV_DAY : "") + " (" + expectedDay[AppPHEVModel.nextDepartDate.getDay()] + ") "+ nextDeprtTime.clockString : TranslationsModel.STR_EV_START_DRIVING_NOT_SET
            arrowSource: [defineModel.ev_btn_set_l_n,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_d]
            onArrowReleased: {
                if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
                else
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING)
            }
        }

        QEVChargeHorizontalListButtonExtend{
            id: idChargingSchedule
            anchors.top: nextDepart.bottom
            cbVisible: true
            mouseEnable: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
            btnWidth: 905
            label: TranslationsModel.STR_EV_SCHEDULED_CHARGING
            percent: begOffPeakTime.clockHour !== 31 && begOffPeakTime.clockMin < 63 && endOffPeakTime.clockHour !== 31 && endOffPeakTime.clockMin < 63
                     ? (AppPHEVModel.scheChrgState && (0 !==AppPHEVModel.nextDeprtTimeList[0].repeatDaysFlag || 0 !==AppPHEVModel.nextDeprtTimeList[1].repeatDaysFlag)
                        && ((!AppPHEVModel.isTimeFormat12 && (0 !== begOffPeakTime.clockHour || 0 !== endOffPeakTime.clockHour)) || (AppPHEVModel.isTimeFormat12 && (12 !== begOffPeakTime.clockHour || 12 !== endOffPeakTime.clockHour || !begOffPeakTime.clockAmPm || !endOffPeakTime.clockAmPm)) || 0 !== begOffPeakTime.clockMin || 0 !== endOffPeakTime.clockMin) ? (AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_PRIORITY ? TranslationsModel.STR_EV_OFF_PEAK_TIME_PRIORITY + "\n("+begOffPeakTime.clockString + "-" + endOffPeakTime.clockString+")"
                                                                                                                                                                                                                                                                                                                                                                                                                                             :(AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_ONLY ? TranslationsModel.STR_EV_OFF_PEAK_TIME_ONLY + "\n("+begOffPeakTime.clockString + "-" + endOffPeakTime.clockString+")"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              : TranslationsModel.STR_EV_SCHE_CHARGING_NOT_SET)) : TranslationsModel.STR_EV_SCHE_CHARGING_NOT_SET)
                     : TranslationsModel.STR_EV_OFF_PEAK_TIME_NOT_SET
            cbSource: AppPHEVModel.scheChrgState && (0 !==AppPHEVModel.nextDeprtTimeList[0].repeatDaysFlag || 0 !==AppPHEVModel.nextDeprtTimeList[1].repeatDaysFlag) && begOffPeakTime.clockHour !== 31 && begOffPeakTime.clockMin < 63 && endOffPeakTime.clockHour !== 31 && endOffPeakTime.clockMin < 63
                      && ((!AppPHEVModel.isTimeFormat12 && (0 !== begOffPeakTime.clockHour || 0 !== endOffPeakTime.clockHour)) || (AppPHEVModel.isTimeFormat12 && (12 !== begOffPeakTime.clockHour || 12 !== endOffPeakTime.clockHour || !begOffPeakTime.clockAmPm || !endOffPeakTime.clockAmPm)) || 0 !== begOffPeakTime.clockMin || 0 !== endOffPeakTime.clockMin) ? [defineModel.co_btn_check_on_n,defineModel.co_btn_check_on_f, defineModel.co_btn_check_on_p, defineModel.co_btn_check_on_d] : [defineModel.co_btn_check_off_n, defineModel.co_btn_check_off_f, defineModel.co_btn_check_off_p, defineModel.co_btn_check_off_d]
            arrowSource: [defineModel.ev_btn_set_l_n,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_d]
            onReleased: {
                // Check VcuReady
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
                if(!begOffPeakTime.isSet || !endOffPeakTime.isSet || (((!AppPHEVModel.isTimeFormat12 && 0 === begOffPeakTime.clockHour && 0 === endOffPeakTime.clockHour) || (AppPHEVModel.isTimeFormat12 && 12 === begOffPeakTime.clockHour && 12 === endOffPeakTime.clockHour && begOffPeakTime.clockAmPm && endOffPeakTime.clockAmPm)) && 0 === begOffPeakTime.clockMin && 0 === endOffPeakTime.clockMin)
                        || begOffPeakTime.clockHour === 31 || begOffPeakTime.clockMin >= 63 || endOffPeakTime.clockHour === 31 || endOffPeakTime.clockMin >= 63)
                {
                    AppPHEVModel.popupInfoText = "STR_EV_SET_OFF_PEAK_TIME"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }else
                {
//                    idChargingSchedule.visibleLoadingIcon = true
//                    idChargingSchedule.opacityCkbox = 0
                    root.checkMouseArea = true
                    AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_SCHEDULED_CHARGING_STATE, !AppPHEVModel.scheChrgState);
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NONE
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PHEV_SAME_SETTING_CHECKING, HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES)
                }
            }
            onArrowReleased: {
                // Check VcuReady
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0 ) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }

    //    QEv_IconAnimationLoading{
    //        id: loadingIcon
    //        anchors{
    //            top: root.index == 1 ? idChargingSchedule.top : idClimateSchedule.top
    //            topMargin: 106/4
    //            left: root.index == 1 ? idChargingSchedule.left : idClimateSchedule.left
    //            leftMargin: 24
    //        }
    //        visible: false
    //    }

        QEVChargeHorizontalListButtonExtend {
            id: idClimateSchedule
            anchors.top: idChargingSchedule.visible ? idChargingSchedule.bottom : nextDepart.bottom
            mouseEnable: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
            cbVisible: true
            btnWidth: 905
            label: TranslationsModel.STR_EV_SCHEDULED_CLIMATE
            percent: AppPHEVModel.targetTempIsSetFirstTime ? (!AppPHEVModel.isClmScheValid ? TranslationsModel.STR_EV_TARGET_TEMP_NOT_SET :
                                                                      (AppPHEVModel.climateScheUnitStr == "℃" ? AppPHEVModel.climateScheVal.toFixed(1) + AppPHEVModel.climateScheUnitStr
                                                                                                              : AppPHEVModel.climateScheVal.toFixed(0) + AppPHEVModel.climateScheUnitStr)):
                                                                    TranslationsModel.STR_EV_TARGET_TEMP_NOT_SET
            cbSource: AppPHEVModel.scheClmtState && AppPHEVModel.isClmScheValid ? [defineModel.co_btn_check_on_n,defineModel.co_btn_check_on_f, defineModel.co_btn_check_on_p, defineModel.co_btn_check_on_d] : [defineModel.co_btn_check_off_n, defineModel.co_btn_check_off_f, defineModel.co_btn_check_off_p, defineModel.co_btn_check_off_d]
            arrowSource: [defineModel.ev_btn_set_l_n,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_p,defineModel.ev_btn_set_l_d]
            defogVisible:AppPHEVModel.targetTempIsSetFirstTime && AppPHEVModel.isClmScheValid && AppPHEVModel.climateDefrost
            onReleased:{
                // Check VcuReady
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0 ) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
//                idClimateSchedule.visibleLoadingIcon = true
//                idClimateSchedule.opacityCkbox = 0
                root.checkMouseArea = true
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_SCHEDULED_CLIMATE_STATE, !AppPHEVModel.scheClmtState);
                AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NONE
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
            }
            onArrowReleased: {
                // Check VcuReady
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0 ) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }

        Item{
            id: status
            anchors.top: idClimateSchedule.bottom
            width: 905
            height: 538 - (nextDepart.height + idChargingSchedule.height + idClimateSchedule.height)

            QText
            {
                id: status_charge_ready
                visible: AppPHEVModel.schedValid()
                anchors
                {
                    left: parent.left
                    leftMargin: 24
                    verticalCenter: status.verticalCenter
                }
                width: 857
                font.family: "HKMC_FONT_R"
                font.pixelSize: ConstantModel.FONT_SIZE_30
                color: ConstantModel.GENERAL_COLOR_GREY
                horizontalAlignment: Text.AlignHCenter
                text: TranslationsModel.STR_EV_EXPECTED_CHARING_TIME + ": " + expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + " - " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString + "\n" + TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP_SETTING
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: ConstantModel.FONT_SIZE_36
            }

            QText
            {
                id:status_des
                visible: !AppPHEVModel.schedValid()
                anchors
                {
                    left: parent.left
                    leftMargin: 24
                    verticalCenter: status.verticalCenter
                }
                font.family: "HKMC_FONT_R"
                font.pixelSize: ConstantModel.FONT_SIZE_30
                color: ConstantModel.GENERAL_COLOR_GREY
                horizontalAlignment: Text.AlignHCenter
                width: 857
                text: (!(nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63) ? TranslationsModel.STR_EV_NEXTDEPERT_FIRST : "")
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: ConstantModel.FONT_SIZE_36
            }
        }
    }

    MouseArea{
        anchors.fill: parent
        enabled: root.checkMouseArea
    }

    Connections
    {
        target: AppPHEVModel
        onNextDepartDateChanged:
        {
            nextDepart.percent = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                    ? nextDepartMonth[AppPHEVModel.nextDepartDate.getMonth()] + " " + AppPHEVModel.nextDepartDate.getDate() + (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage ? TranslationsModel.STR_EV_DAY : "") + " (" + expectedDay[AppPHEVModel.nextDepartDate.getDay()] + ") "+ nextDeprtTime.clockString : TranslationsModel.STR_EV_START_DRIVING_NOT_SET })
            idChargingSchedule.mouseEnable = Qt.binding(function() {return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63); })
            idClimateSchedule.mouseEnable = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63); })
        }
        onSchedValidChanged:
        {
            status_charge_ready.visible = AppPHEVModel.schedValid()
            status_des.visible = !AppPHEVModel.schedValid()
        }
        onCurrentActionCompleted:{
            console.log("2 onCurrentActionCompleted: ",result)
            root.checkMouseArea = false
        }
    }

    Component.onCompleted:
    {
        AppPHEVModel.clearTempSettings()
        AppPHEVModel.updateNextDepartDate()
    }
}
