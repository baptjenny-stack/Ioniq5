/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_STSliderBar.qml
 *
 * Decription           : This file contains source code of Clock setting
 *
 * Author               : ManhHT1
 *
 * Created date         : 2015/12/01
 *
 * History
 *
 *  Date(DDMMYYY)   PIC	      Description
 *
 *  20151201      ManhHT1 	first created
 *
############################################################################*/

import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0
import AppHome_Enum         1.0

Item{
    id: root

    property alias value: type.valueptr
    property alias help: guide.text
    property bool isFastCharge: false
    property bool isMouseEnable: false
    property int perNumber

    height: 324
    width: 905

    QEVSlidebarStyleEco3{
        id:type
        anchors.left: parent.left
        anchors.top: parent.top
        valueptr: perNumber/10 - 5
        onSignalSavedata: {
            if (isFastCharge)
            {
                if ((valueptr*10 + 50) !== AppPHEVModel.batChgLvlFast)
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_DC_CHARGER_TARGET_SOC_EV_SETTING)
                    root.isMouseEnable = true
                    AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_FAST, valueptr*10 + 50);
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_FAST
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                }
            }
            else {
                if ((valueptr*10 + 50) !== AppPHEVModel.batChgLvlNormal)
                {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_AC_CHARGER_TARGET_SOC_EV_SETTING)
                    root.isMouseEnable = true
                    AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_NORMAL, valueptr*10 + 50);
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_NORMAL
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                }
            }
        }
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
                if (AppPHEVModel.vcuReady === 0)
                {
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                } else
                {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                }
                type.valueptr = (perNumber - 50)/10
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
            console.log("4 onCurrentActionCompleted: ",result)
            root.isMouseEnable = false
            root.finishCurrentAction()
        }
        onBatChgLvlFastChanged:{
            type.valueptr = (perNumber - 50)/10
        }
        onBatChgLvlNormalChanged:
        {
            type.valueptr = (perNumber - 50)/10
        }
    }

    QText{
     id: guide
     width: 871
     lineHeight: 39
     fontSize: ConstantModel.FONT_SIZE_32
     verticalAlignment: Text.AlignVCenter
     horizontalAlignment: Text.AlignHCenter
     anchors.left: parent.left
     anchors.leftMargin: 17
     anchors.top: parent.top
     anchors.topMargin: ( 148 - contentHeight )/2 + 176
     lineHeightMode: Text.FixedHeight
     wrapMode: Text.WordWrap
    }


    Q_ThemeImage{
        id: co_bg_list_s_line
        anchors.left: parent.left
        anchors.top: parent.bottom
        width: root.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_list_s_line
    }

}
