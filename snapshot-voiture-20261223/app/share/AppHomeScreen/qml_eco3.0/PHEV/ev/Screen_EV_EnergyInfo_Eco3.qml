import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import AppClimateEnum       1.0

import "../components/common"
import "../components/common/ev"


QRootScreen{
    id: root
    y: ConstantModel.MENU_BAR_HEIGHT

    property bool isUseWideScreenProperty: true
    property bool isWideScreen: root.isUseWideScreenProperty ? (AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH) : false
    property bool isCharging: AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
    property bool isV2Lworking: AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 9
    property bool isV2LReady:   AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 4
    property bool isV2GDischarging: AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 11 && (AppPHEVModel.vcmsAlarmSubcode === 1 ||AppPHEVModel.vcmsAlarmSubcode === 2 || AppPHEVModel.vcmsAlarmSubcode === 3 || AppPHEVModel.vcmsAlarmSubcode === 4)
    property bool checkMouseArea: dc_charg_notcharging.isMouseEnable || ac_charg_notcharging.isMouseEnable || charging_v2G_mode.isMouseEnable
    property bool isDisplayV2XInfo: AppPHEVModel.V2XDisOpFlag === 1

    //screenIco: defineModel.ico_ev_title_info
    function getBottomTxt()
    {
        if(isCharging){
            return TranslationsModel.STR_EV_CHARGING
        }
        else if(isV2GDischarging){
            return TranslationsModel.STR_EV_ECO_TRANSFERRING_V2G
        }
        else if(isV2Lworking){
            return TranslationsModel.STR_EV_ECO_TRANSFERRING_V2L
        }
        else if(isV2LReady){
            return TranslationsModel.STR_EV_ECO_V2L_READY
        }
        else{
            return TranslationsModel.STR_EV_ECO_CHARGING_TIME_WARNING
        }
    }

    Item{
       id: contentArea
       anchors.fill: parent

       Item{
           id: power_in_use_V2L_V2X
           visible: isV2LReady || isV2Lworking || isV2GDischarging
           anchors.left: parent.left
           anchors.leftMargin: 22
           anchors.top: parent.top
           anchors.topMargin: 144
           Q_ThemeImage{
               id: ev_ic_discharge_v2l
               themeSource: defineModel.ev_ic_discharge_02
               width: sourceSize.width
               height: sourceSize.height
               anchors.left: parent.left
               anchors.top: parent.top
           }
           QText{
               id:percen_v2l
               text: (AppPHEVModel.powerInUseV2L === -1.0) ? "---" : (AppPHEVModel.powerInUseV2L).toFixed(1)
               anchors.verticalCenter: ev_ic_discharge_v2l.top
               anchors.verticalCenterOffset: 30
               anchors.left: ev_ic_discharge_v2l.left
               anchors.leftMargin: 66
               fontSize: 30
           }
           QText{
               id:percen_v2l_unit
               visible: AppPHEVModel.powerInUseV2L !== -1.0
               text: " " + TranslationsModel.STR_EV_KW
               anchors.verticalCenter: percen_v2l.verticalCenter
               anchors.left: percen_v2l.right
               fontSize: 30
           }
       }

       QEVEnergyInfoBarPerEco3{
           id: dc_charg_notcharging
           visible: !(isCharging || isV2GDischarging || isV2Lworking || isV2LReady)
           _isUseWideScreenProperty: root.isUseWideScreenProperty
           perNumber: AppPHEVModel.batChgLvlFast
           distanceNumber: AppPHEVModel.dte_QcChg
           labelSoure: TranslationsModel.STR_EV_FAST
           isFastCharge: true
           timeProperty1.text: ((AppPHEVModel.batChgLvlFast > AppPHEVModel.display_Batlevel) && (AppPHEVModel.fastChgRemTime !== 0xFFFF)) ? getRealChgRemTimeLabel(AppPHEVModel.fastChgRemTime) : ""
           timeProperty2.text: AppPHEVModel.batChgLvlFast > AppPHEVModel.display_Batlevel ? getRealChgRemTimeLabel(AppPHEVModel.fastChgRemTimeCustom) : ""
           lableProperty1.visible: (AppPHEVModel.batChgLvlFast > AppPHEVModel.display_Batlevel) && (AppPHEVModel.fastChgRemTime !== 0xFFFF)
           lableProperty2.visible: AppPHEVModel.batChgLvlFast > AppPHEVModel.display_Batlevel
           lableProperty1.text: TranslationsModel.STR_EV_ECO_HIGH_POWER_CHARGING
           lableProperty2.text: TranslationsModel.STR_EV_ECO_FAST_CHARGING

           anchors{
               top: parent.top
               topMargin: 138
               left: parent.left
               leftMargin: isWideScreen ? 24 : 45
           }
       }
       QEVEnergyInfoBarPerEco3{
           id: ac_charg_notcharging
           visible: !(isCharging || isV2GDischarging || isV2Lworking || isV2LReady)
           _isUseWideScreenProperty: root.isUseWideScreenProperty
           perNumber: AppPHEVModel.batChgLvlNormal
           distanceNumber: AppPHEVModel.dte_ScChg
           labelSoure: TranslationsModel.STR_EV_NORMAL
           timeProperty1.text: AppPHEVModel.batChgLvlNormal > AppPHEVModel.display_Batlevel ? getRealChgRemTimeLabel(AppPHEVModel.stdChgRemTime) : ""
           timeProperty2.text: AppPHEVModel.batChgLvlNormal > AppPHEVModel.display_Batlevel ? getRealChgRemTimeLabel(AppPHEVModel.portChgRemTime) : ""
           lableProperty1.visible: AppPHEVModel.batChgLvlNormal > AppPHEVModel.display_Batlevel
           lableProperty2.visible: AppPHEVModel.batChgLvlNormal > AppPHEVModel.display_Batlevel
           anchors{
               top: dc_charg_notcharging.bottom
               topMargin: 4
               left: dc_charg_notcharging.left
           }

       }

       QEVEnergyInfoBarPerEco3{
           id:charging
           visible: isCharging
           _isUseWideScreenProperty: root.isUseWideScreenProperty
           perNumber: (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts) ? AppPHEVModel.batChgLvlFast : AppPHEVModel.batChgLvlNormal
           distanceNumber: AppPHEVModel.fastChgSts ? AppPHEVModel.dte_QcChg : AppPHEVModel.dte_ScChg
           labelSoure: (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts) ? TranslationsModel.STR_EV_FAST : TranslationsModel.STR_EV_NORMAL
           isFastCharge: (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts)
           timeProperty1.text:(AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts) ? ((AppPHEVModel.batChgLvlFast   > AppPHEVModel.display_Batlevel) ? getRealChgRemTimeLabel(AppPHEVModel.realScChgRemTime) : "")
                                                                                   : ((AppPHEVModel.batChgLvlNormal > AppPHEVModel.display_Batlevel) ? getRealChgRemTimeLabel(AppPHEVModel.realScChgRemTime) : "")
           ischarging: true
           isV2G: false
           anchors{
               top: parent.top
               topMargin: 213
               left: parent.left
               leftMargin: 60
           }
       }

       QEVEnergyInfoVehicle2BarPerEco3{
           id:charging_v2G_mode
           visible: isV2GDischarging || isV2LReady || isV2Lworking
           useWideScreenProperty: root.isUseWideScreenProperty
           perNumber: (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts) ? AppPHEVModel.batChgLvlFast : AppPHEVModel.batChgLvlNormal
           distanceNumber: AppPHEVModel.fastChgSts ? AppPHEVModel.dte_QcChg : AppPHEVModel.dte_ScChg
           v2GDteValue: AppPHEVModel.DteV2G
           isDisplayDTE: isDisplayV2XInfo
           isFastCharge: (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts)
           charging: true
           anchors{
               top: parent.top
               topMargin: 213
               left: parent.left
               leftMargin: 60
           }
       }

       QText{
           id: idBottomTxt
           anchors.left: parent.left
           anchors.leftMargin: isWideScreen ? 45 : (dc_charg_notcharging.visible ? 49 : 60)
           anchors.verticalCenter: parent.top
           anchors.verticalCenterOffset: isV2GDischarging || isV2LReady || isV2Lworking || isCharging ? 508 : 554
           height: isV2GDischarging || isCharging ? 57
                                                  : isV2LReady || isV2Lworking ? 45
                                                                               : contentHeight
           width: isWideScreen ? 1455 : 1182
           fontSize: ConstantModel.FONT_SIZE_36
           horizontalAlignment: Text.AlignHCenter
           lineHeight: isV2GDischarging || isV2LReady || isV2Lworking || isCharging ? 36 : 42
           text: getBottomTxt()
       }

       Item{
           id: v2GChargingEstTime
           anchors.top: idBottomTxt.bottom
           anchors.topMargin: 15
           anchors.horizontalCenter: idBottomTxt.horizontalCenter
           height: 45
           width: time_remain_text.width + time_remain_value.width + 24
           visible: (isV2LReady || isV2Lworking) && isDisplayV2XInfo

           QText{
               id: time_remain_text
               anchors.left: parent.left
               anchors.verticalCenter: parent.verticalCenter
               fontSize: 30
               lineHeight: 36
               text: TranslationsModel.STR_EV_TIME_REMAINING
               maximumLineCount: 1
               width: contentWidth
           }

           QText{
               id: time_remain_value
               anchors.left: time_remain_text.right
               anchors.leftMargin: 24
               anchors.verticalCenter: parent.verticalCenter
               fontSize: 36
               lineHeight: 36
               text: getRealChgRemTimeLabel(AppPHEVModel.V2LDischargeTime)
               maximumLineCount: 1
               onTextChanged: {
                   width: contentWidth
                   height: contentHeight
               }
           }
       }

    }

    MouseArea{
        anchors.fill: parent
        enabled: root.checkMouseArea
    }
    function getRealChgRemTimeLabelFull(time){
        var percent = (AppPHEVModel.fastChgSts && !AppPHEVModel.stdChgSts) ? (AppPHEVModel.batChgLvlFast === -1 ? "---" : AppPHEVModel.batChgLvlFast) : (AppPHEVModel.batChgLvlNormal === -1 ? "---" : AppPHEVModel.batChgLvlNormal)
        if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
        {
            if( time === 0) {
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg("--").arg("--").replace("$s", "%").replace("$s", "").replace("$s", "")
            }
            if( time < 60 ){
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_M.arg(percent).arg(time).replace("$s", "%").replace("$s", "")

            }
            if( 0 === time % 60 ){
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg(Math.floor(time/60)).arg("").replace("$s", "%").replace("$s", "").replace("$s ", "").replace(TranslationsModel.STR_EV_MIN, "").replace("$s", "")
            }
            return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg(Math.floor(time/60)).arg(time%60).replace("$s", "%").replace("$s", "").replace("$s", "")
        }
        else
        {
            if( time === 0) {
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg("-- h -- m").replace("$s", "%").replace("$s", "")
            }
            if( time === 1 ){
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_M.arg(percent).arg(time).replace("$s", "%").replace("$s", "")
            }
            if( time < 60 ){
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg(time + " mins").replace("$s", "%").replace("$s", "")
            }
            return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg(Math.floor(time/60) + " h " + (time%60)).replace("$s", "%").replace("$s", " m")
        }
    }

    function getRealChgRemTimeLabel(time){
        if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
        {
            if (time === 0)
            {
                return TranslationsModel.STR_EV_HH_MM.replace("[HH]", "--").replace("[MM]", "--")
            }
            if( time < 60 ){
                return time + " " + TranslationsModel.STR_EV_MIN
            }
            if( 0 === time % 60 ){
                return TranslationsModel.STR_EV_HH_MM.replace("[HH]", Math.floor(time/60)).replace(" [MM] ", "").replace(TranslationsModel.STR_EV_MIN, "").replace("[MM]", "")
            }
            return TranslationsModel.STR_EV_HH_MM.replace("[HH]", Math.floor(time/60)).replace("[MM]", time%60)
        }
        else
        {
            if (time === 0)
            {
                return "-- h -- m"
            }
            if (time <= 1)
            {
                return time + " min"
            }
            if( time < 60 ){
                return time + " min"
            }
            return Math.floor(time/60)+ " h " +  + time%60 + " m"
        }
    }
    Connections {
        target: AppPHEVModel
        onFastChgRemTimeChanged: {
            console.log("[3]onFastChgRemTimeChanged: " + AppPHEVModel.fastChgRemTime)
        }
        onStdChgRemTimeChanged: {
            console.log("[3]onStdChgRemTimeChanged: " + AppPHEVModel.stdChgRemTime)
        }
        onPortChgRemTimeChanged:{
            console.log("[3]onPortChgRemTimeChanged: " + AppPHEVModel.portChgRemTime)
        }

        onCurrentActionCompleted:{
            console.log("5 onCurrentActionCompleted: ",result)
            mouseAreaPopup.enabled = false
            root.finishCurrentAction()
        }
    }

    MouseArea{
        id: mouseAreaPopup
        enabled: false
        anchors.fill: parent
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
        case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
            }
            break
        default:
            break
        }
    }

    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        console.log("ev_energyInfo_main onCompleted!")
//        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
//                                        {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
//                                        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL, isItemSelect: false, isEnabled: true},
//                                        {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
//                                     ]})
    }
}
