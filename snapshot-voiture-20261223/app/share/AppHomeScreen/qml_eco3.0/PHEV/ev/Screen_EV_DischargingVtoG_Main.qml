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

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property bool checkMouseArea: false
    property bool  _V2G_SUPPORT: AppPHEVModel.supportV2G
    property bool  _V2L_SUPPORT: AppPHEVModel.supportV2L
    property bool _V2G_STATE_ON: AppPHEVModel.vcmsV2G === 1 || AppPHEVModel.vcmsV2G === 2
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property bool isDisplayDte: AppPHEVModel.V2XDisOpFlag === 1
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
        title: _V2G_SUPPORT ? TranslationsModel.STR_EV_ECO_V2G_SETTING : TranslationsModel.STR_EV_ECO_V2L_SETTING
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
            id: v2g_setting
            usingline: false
            useButton: false
            visible: _V2G_SUPPORT && _V2G_STATE_ON
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin: 180
            textwidth: 862
            on_button: AppPHEVModel.V2GState
            label: TranslationsModel.STR_EV_ECO_V2G
            percent: (AppPHEVModel.vcmsV2G === 1) ? TranslationsModel.STR_EV_ECO_SCHEDULED_DISCHARGING
                                                : (AppPHEVModel.vcmsV2G === 2) ? TranslationsModel.STR_EV_ECO_DYNAMIC_DISCHARGING : ""
            arrowSource: [defineModel.ev_btn_setting_n,defineModel.ev_btn_setting_f,defineModel.ev_btn_setting_p,defineModel.ev_btn_setting_d]
            onArrowReleased: {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_V2G_SETTING
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
            onLongButtonReleased: {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_V2G_SETTING
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
            }
        }
        Rectangle{
            visible: _V2L_SUPPORT
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin: _V2G_SUPPORT && _V2G_STATE_ON ? 288 : 180
            width: 1280
            height: 282
            color: "transparent"
            Q_ThemeImage{
                id: co_bg_list_s_line
                anchors.left: parent.left
                anchors.bottom: parent.top
                width: sourceSize.width
                height: sourceSize.height
                themeSource: defineModel.co_bg_list_s_line
            }
            QText{
                id:label
                text: TranslationsModel.STR_EV_ECO_TARGET_CHARGE_FOR_NEXT_DEPARTURE
                anchors.left:parent.left
                anchors.leftMargin: 39
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 67
            }
            Item{
                width: charging_icon.width + v2G_dte_value.width + 6
                height: charging_icon.height
                anchors.left: label.right
                anchors.leftMargin: 39
                anchors.verticalCenter: label.verticalCenter
                visible: isDisplayDte && !_V2G_SUPPORT
                Q_ThemeImage{
                    id: charging_icon
                    anchors.top: parent.top
                    anchors.left: parent.left
                    height: sourceSize.height
                    width: sourceSize.width
                    themeSource: checkDayGui ? defineModel.ev_ic_charging_info_f : defineModel.ev_ic_charging_f
                }
                QText{
                    id: v2G_dte_value
                    anchors.left: charging_icon.right
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    visible: isDisplayDte
                    fontSize: 39
                    text: getDte()
                }
            }

            QEVVehicletoLoadLimitEco3{
                id: percent_discharging
                anchors.left: parent.left
                anchors.leftMargin: 39
                anchors.top: parent.top
                anchors.topMargin: 114
                valueptr: ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
                onSignalSavedata: {
                    if ((valueptr*10 + 20) !== AppPHEVModel.dischargingLevel)
                    {
                        if(!AppPHEVModel.settingV2XDisChargeLvCondition(valueptr*10 + 20)){
                            percent_discharging.valueptr = ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
                            return
                        }
                        root.checkMouseArea = true;
                        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_DISCHARGING_PERCENT, valueptr*10 + 20);
                        AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
                        AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_DISCHARGING_PERCENT_SETTING
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                    }
                }
            }
        }

    }
    MouseArea
    {
        anchors.fill: parent
        enabled: root.checkMouseArea
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
        case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_DISCHARGING_PERCENT_SETTING)
                {
                    percent_discharging.valueptr = ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
                    AppPHEVModel.clearTempSettings()
                }
            }
            break;
        default:
            break
        }
    }

    function getDte(){
        var valueDte = AppPHEVModel.DteV2G
        if (valueDte == 0){
            return "---"
        }
        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
        {
            return TranslationsModel.STR_EV_EXPECTED_DTE.replace("%s" ,valueDte) + " " + TranslationsModel.STR_EV_UNIT_KM
        }else
        {
            return TranslationsModel.STR_EV_EXPECTED_DTE.replace("%s" ,((valueDte*256.0/412.0)).toFixed(0)) + " " + TranslationsModel.STR_EV_UNIT_MILE
        }
    }

    function checkGoToMainScreen()
    {
        if( !_V2G_SUPPORT && !_V2L_SUPPORT )
        {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
        }
    }

    Connections{
        target: AppPHEVModel
        onCurrentActionCompleted:{
            console.log("4 onCurrentActionCompleted: ",result)
            root.finishCurrentAction()
            root.checkMouseArea = false
//            v2g_setting.iconloading = false
            v2g_setting.boxOpacity = 1
        }
        onDischargingLevelChanged :{
            percent_discharging.valueptr = ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
        }

        onVcmsV2GChanged:{
            checkGoToMainScreen()
        }

        onVcmsV2LChanged:{
            checkGoToMainScreen()
        }
        onUnitSpeedChanged: {
            v2G_dte_value.text = Qt.binding(getDte())
        }

    }
    QContainRightGuideText{
        id: guideText
        y: 180
        label: _V2G_SUPPORT ? TranslationsModel.STR_EV_ECO_V2G_GUIDE_SETTINGS : TranslationsModel.STR_EV_ECO_V2L_GUIDE_SETTINGS
        visible: isWideScreen
    }
    Component.onCompleted: {
        animation.startAnimation()
        AppPHEVModel.clearTempSettings()
        console.log("ev_v2g_main onCompleted!")
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppHomeModel.naviSupport ? [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_CHARGING_STATIONS      , label: TranslationsModel.STR_HOME_CHARGING_STATION_AU     , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                 , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]
                                                                                         : [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]})
        /*EV charge transfer settings screen > Manual > VCMS_V2GMode (0x0), VCMS_V2LMode (0x0) > Back > Screen is blank*/
        checkGoToMainScreen()
    }
}
