import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import AppHome_Enum         1.0
import "../"

Item {
    id: root

    /************************************ PROPERTIES ************************************/
    width:isWideScreen ? 1796 : 1164
    height: 120
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property int   _typeNextDeparture     : 0
    property int   _typeScheduledCharging : 1
    property int   _typeDischarging       : 2
    property alias btnNextDeparture: btn_bottom_next_departure
    property alias btnScheduledCharging: btn_bottom_Scheduled_charging_climate
    property alias btnDischarging: btn_bottom_Discharging
    property int  mainCase: getIndeCase()
    readonly property int _A: 0
    readonly property int _C: 2
    property bool  _V2G_SUPPORT: AppPHEVModel.supportV2G
    property bool  _V2L_SUPPORT:   AppPHEVModel.supportV2L
    property bool checkGuiEco3KMC: false
    property var nextDeprtTime1: AppPHEVModel.nextDeprtTimeList[0]
    property var nextDeprtTime2: AppPHEVModel.nextDeprtTimeList[1]
    property bool isScheduledChargeAndClimateActive: AppPHEVModel.timeValid
                                                     && ((AppPHEVModel.selectedNextDprtId1 && 0 !== nextDeprtTime1.repeatDaysFlag && (nextDeprtTime1.clockHour >= 0 && nextDeprtTime1.clockHour <= 23) && (nextDeprtTime1.clockMin >=0 && nextDeprtTime1.clockMin <=50))
                                                         || (AppPHEVModel.selectedNextDprtId2 && 0 !== nextDeprtTime2.repeatDaysFlag && (nextDeprtTime2.clockHour >= 0 && nextDeprtTime2.clockHour <= 23) && (nextDeprtTime2.clockMin >=0 && nextDeprtTime2.clockMin <=50)) )

    function getIndeCase()
    {
        if( (_V2G_SUPPORT) || (_V2L_SUPPORT) ){
            return _A
        }else{
            return _C
        }
    }

    function showPopupVcuNotRdy() {
        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
    }

    /****************************************button for NE*********************************************/

    Item {
        id: caseA_hmc   //case A and B same
        anchors.fill: parent
        visible: (mainCase === _A) && !checkGuiEco3KMC


        Q_ThemeImage {
            id: btn_bottom
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen ? 564 : 362
            anchors.verticalCenter: parent.verticalCenter
            height: sourceSize.height
            width: sourceSize.width
            themeSource:isWideScreen ? defineModel.ev_btn_bottom_w_n: defineModel.ev_btn_bottom_s_n
        }

        QEvButtonMainScreenEco3{
            id: btn_bottom_next_departure
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen? 14 : 12 //24 : 22
            anchors.top: parent.top
            anchors.topMargin: 19
            typeValue: _typeNextDeparture
            iconWidth:isWideScreen? 540 : 340//530 : 330
            iconHeight: 82
            buttonCase: mainCase
            mouseEnable: AppPHEVModel.timeValid
            icon_btn: [defineModel.ev_ic_nextdeparture_p, defineModel.ev_ic_nextdeparture_f, defineModel.ev_ic_nextdeparture_n]
            lable_btn_text:TranslationsModel.STR_EV_NEXT_DEPARTURE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_NEXTDEPARTURE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING)
                }
            }
        }

        QEvButtonMainScreenEco3{
            id: btn_bottom_Scheduled_charging_climate
            anchors.left: btn_bottom_next_departure.right
            anchors.leftMargin: 10
            anchors.top: parent.top
            anchors.topMargin: 19
            typeValue: _typeScheduledCharging
            iconWidth:isWideScreen? 767 : 385
            iconHeight: 82
            buttonCase: mainCase
            mouseEnable: root.isScheduledChargeAndClimateActive
            isScheduledChargingAndClimateEnable: root.isScheduledChargeAndClimateActive
            icons:isWideScreen ? ["","",defineModel.ev_btn_bottom_w_p_l,""] : ["","",defineModel.ev_btn_bottom_s_p_l,""]
            icon_btn: [defineModel.ev_ic_scheduled_climate_p, defineModel.ev_ic_scheduled_climate_f, defineModel.ev_ic_scheduled_climate_n]
            lable_btn_text: TranslationsModel.STR_EV_ECO_CHARGING_CLIMATE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SCHEDULEDCHARGING_AND_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_MAIN)
                }
            }
        }
        QEvButtonMainScreenEco3{
            id: btn_bottom_Discharging
            anchors.left: devider_bottom_2.right
            anchors.top: parent.top
            anchors.topMargin: 19
            typeValue: _typeDischarging
            iconWidth:isWideScreen ? 442 : 394
            iconHeight: 82
            buttonCase: mainCase
            icons:isWideScreen ? ["","",defineModel.ev_btn_bottom_w_p_r,""]  : ["","",defineModel.ev_btn_bottom_s_p_r,""]
            icon_btn: [defineModel.ev_ic_discharge_p, defineModel.ev_ic_discharge_f, defineModel.ev_ic_discharge_n]
            lable_btn_text: _V2G_SUPPORT ? TranslationsModel.STR_EV_ECO_V2G_SETTING : TranslationsModel.STR_EV_ECO_V2L_SETTING
            lable_btn_size_text: btn_bottom_Scheduled_charging_climate.lable_btn_size_text
            onReleased: {
                AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVTRANSFER_SETTINGS)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_DISCHARGING_MAIN);
            }
        }

        Q_ThemeImage {
            id: devider_bottom_2
            anchors.horizontalCenter: btn_bottom_Scheduled_charging_climate.right
            anchors.verticalCenter: btn_bottom_Scheduled_charging_climate.verticalCenter
            height: sourceSize.height
            width: sourceSize.width
            themeSource: defineModel.ev_etc_bottom_divider
        }
    }


    Item {
        id: caseC
        anchors.fill: parent
        visible: mainCase === _C && !checkGuiEco3KMC

        QEvButtonMainScreenEco3{
            id: btn_bottom_next_departure_C
            anchors.left: parent.left
            anchors.leftMargin:isWideScreen? 22 : 22
            anchors.top: parent.top
            anchors.topMargin: 19
            typeValue: _typeNextDeparture
            buttonCase: mainCase
            mouseEnable: AppPHEVModel.timeValid
            iconWidth:isWideScreen? 865 : 550
            iconHeight: 82
            icon_btn: [defineModel.ev_ic_nextdeparture_p, defineModel.ev_ic_nextdeparture_f, defineModel.ev_ic_nextdeparture_n]
            lable_btn_text:TranslationsModel.STR_EV_NEXT_DEPARTURE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_NEXTDEPARTURE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING)
                }
            }
        }

        QEvButtonMainScreenEco3{
            id: btn_bottom_Scheduled_charging_climate_2
            anchors.left: btn_bottom_next_departure_C.right
            anchors.leftMargin:isWideScreen? 22 : 20
            anchors.top: parent.top
            anchors.topMargin: 19
            typeValue: _typeScheduledCharging
            buttonCase: mainCase
            mouseEnable: root.isScheduledChargeAndClimateActive
            isScheduledChargingAndClimateEnable: root.isScheduledChargeAndClimateActive
            iconWidth:isWideScreen? 865 : 550
            iconHeight: 82
            icon_btn: [defineModel.ev_ic_scheduled_climate_p, defineModel.ev_ic_scheduled_climate_f, defineModel.ev_ic_scheduled_climate_n]
            lable_btn_text: TranslationsModel.STR_EV_ECO_CHARGING_CLIMATE
            lable_btn_width: 627
            icons: isWideScreen? [defineModel.ev_btn_bottom_w_01_n,"",defineModel.ev_btn_bottom_w_01_p,""] :  [defineModel.ev_btn_bottom_s_01_n,"",defineModel.ev_btn_bottom_s_01_p,""]
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SCHEDULEDCHARGING_AND_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_MAIN)
                }
            }
        }
    }

    /****************************************button for CV*********************************************/


    Item {
        id: caseA_kmc   //case A and B same
        anchors.fill: parent
        visible: (mainCase === _A) && checkGuiEco3KMC


        Q_ThemeImage {
            id: btn_bottom_cv
            anchors.left: btn_bottom_Scheduled_charging_climate_cv.left
            anchors.verticalCenter: parent.verticalCenter
            height:82
            width:isWideScreen ? 1210 : 780
            themeSource:isWideScreen ? defineModel.ev_btn_bottom_w_n: defineModel.ev_btn_bottom_s_n
        }

        QEvButtonMainScreenEco3KMC_NextDeparture{
            id: btn_bottom_next_departure_cv
            anchors.left: parent.left
            anchors.leftMargin:isWideScreen? 14 : 12 //24 : 22
            anchors.top: parent.top
            anchors.topMargin: 19
            iconWidth:isWideScreen? 540 : 340 //530 : 330
            iconHeight: 82
            buttonCase: mainCase
            mouseEnable: AppPHEVModel.timeValid
            icon_btn: [defineModel.ev_ic_nextdeparture_p, defineModel.ev_ic_nextdeparture_f, defineModel.ev_ic_nextdeparture_n]
            lable_btn_text:TranslationsModel.STR_EV_NEXT_DEPARTURE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_NEXTDEPARTURE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING)
                }
            }
        }

        QEvButtonMainScreenEco3KMC_ScheduledCharging{
            id: btn_bottom_Scheduled_charging_climate_cv
            anchors.left: btn_bottom_next_departure_cv.right
            anchors.leftMargin:isWideScreen? 10 : 8
            anchors.top: parent.top
            anchors.topMargin: 19
            iconWidth:isWideScreen? 767 : 385
            iconHeight: 82
            buttonCase: mainCase
            mouseEnable: root.isScheduledChargeAndClimateActive
            isScheduledChargeAndClimateEnable: root.isScheduledChargeAndClimateActive
            icons:isWideScreen? ["","",defineModel.ev_btn_bottom_w_p_l,""] : ["","",defineModel.ev_btn_bottom_s_p_l,""]
            icon_btn: [defineModel.ev_ic_scheduled_climate_p, defineModel.ev_ic_scheduled_climate_f, defineModel.ev_ic_scheduled_climate_n]
            lable_btn_text: TranslationsModel.STR_EV_ECO_CHARGING_CLIMATE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SCHEDULEDCHARGING_AND_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_MAIN)
                }
            }
        }

        QEvButtonMainScreenEco3KMC_Discharging{
            id: btn_bottom_Discharging_cv
            anchors.left: devider_bottom_2_cv.right
            anchors.top: parent.top
            anchors.topMargin: 19
            iconWidth:isWideScreen ? 443 : 395
            iconHeight: 82
            buttonCase: mainCase
            icons:isWideScreen ? ["","",defineModel.ev_btn_bottom_w_p_r,""]  : ["","",defineModel.ev_btn_bottom_s_p_r,""]
            icon_btn: [defineModel.ev_ic_discharge_p, defineModel.ev_ic_discharge_f, defineModel.ev_ic_discharge_n]
            lable_btn_text: _V2G_SUPPORT ? TranslationsModel.STR_EV_ECO_V2G_SETTING : TranslationsModel.STR_EV_ECO_V2L_SETTING
            lable_btn_size_text: btn_bottom_Scheduled_charging_climate_cv.lable_btn_size_text
            onReleased: {
                AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVTRANSFER_SETTINGS)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_DISCHARGING_MAIN)
            }
        }

        Q_ThemeImage {
            id: devider_bottom_2_cv
            anchors.horizontalCenter: btn_bottom_Scheduled_charging_climate_cv.right
            anchors.verticalCenter: btn_bottom_Scheduled_charging_climate_cv.verticalCenter
            height: sourceSize.height
            width: sourceSize.width
            themeSource: defineModel.ev_etc_bottom_divider
        }
    }


    Item {
        id: caseC_kmc
        anchors.fill: parent
        visible: mainCase === _C && checkGuiEco3KMC

        QEvButtonMainScreenEco3KMC_NextDeparture{
            id: btn_bottom_next_departure_C_cv
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.top: parent.top
            anchors.topMargin: 19
            buttonCase: mainCase
            mouseEnable: AppPHEVModel.timeValid
            iconWidth:isWideScreen? 865 : 550
            iconHeight: 82
            icon_btn: [defineModel.ev_ic_nextdeparture_p, defineModel.ev_ic_nextdeparture_f, defineModel.ev_ic_nextdeparture_n]
            lable_btn_text:TranslationsModel.STR_EV_NEXT_DEPARTURE
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_NEXTDEPARTURE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING)
                }
            }
        }
        QEvButtonMainScreenEco3KMC_ScheduledCharging{
            id: btn_bottom_Scheduled_charging_climate_2_cv
            anchors.left: btn_bottom_next_departure_C_cv.right
            anchors.leftMargin:isWideScreen? 22 : 20
            anchors.top: parent.top
            anchors.topMargin: 19
            buttonCase: mainCase
            mouseEnable: root.isScheduledChargeAndClimateActive
            isScheduledChargeAndClimateEnable: root.isScheduledChargeAndClimateActive
            iconWidth:isWideScreen? 865 : 550
            iconHeight: 82
            icon_btn: [defineModel.ev_ic_scheduled_climate_p, defineModel.ev_ic_scheduled_climate_f, defineModel.ev_ic_scheduled_climate_n]
            lable_btn_text: TranslationsModel.STR_EV_ECO_CHARGING_CLIMATE
            lable_btn_width: 627
            icons: isWideScreen? [defineModel.ev_btn_bottom_w_01_n,"",defineModel.ev_btn_bottom_w_01_p,""] :  [defineModel.ev_btn_bottom_s_01_n,"",defineModel.ev_btn_bottom_s_01_p,""]
            onReleased:
            {
                if (AppPHEVModel.vcuReady === 0)
                {
                    showPopupVcuNotRdy()
                } else
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SCHEDULEDCHARGING_AND_CLIMATE)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_MAIN)
                }
            }
        }
    }

    /**********************************************************************************************/



}
