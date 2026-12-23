import QtQuick          2.0
import QtQuick          2.2
import HMIEVENTS        1.0
import APPENUMS             1.0
import "../components"
import "../components/common"
import "../components/common/ev"

Item{
    id: root
    y: ConstantModel.MENU_BAR_Y
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: ConstantModel.SCREEN_HEIGHT //20170617001_Add Begin: hide status bar when popup is showing
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property bool _V2G_SUPPORT: ( AppPHEVModel.vcmsV2G === 1 || AppPHEVModel.vcmsV2G === 2 )

    property alias popupTitle: idTitle.text
    readonly property string schedulingDir: "../components/subcomponent/ev/ChargingAndClimateScheduling/"
    readonly property string settingDir: "../components/subcomponent/ev/Setting/"
    property int indexLoadingIcon: 0
    property int indexHandle: 0

    property var nextDeprtTime: AppPHEVModel.tmpNextDprtTime
    property var begOffPeakTime: AppPHEVModel.tmpBegOffPeak
    property var endOffPeakTime: AppPHEVModel.tmpEndOffPeak

    //enabled: isEnabled
    Rectangle{
        width: AppHomeModel.isShowingSSOSD ? ConstantModel.SCREEN_WIDE_WIDTH : parent.width
        height: parent.height
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: AppHomeModel.sysPopupShowing || (AppHomeModel.isOnScrShowing && 33 !== AppHomeModel.currentOnScreen)? 0 : 0.7
    }
    MouseArea{
        width: parent.width
        height: DEVICE_HEIGHT
        anchors {
            top: parent.top
            topMargin: -90
            left: parent.left
        }

        onClicked: {
            root.indexHandle = 2
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            rec_parent.startCloseAnimation()
        }
    }
    QPopupNoAnimationItem{
        id: rec_parent
        anchors.top: parent.top
        anchors.topMargin: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING ? 50 : 0
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING ? 470 : 630
        //aniDuration: 100
        // background
        MouseArea {
            anchors.fill: idBG
        }

        QVerticalButton{
            id: idBG
            btnHeight:  AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING ? 461 : 621
            topImages: defineModel.co_bg_popup_max_t
            middleImages: defineModel.co_bg_popup_max_m
            botImages: defineModel.co_bg_popup_max_b
            anchors.centerIn: parent
        }
        // title bar
        Q_ThemeImage{
            id: idTitleBar
            y: idBG.y
            width: idBG.width
            height: 90
            anchors.horizontalCenter: idBG.horizontalCenter
            themeSource: defineModel.co_bg_popup_title
            QText{
                id: idTitle
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                text: getPopupTitle()
                font.pixelSize: 42
                font.family: "HKMC_FONT_B"
                color: checkDayGui ? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            }
        }
        // popup content area
        Loader{
            id: idpopupListArea
            anchors.top: idTitleBar.bottom
            anchors.left: idBG.left
            width: idBG.width
            height: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING ? 273 : 432
            source: getPopupSource()
        }

        // bottom buttons
        Item{
            anchors.top: idpopupListArea.bottom
            anchors.left: idBG.left
            width: idBG.width
            height: 99
            QEvButtonBox{
                id: idBtnOK
                imagePattern: "general/co_btn_bottom"
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.top: parent.top
                anchors.topMargin: 9
                btnWidth: (parent.width-36)/2
                btnHeight: 78
                label: TranslationsModel.STR_EV_OK
                labelColor: checkDayGui ? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                labelOpacity: enabled ? 1 : (checkDayGui? 0.2 : 0.1)
                enabled: getOKButtonEnable()
                onReleased: {
                    if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0 && (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET
                                                                                   ||AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET)) {
                        AppPHEVModel.isPopupScreenShowing = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }
                    if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0 && AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET) {
                        AppPHEVModel.isBackToValidScreen = true
                        AppPHEVModel.isPopupScreenShowing = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }

                    if (AppPHEVModel.obcReady === 0 && (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_STATION
                                                      ||AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE))
                    {
                        AppPHEVModel.isPopupScreenShowing = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }

                    root.indexLoadingIcon = 1
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                    if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET
                     || AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET)
                    {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PHEV_SAME_SETTING_CHECKING, HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES)
                    }
                    else
                    {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                    }
                }

            }



            QEvButtonBox{
                id: idBtnCancel
                imagePattern: "general/co_btn_bottom"
                anchors.left: idBtnOK.right
                anchors.leftMargin: 12
                anchors.top: parent.top
                anchors.topMargin: 9
                btnWidth: idBtnOK.width
                btnHeight: idBtnOK.height
                label: TranslationsModel.STR_EV_CANCEL
                labelColor: checkDayGui ? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                onReleased: {
                    if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0 && (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET
                                                                                   ||AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET)) {
                        AppPHEVModel.isPopupScreenShowing = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }
                    if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0 && AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET) {
                        AppPHEVModel.isPopupScreenShowing = true
                        AppPHEVModel.isBackToValidScreen = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }

                    if (AppPHEVModel.obcReady === 0 && (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_STATION
                                                      ||AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE))
                    {
                        AppPHEVModel.isPopupScreenShowing = true
                        // show Error Popup
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        return
                    }

                    root.indexHandle = 1
                    root.indexLoadingIcon = 2
                    rec_parent.startCloseAnimation()
                }
            }

//            QEv_IconAnimationLoading{
//                id: loadingIconOk
//                anchors{
//                    verticalCenter: idBtnOK.verticalCenter
//                    left: idBtnOK.left
//                    leftMargin: 30
//                }
//                visible: false
//            }

//            QEv_IconAnimationLoading{
//                id: loadingIconNotUse
//                anchors{
//                    verticalCenter: idBtnCancel.verticalCenter
//                    left: idBtnCancel.left
//                    leftMargin: 30
//                }
//                visible: false
//            }

            Connections{
                target: AppPHEVModel

                onCurrentActionCompleted:{
                    console.log("5 onCurrentActionCompleted: ",result)
                    root.indexLoadingIcon = 0
//                    loadingIconOk.visible = false
//                    loadingIconNotUse.visible = false
                    root.finishCurrentAction()
                    mouseAreaPopup.enabled = false
                }

                onNotifyShowLoadingIcon: {
                    console.log("Show loading Icon: ")
                    mouseAreaPopup.enabled = true
//                    switch(root.indexLoadingIcon){
//                    case 1:
//                        loadingIconOk.visible = true
//                        break;
//                    case 2:
//                        loadingIconNotUse.visible = true
//                        break;
//                    default:
//                        break;
//                    }
                }

                onVcmsV2GChanged:{
                    if ((AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING) && !_V2G_SUPPORT)
                    {
                        root.indexHandle = 1
                        root.indexLoadingIcon = 2
                        rec_parent.startCloseAnimation()
                    }
                }
            }
        }

        onClosePopupFinish:
        {
            switch(root.indexHandle)
            {
            case 1:
                AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_CANCEL_SETTINGS;
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_NO, AppPHEVModel.popupCtrl)
                break
            case 2:
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SUBSCREEN)
                break
            case 3:
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SUBSCREEN)
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET ){
                    //20170617001_Add Begin: hide status bar when popup is showing
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SAVED)
                }
                break
            case 4:
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SUBSCREEN)
                if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_DELETED)
                }
                break
            default:
                break
            }
        }
    }

    MouseArea{
        id: mouseAreaPopup
        enabled: false
        anchors.fill: parent
    }

    function getPopupTitle(){
        switch(AppPHEVModel.popupCtrl){
        case APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET:
            return TranslationsModel.STR_EV_SCHEDULED_CLIMATE_SETTINGS
        case APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET:
            if( AppPHEVModel.nextDeprtTimeIndex == 0 ){
                return TranslationsModel.STR_EV_1_START_DRIVING
            }
            else{
                return TranslationsModel.STR_EV_2_START_DRIVING
            }
        case APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET:
            return TranslationsModel.STR_EV_OFF_PEAK_TIME_SETTINGS
        case APPENUMS.E_POPUP_SETTING_FAST:
        case APPENUMS.E_POPUP_SETTING_NORMAL:
            return TranslationsModel.STR_EV_STATE_OF_CHARGE_LIMIT
        case APPENUMS.E_POPUP_SETTING_NORMAL_STATION:
            return TranslationsModel.STR_EV_NORMAL_STATION
        case APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE:
            return TranslationsModel.STR_EV_AC_CHARGER_PORTABLE
        case APPENUMS.E_POPUP_SETTING_CURR_LOCATION:
            return TranslationsModel.STR_EV_CHARGING_CURRENT_IN_LOCATION
        case APPENUMS.E_POPUP_SETTING_ONLY_LOCATION:
            return TranslationsModel.STR_EV_ONLY_IN_DEFINED_LOCATION
        case APPENUMS.E_POPUP_V2G_SETTING:
            return TranslationsModel.STR_EV_ECO_POPUP_TITLE_V2G_SETTINGS
        default:
            console.log("Invalid popup title")
            return ""
        }
    }

    function getPopupSource(){
        switch(AppPHEVModel.popupCtrl){
        case APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET:
            return schedulingDir+"QHMI_EV_Scheduling_Popup_ClimateSettings.qml"
        case APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET:
            return schedulingDir+"QHMI_EV_Scheduling_Popup_StartDriving.qml"
        case APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET:
            return schedulingDir+"QHMI_EV_Scheduling_Popup_OffpeakSet.qml"
        case APPENUMS.E_POPUP_SETTING_FAST:
        case APPENUMS.E_POPUP_SETTING_NORMAL:
            return settingDir+"QHMI_EV_Setting_Popup_ChargeLimit.qml"
        case APPENUMS.E_POPUP_SETTING_NORMAL_STATION:
        case APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE:
        case APPENUMS.E_POPUP_SETTING_CURR_LOCATION:
            return settingDir+"QHMI_EV_Setting_Popup_ChargeCurrent.qml"
        case APPENUMS.E_POPUP_SETTING_ONLY_LOCATION:
            return schedulingDir + "QHMI_EV_Scheduling_UsedLocation.qml"
        case APPENUMS.E_POPUP_V2G_SETTING:
            return settingDir + "QHMI_EV_Setting_Popup_V2G_Setting.qml"
        default:
            console.log("Invalid popup source")
            return ""
        }
    }



    function finishCurrentAction(){
        if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_HIDE)
        {
            root.indexHandle = 2
            rec_parent.startCloseAnimation()
            return
        }
        switch(AppPHEVModel.currentAction)
        {
           case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
               if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                   root.indexHandle = 3
                   rec_parent.startCloseAnimation()
               }
               else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
               }
               break
           case APPENUMS.E_USER_ACTION_RESET_DRIVING_HISTORY:
               root.indexHandle = 4
               rec_parent.startCloseAnimation()
               break;
           default:
               break
        }
    }

    function getOKButtonEnable()
    {
        switch(AppPHEVModel.popupCtrl){
        case APPENUMS.E_POPUP_SCHEDULING_CLIMATE_SET:
            if((AppPHEVModel.tmpClimateScheVal - AppPHEVModel.climateScheVal < 0.2 && AppPHEVModel.climateScheVal - AppPHEVModel.tmpClimateScheVal < 0.2)
                    && AppPHEVModel.tmpClimateDefrost === AppPHEVModel.climateDefrost && AppPHEVModel.scheClmtState
                    && mouseAreaPopup.enabled === false){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET:
            if(!nextDeprtTime.isSet
                    || nextDeprtTime.clockHour >= 31
                    || nextDeprtTime.clockMin >= 63
                    || (nextDeprtTime.clockHour === AppPHEVModel.nextDeprtTime.clockHour
                        && nextDeprtTime.clockMin === AppPHEVModel.nextDeprtTime.clockMin
                        && nextDeprtTime.clockFormat12 === AppPHEVModel.nextDeprtTime.clockFormat12
                        && nextDeprtTime.clockAmPm === AppPHEVModel.nextDeprtTime.clockAmPm
                        && nextDeprtTime.repeatDaysFlag === AppPHEVModel.nextDeprtTime.repeatDaysFlag
                        && AppPHEVModel.nextDeprtTime.repeatDaysFlag !== 0
                        && mouseAreaPopup.enabled === false)){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET:
            if(!begOffPeakTime.isSet || !endOffPeakTime.isSet
                    || begOffPeakTime.clockHour === 31 || begOffPeakTime.clockMin >= 63 || endOffPeakTime.clockHour === 31 || endOffPeakTime.clockMin >= 63
                    || (begOffPeakTime.clockHour === AppPHEVModel.begOffPeakTime.clockHour
                        && begOffPeakTime.clockMin === AppPHEVModel.begOffPeakTime.clockMin
                        && begOffPeakTime.clockFormat12 === AppPHEVModel.begOffPeakTime.clockFormat12
                        && begOffPeakTime.clockAmPm === AppPHEVModel.begOffPeakTime.clockAmPm
                        && endOffPeakTime.clockHour === AppPHEVModel.endOffPeakTime.clockHour
                        && endOffPeakTime.clockMin === AppPHEVModel.endOffPeakTime.clockMin
                        && endOffPeakTime.clockFormat12 === AppPHEVModel.endOffPeakTime.clockFormat12
                        && endOffPeakTime.clockAmPm === AppPHEVModel.endOffPeakTime.clockAmPm
                        && AppPHEVModel.currentRadioList === AppPHEVModel.chargingMode
                        && AppPHEVModel.scheChrgState
                        && mouseAreaPopup.enabled === false)){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_FAST:
            if(AppPHEVModel.currentBatChgLvl === AppPHEVModel.batChgLvlFast){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_NORMAL:
            if(AppPHEVModel.currentBatChgLvl === AppPHEVModel.batChgLvlNormal){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_NORMAL_STATION:
            if(AppPHEVModel.currentRadioList === AppPHEVModel.BatChgLvl){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE:
            if(AppPHEVModel.currentRadioList === AppPHEVModel.BatAsstPwrLvl){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_CURR_LOCATION:
            if(AppPHEVModel.currentRadioList === AppPHEVModel.BatChgLvlCurrLoc){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_SETTING_ONLY_LOCATION:
            var tmp = AppPHEVModel.scheLocUsed ? 0 : 1
            if(AppPHEVModel.currentRadioList === tmp){
                return false
            }
            else{
                return true
            }
        case APPENUMS.E_POPUP_V2G_SETTING:
            if(AppPHEVModel.currentRadioList === AppPHEVModel.vcmsV2G ){

                return false

            }else{

                return true
            }

        default:
            console.log("Invalid popup title")
            return false
        }
    }

//    Timer {
//        id: timer
//        interval: 20
//        running: false
//        onTriggered: {
//            rec_parent.startOpenAnimation()
//        }
//    }

    Component.onCompleted:
    {
        //timer.start()
        rec_parent.startOpenAnimation()
    }

    Connections
    {
        target: AppHomeModel
        onCurrentScreenChanged:
        {
            if(AppPHEVModel.popupCtrl !== APPENUMS.E_POPUP_NONE)
            {
                console.log("[3] QHMI_PHEV_PopupScreen.qml reset popup type.")
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SUBSCREEN)
                AppPHEVModel.cancelCurrentAction()
            }
        }
    }
}
