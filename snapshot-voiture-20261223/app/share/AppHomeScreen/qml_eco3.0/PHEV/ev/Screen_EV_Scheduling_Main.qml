import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/common/ev"
import "../components/subcomponent/ev/Setting"
import "../components/subcomponent/ev/ChargingAndClimateScheduling"


QRootScreen {
    /********************************************************************************************
      ID
      *******************************************************************************************/
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    property var nextDeprtTime: AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]
    property var begOffPeakTime: AppPHEVModel.begOffPeakTime
    property var endOffPeakTime: AppPHEVModel.endOffPeakTime
    property bool isOffPeakTimeisSet: (begOffPeakTime.clockHour !== 31) && (begOffPeakTime.clockMin < 63) && (endOffPeakTime.clockHour !== 31) && (endOffPeakTime.clockMin < 63)
    property bool isOffPeakTimeValid: ((!AppPHEVModel.isTimeFormat12 && (0 !== begOffPeakTime.clockHour || 0 !== endOffPeakTime.clockHour)) || (AppPHEVModel.isTimeFormat12 && (12 !== begOffPeakTime.clockHour || 12 !== endOffPeakTime.clockHour || !begOffPeakTime.clockAmPm || !endOffPeakTime.clockAmPm)) || 0 !== begOffPeakTime.clockMin || 0 !== endOffPeakTime.clockMin)
    property bool isScheduledChargingisSet: (0 !==AppPHEVModel.nextDeprtTimeList[0].repeatDaysFlag) || (0 !==AppPHEVModel.nextDeprtTimeList[1].repeatDaysFlag)
    property var begExpectedTime: AppPHEVModel.begExpectedTime
    property var endExpectedTime: AppPHEVModel.endExpectedTime
    property bool scheChrgState: AppPHEVModel.scheChrgState
    property bool scheClmtState: AppPHEVModel.scheClmtState
    property var expectedDay: [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
    property var nextDepartMonth: [TranslationsModel.STR_EV_JAN,TranslationsModel.STR_EV_FEB,TranslationsModel.STR_EV_MAR,TranslationsModel.STR_EV_APR,TranslationsModel.STR_EV_MAY,TranslationsModel.STR_EV_JUN,TranslationsModel.STR_EV_JUL, TranslationsModel.STR_EV_AUG, TranslationsModel.STR_EV_SEP, TranslationsModel.STR_EV_OCT, TranslationsModel.STR_EV_NOV, TranslationsModel.STR_EV_DEC]
    property bool checkMouseArea: false
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    function getScheduledChargingDesc(){
        var ret = ""
        if(root.isOffPeakTimeisSet && root.isOffPeakTimeValid){
            var timeString = " ("+begOffPeakTime.clockString + " - " + endOffPeakTime.clockString+")"
            if(root.isScheduledChargingisSet){
                ret = AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_PRIORITY    ? TranslationsModel.STR_EV_OFF_PEAK_TIME_PRIORITY + timeString  :
                      AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_ONLY        ? TranslationsModel.STR_EV_OFF_PEAK_TIME_ONLY + timeString      : TranslationsModel.STR_EV_OFF_PEAK_TIME_NOT_SET
            }
            else{
                ret = AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_PRIORITY    ? TranslationsModel.STR_EV_OFF_PEAK_TIME_PRIORITY + timeString  :
                      AppPHEVModel.chargingMode === APPENUMS.E_CHARGING_OFFPEAK_ONLY        ? TranslationsModel.STR_EV_OFF_PEAK_TIME_ONLY + timeString      : TranslationsModel.STR_EV_OFF_PEAK_TIME_NOT_SET
            }
        }
        else{
            ret = TranslationsModel.STR_EV_OFF_PEAK_TIME_NOT_SET
        }
        return ret
    }

    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    //****************************************** TopBar ******************************************
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_ECO_CHARGING_CLIMATE
    }

    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         anchors.left: headerMenu.left
         anchors.top: headerMenu.bottom
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
     }

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
        id: contentArea
        anchors.fill: parent
        QEVChargeHorizontalListTwoButtonExtend_Eco3{
            id: scheduled_charging
            mouseEnable: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin: 180
            textwidth:  862
            on_button: AppPHEVModel.scheChrgState && (0 !==AppPHEVModel.nextDeprtTimeList[0].repeatDaysFlag || 0 !==AppPHEVModel.nextDeprtTimeList[1].repeatDaysFlag) && begOffPeakTime.clockHour !== 31 && begOffPeakTime.clockMin < 63 && endOffPeakTime.clockHour !== 31 && endOffPeakTime.clockMin < 63
                       && ((!AppPHEVModel.isTimeFormat12 && (0 !== begOffPeakTime.clockHour || 0 !== endOffPeakTime.clockHour)) || (AppPHEVModel.isTimeFormat12 && (12 !== begOffPeakTime.clockHour || 12 !== endOffPeakTime.clockHour || !begOffPeakTime.clockAmPm || !endOffPeakTime.clockAmPm)) || 0 !== begOffPeakTime.clockMin || 0 !== endOffPeakTime.clockMin)
            label: TranslationsModel.STR_EV_SCHEDULED_CHARGING
            percent: getScheduledChargingDesc()
            percentProperty.font.pixelSize: (percentProperty.contentWidth > textwidth) ? 30 : 33
            percentProperty.wrapMode: Text.NoWrap
            arrowSource: [defineModel.ev_btn_setting_n,defineModel.ev_btn_setting_f,defineModel.ev_btn_setting_p,defineModel.ev_btn_setting_d]
            onLongButtonReleased: {
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
                if(!begOffPeakTime.isSet || !endOffPeakTime.isSet || (((!AppPHEVModel.isTimeFormat12 && 0 === begOffPeakTime.clockHour && 0 === endOffPeakTime.clockHour) || (AppPHEVModel.isTimeFormat12 && 12 === begOffPeakTime.clockHour && 12 === endOffPeakTime.clockHour && begOffPeakTime.clockAmPm && endOffPeakTime.clockAmPm)) && 0 === begOffPeakTime.clockMin && 0 === endOffPeakTime.clockMin)
                        || begOffPeakTime.clockHour === 31 || begOffPeakTime.clockMin >= 63 || endOffPeakTime.clockHour === 31 || endOffPeakTime.clockMin >= 63)
                {
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
                }else
                {
//                    scheduled_charging.iconloading = true
//                    scheduled_charging.boxOpacity = 0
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
        QEVChargeHorizontalListTwoButtonExtend_Eco3{
            id: target_temperature
            imagePattern: "general/co_btn_bottom"
            mouseEnable: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
            anchors.left: parent.left
            textwidth: 862
            anchors.top : scheduled_charging.bottom
            on_button: AppPHEVModel.scheClmtState && AppPHEVModel.isClmScheValid
            label: TranslationsModel.STR_EV_SCHEDULED_CLIMATE
            percentProperty.visible: AppPHEVModel.targetTempIsSetFirstTime && AppPHEVModel.isClmScheValid
            percent: AppPHEVModel.climateScheUnitStr == "℃" ? ( AppPHEVModel.climateScheVal.toFixed(1) + " " + AppPHEVModel.climateScheUnitStr)
                                                              :( AppPHEVModel.climateScheVal.toFixed(0) + " " + AppPHEVModel.climateScheUnitStr)

            notSetTempareture.text:  TranslationsModel.STR_EV_TARGET_TEMP_NOT_SET
            defogVisible: AppPHEVModel.targetTempIsSetFirstTime && AppPHEVModel.isClmScheValid && AppPHEVModel.climateDefrost
            arrowSource: [defineModel.ev_btn_setting_n,defineModel.ev_btn_setting_f,defineModel.ev_btn_setting_p,defineModel.ev_btn_setting_d]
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
            onLongButtonReleased: {
                if (AppPHEVModel.vcuReady == 0 && AppPHEVModel.HcuRdy === 0 ) {
                    // show Error Popup
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                    return
                }
//                target_temperature.iconloading = true
//                target_temperature.boxOpacity = 0
                root.checkMouseArea = true

                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_SCHEDULED_CLIMATE_STATE, !AppPHEVModel.scheClmtState);
                AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NONE
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
            }
        }

        QText{
            id: time_text
            visible:  AppPHEVModel.schedValid()
            text:TranslationsModel.STR_EV_EXPECTED_CHARING_TIME  + ": " + expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + " - " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString + "\n" +TranslationsModel.STR_EV_CHARGING_TIME_WARNING
            font.pixelSize: ConstantModel.FONT_SIZE_30
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: ConstantModel.FONT_SIZE_36
            anchors.horizontalCenter: target_temperature.horizontalCenter
            anchors.verticalCenter: target_temperature.bottom
            anchors.verticalCenterOffset: 150
        }

        function finishCurrentAction(){
            switch(AppPHEVModel.currentAction)
            {
            case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
                if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                    if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET ){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SAVED)
                    }
                }
                else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                }
                break
            default:
                break
            }
        }
        Connections
        {
            target: AppPHEVModel
            onNextDepartDateChanged:
            {
                scheduled_charging.mouseEnable = Qt.binding(function() {return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63); })
                target_temperature.mouseEnable = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63); })
            }

            onSchedValidChanged:
            {
                time_text.visible = AppPHEVModel.schedValid()
            }

            onCurrentActionCompleted:{
                console.log("2 onCurrentActionCompleted: ",result)
//                scheduled_charging.iconloading = false
                scheduled_charging.boxOpacity = 1
//                target_temperature.iconloading = false
                target_temperature.boxOpacity = 1
                root.checkMouseArea = false
                contentArea.finishCurrentAction()
            }
        }
    }

    MouseArea{
        anchors.fill: parent
        enabled: root.checkMouseArea
    }

    QContainRightGuideText{
        id: guideText
        y: 180
        label: TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP + "\n" +TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP_SETTING
        visible: isWideScreen
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("ev_scheduling_main onCompleted!")
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppHomeModel.naviSupport ? [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_CHARGING_STATIONS      , label: TranslationsModel.STR_HOME_CHARGING_STATION_AU     , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]
                                                                                         :[
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]})
        AppPHEVModel.clearTempSettings()
        AppPHEVModel.updateNextDepartDate()
    }
}
