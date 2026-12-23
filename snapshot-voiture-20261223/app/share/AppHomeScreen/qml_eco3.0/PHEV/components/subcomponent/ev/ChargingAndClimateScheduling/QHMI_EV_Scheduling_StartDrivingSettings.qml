import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../common"
import "../../../common/ev"

QSubScreenCenter{
    id: root
    property bool checkMouseArea: false
    y: ConstantModel.MENU_BAR_HEIGHT
    screenTitle: TranslationsModel.STR_EV_NEXT_DEPARTURE
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property string weekNormalColor: checkDayGui ? "#b9b9bc" : "#6a6a6a"
    property string weekSelectedColor: HomeThemeHelper.ecoSecondTextEVColor

    // ****************************function defines************************************************

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         anchors.left: parent.left
         anchors.top: parent.top
         anchors.topMargin: 90
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
     }

    Item{
       id: contentArea
       anchors.fill: parent

        ListView{
            id: idSettingsList
            y: 90
            anchors.left: parent.left
            width: 1280
            height: parent.height
            model: AppPHEVModel.nextDeprtTimeList
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item{
                id: idItem
                width: parent.width
                height: 162
                property bool isSelected: index == 0 ? AppPHEVModel.selectedNextDprtId1 : AppPHEVModel.selectedNextDprtId2
                property int dayFlags: modelData.repeatDaysFlag
                function getString(){
                    switch(index){
                    case 0 :
                        return TranslationsModel.STR_EV_1_START_DRIVING
                    case 1 :
                        return TranslationsModel.STR_EV_2_START_DRIVING
                    }
                }

                QEVChargeHorizontalListButton {
                    id: idBtnBIG
                    anchors.fill: parent
                    isLongbutton: true
                    usingBeepSound: false
                    QEvButtonBoxExtendnew{
                        id: idTonggleBtn
                        anchors.left: parent.left
                        anchors.leftMargin: 48
                        btnHeight: 99
                        btnWidth: 465
                        anchors.verticalCenter: parent.verticalCenter
                        imagePattern: "ev/ev_btn_bg_h"+height
                        enabled: modelData.isSet && modelData.repeatDaysFlag !== 0 && modelData.clockHour !== 31 && modelData.clockMin < 63

                        widthLeftMultiple: 1.1
                        widthRightMultiple: 1.1
                        heightBottomMultiple: 1.4//max
                        heightTopMultiple: 1.4//max

                        Q_ThemeImage{
                            id: idIco
                            anchors.left: parent.left
                            anchors.leftMargin: 23
                            themeSource:ConstantModel.IMAGE_PROVIDER +  "general/co_btn_check_" + (isSelected && (modelData.isSet && modelData.repeatDaysFlag !== 0 && modelData.clockHour !== 31 && modelData.clockMin < 63)? "on":"off") +  (idTonggleBtn.enabled ? (idTonggleBtn.mousePressed || idTonggleBtn.mousePressed ? "_p.png" : "_n.png") : "_d.png")
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        QText{
                            id: order_next_depart
                            anchors.left:idIco.right
                            anchors.leftMargin: 24
                            anchors.verticalCenter: parent.verticalCenter
                            width: 335
                            text: ""
                            font.pixelSize: ConstantModel.FONT_SIZE_36
                            horizontalAlignment: Text.AlignLeft
                            color:HomeThemeHelper.firstTextPHEVColor
                            opacity: idTonggleBtn.enabled ? 1 :(checkDayGui? 0.2 : 0.1)
                            onTextChanged:
                                  {
                                      order_next_depart.lineHeight = 36
                                      order_next_depart.font.pixelSize = 36
                                      if(order_next_depart.lineCount > 1){
                                          order_next_depart.lineHeight = 34
                                          order_next_depart.font.pixelSize = 34
                                      }
                                  }
                            Component.onCompleted:
                              {
                                  order_next_depart.text = Qt.binding(function(){return idItem.getString ()})
                              }
                        }
//                        QEv_IconAnimationLoading{
//                            id: loadingIcon
//                            anchors{
//                                horizontalCenter: idIco.horizontalCenter
//                                verticalCenter: idIco.verticalCenter
//                            }
//                            visible: false
//                        }

                        onReleased: {
                            // Check Vcu ready
                            if (AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0 ) {
                                //AppPHEVModel.isBackToValidScreen = true
                                // show Error Popup
                                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                return
                            }

//                            loadingIcon.visible = true
//                            idIco.opacity = 0
                            root.checkMouseArea = true
                            if(0 == index)
                            {
                                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_START_DRV1_ENABLE, !AppPHEVModel.selectedNextDprtId1);
                            }else
                            {
                                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_START_DRV2_ENABLE, !AppPHEVModel.selectedNextDprtId2);
                            }
                            AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
                            AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NONE
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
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
                                       QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                                   }
                                   break
                               case APPENUMS.E_USER_ACTION_RESET_DRIVING_HISTORY:
                                   if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                                       QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_DELETED)
                                   }
                                   break;

                               default:
                                   break
                            }
                        }

                        Connections{
                            target: AppPHEVModel
                            onCurrentActionCompleted:{
                                console.log("3 onCurrentActionCompleted: ",result)
//                                loadingIcon.visible = false
                                idIco.opacity = 1
                                idTonggleBtn.finishCurrentAction()
                                root.checkMouseArea = false
                            }
                        }
                    }

                    QText{
                        id: idScheTime
                        anchors.left: parent.left
                        anchors.leftMargin: 549
                        width: 616
                        wrapMode: Text.WordWrap
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset:  lineCount === 1 ? -24 : - (5 + 39 * (lineCount-1)/2)
                        lineHeight: 39
                        lineHeightMode: Text.FixedHeight
                        text: modelData.clockString
                        fontSize: ConstantModel.FONT_SIZE_36
                        color: HomeThemeHelper.firstTextPHEVColor
                        visible: !dptNotSetTxt.visible
                    }

                    QText {
                        id: dptNotSetTxt
                        anchors.left: parent.left
                        anchors.leftMargin: 549
                        width: 616
                        wrapMode: Text.WordWrap
                        anchors.verticalCenter: parent.verticalCenter
                        lineHeight: 39
                        lineHeightMode: Text.FixedHeight
                        text: TranslationsModel.STR_EV_START_DRIVING_NOT_SET
                        fontSize: ConstantModel.FONT_SIZE_36
                        color: HomeThemeHelper.firstTextPHEVColor
                        visible: modelData.isSet === false || modelData.repeatDaysFlag === 0 || modelData.clockHour === 31 || modelData.clockMin >= 63
                    }

                    ListModel{
                        id: dateLst
                        Component.onCompleted: {
                            dateLst.clear()
                            var dates = [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
                            for(var j=0;j<dates.length;j++){
                                append({"date":dates[j]})
                            }
                        }
                    }
                    Row{
                        id: rowWeek
                        anchors.left: parent.left
                        anchors.leftMargin: 549
                        visible: !dptNotSetTxt.visible
                        spacing: 20
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: idScheTime.lineCount === 1 ? 29 : 43
                        Repeater{
                            model: dateLst
                            QText{
                                text: date
                                font.pixelSize: ConstantModel.FONT_SIZE_33
                                color: (index == 0) ? (dayFlags & APPENUMS.E_DAY_SUN) != 0 ? weekSelectedColor : weekNormalColor
                                                    : (dayFlags & (1 << (index - 1))) != 0 ? weekSelectedColor : weekNormalColor
                            }
                        }
                    }
                    Connections{
                        target: AppPHEVModel
                        onCurLanguageChanged:{
                            dateLst.clear()
                            var dates = [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
                            for(var j=0;j<dates.length;j++){
                                dateLst.append({"date":dates[j]})
                            }
                        }
                    }


                    QButtonExtend{
                        id: idBtnWheelSetting
                        icons: [defineModel.ev_btn_setting_n,defineModel.ev_btn_setting_f,defineModel.ev_btn_setting_p,defineModel.ev_btn_setting_d]
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        onReleased: {

                            if( AppPHEVModel.vcuReady === 0 && AppPHEVModel.HcuRdy === 0){
                                // show Error Popup
                                AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                return
                            }else{

                                AppPHEVModel.nextDeprtTimeIndex = index
                                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SCHEDULING_STARTDRIVING_SET
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SUBSCREEN)
                            }
                        }
                    }

                }
            }
            orientation: ListView.Vertical
        }

        QContainRightGuideText{
            id: guideText
            visible: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
            label: TranslationsModel.STR_EV_SET_START_DRIVING_HELP
        }
    }

    MouseArea{
        anchors.fill: parent
        enabled: root.checkMouseArea
    }

    Connections
    {
        target: AppPHEVModel
        onNextDeprtTimeChanged:
        {
            idSettingsList.model = null
            idSettingsList.model = AppPHEVModel.nextDeprtTimeList
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        if (!AppPHEVModel.isUserActionTimerActive())
        {
            AppPHEVModel.clearTempSettings()
        }
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppHomeModel.naviSupport ? [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_CHARGING_STATIONS      , label: TranslationsModel.STR_HOME_CHARGING_STATION_AU     , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]
                                                                                         : [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]})
        console.log("QHMI_EV_Scheduling_StartDrivingSettings.qml onCompleted!")
    }
}
