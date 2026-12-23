/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_NumChange.qml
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
import APPENUMS 1.0
import "./ev"

Item {
    id: itemParent
    //    property alias label: label.text
    property alias value: value.text
    property alias type: type.text
    property bool componentEnable: true
    property bool isLarge: false
    property bool numFocus: false
    property bool editMode: false
    property alias btnUpVisible: buttonUp.visible
    property alias btnDownVisible: buttonDown.visible
    property alias btnUpEnable: buttonUp.enabled
    property alias btnDownEnable: buttonDown.enabled
    property bool isAmPmNumChange: false
    property alias _buttonUp: buttonUp
    property alias _buttonDown: buttonDown

    readonly property int _NUMCHANGE_NORMAL: 0
    readonly property int _NUMCHANGE_SMALL: 1
    property int numChangeType: _NUMCHANGE_NORMAL

    width: 162
    height: numChangeType == _NUMCHANGE_SMALL ? 67*2+78 : 291
    signal buttonUpClicked()
    signal buttonDnClicked()
    signal buttonUpPressedAndHold()
    signal buttonDnPressedAndHold()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonReleased()

    function setChildEnableState(_state){
        buttonUp.enabled = _state
        buttonDown.enabled = _state
    }

    QEvButtonBoxExtendnew{
        id: buttonUp
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: numChangeType == _NUMCHANGE_SMALL ? 60:75
        imagePattern: "ev/ev_btn_time_h"+height
        heightTopMultiple: 1.5
//        enabled: value.text == "AM" ? false : true
        onEnabledChanged: {
            if(!buttonUp.enabled) {
                buttonUp.mousePresseLong = false
                buttonUp.mousePressed = false
                timerUp.stop()
            }
        }
        onCanceled: {
            console.log("onCanceled")
            timerUp.stop()
        }
        onReleased: {
             if (buttonUp.enabled) buttonUpClicked()
            timerUp.stop()
        }
        onPressAndHold: {
            if (!isAmPmNumChange && !timerUp.running) timerUp.start()
        }

        Q_ThemeImage{
            themeSource: buttonUp.enabled?defineModel.ico_ev_arrow_up_n:defineModel.ico_ev_arrow_up_d
            anchors.centerIn: parent
        }

        Timer {
            id: timerUp
            interval: 100; running: false; repeat: true
            onTriggered: {
                if (buttonUp.enabled && (buttonUp.mousePressed || buttonUp.mousePresseLong) ) {
                    buttonUpClicked()
                }
            }
        }
    }

    QEvButtonBoxnew{
        id: btnMid
        width: parent.width
        height: numChangeType == _NUMCHANGE_SMALL ? 78:105
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        imagePattern: "ev/ev_bg_box_"+height
        number_image: ""
        enabled: false
        QText {
            id: type
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: numChangeType == _NUMCHANGE_SMALL ? 20:25
            anchors.horizontalCenter: parent.horizontalCenter
            font.pixelSize: 27
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            color: ((btnMid.mousePressed || btnMid.mousePresseLong) && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC) ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_BLACK
            font.family: "HKMC_FONT_R"
        }

        QText {
            id: value
            anchors.verticalCenter: type.text==="" ? parent.verticalCenter:type.verticalCenter
            anchors.verticalCenterOffset: type.text==="" ? 0 : numChangeType == _NUMCHANGE_SMALL ? 36:43
            anchors.horizontalCenter: parent.horizontalCenter
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: numChangeType == _NUMCHANGE_SMALL ? 42 : 48
            color: ((btnMid.mousePressed || btnMid.mousePresseLong) && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC) ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_BLACK
            font.family: "HKMC_FONT_B"
        }
    }
    QEvButtonBoxExtendnew{
        id: buttonDown
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: parent.width
        height: numChangeType == _NUMCHANGE_SMALL ? 60:75
        imagePattern: "ev/ev_btn_time_h"+height
        //mState: numFocus ? _FOCUSED : (itemParent.enabled && value.text != TranslationsModel.STR_SETTING_GENERAL_TIME_PM)? _DISABLE: mState
//        enabled: value.text == "PM" ? false : true
        heightBottomMultiple: 1.5
        onEnabledChanged: {
            if(!buttonDown.enabled) {
                buttonDown.mousePresseLong = false
                buttonDown.mousePressed = false
                timerDown.stop()
            }
        }
        onPressed: if (buttonDown.enabled) itemParent.buttonPressed();
        onReleased: {
            if (buttonDown.enabled) buttonDnClicked()
            timerDown.stop()
        }

        onCanceled: {
            timerDown.stop()
        }
        onPressAndHold: {
            if (!isAmPmNumChange && !timerDown.running) timerDown.start()
        }
        Q_ThemeImage{
            themeSource: buttonDown.enabled?defineModel.ico_ev_arrow_down_n:defineModel.ico_ev_arrow_down_d
            anchors.centerIn: parent
        }

        Timer {
            id: timerDown
            interval: 100; running: false; repeat: true
            onTriggered: {
                if (buttonDown.enabled && (buttonDown.mousePressed || buttonDown.mousePresseLong) ) {
                    buttonDnClicked()
                }
            }
        }
    }
}
