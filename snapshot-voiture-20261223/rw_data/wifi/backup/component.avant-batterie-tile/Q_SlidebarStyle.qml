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

import QtQuick 2.3
import "common"
import HMIEVENTS 1.0

Item{
    id: rootBar
    width: 966
    height: 143
    readonly property int pointerOffsetX: 100
    readonly property int pointerOffsetY: -36
    readonly property int mouseWidthMax: rootBar.width - offsetSpaceX * 2
    readonly property int pointerOffset: 45 //15*3
    property int maximumValue: 0
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property bool isNegative: true
    property bool supportDrag: true
    property bool itemActived: true
    property bool isSelected: false
    property int value: 0
    property real sliderBarX: 183 + 5
    property bool allowVisibleZero: false
    property bool isOffAvailable: false
    property int offsetSpaceX: 183 + 5
    property int offsetSpaceY: 20
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property string imgSource: ""
    property string imgBg: ""
    property string imgBar: ""
    property int spacingValue: 0
    property bool isLoading: false
    property int withslider: 589
    property int widthOffSet: withslider/(maximumValue - minimumValue)
    signal signalItemSelected()
    signal signalValueChanged(var value)
    signal signalMouseReleased()
    signal signalMouseDraged()
    signal signalMouseCancelDraged()

    QEnlargedButton {
        id: btnSub

        mouseWidthLeftMultiple: 1.5
        mouseWidthRightMultiple: 1.5
        mouseHeightTopMultiple: 1.5
        mouseHeightBottomMultiple: 1.5

        anchors {
            left: parent.left
            bottom: parent.bottom
        }
        enabled: itemActived && (value > (isNegative ? ((-1) * (maximumValue / 2)) : minimumValue))
        usingBeepSound: true
        forceFocus: false
        icons: [defineModel.re_btn_minus_n, defineModel.re_btn_minus_f, defineModel.re_btn_minus_p, defineModel.re_btn_minus_d]
        onPressed: {
            if(enabled)
                signalItemSelected()
        }
        onReleased: {
            if(enabled) {
                decreaseValue(1)
                signalMouseReleased()
            }
            timerSub.stop()
        }
        onPressAndHold: {
            if (!timerSub.running) {
                timerSub.start()
            }
        }
        Timer {
            id: timerSub
            interval: 1000 / (maximumValue - minimumValue); running: false; repeat: true
            onTriggered: {
                if (btnSub.enabled && btnSub.isPressed()) {
                    decreaseValue(1)
                }
            }
        }
    }
    QEnlargedButton {
        id: btnAdd

        mouseWidthLeftMultiple: 1.5
        mouseWidthRightMultiple: 1.5
        mouseHeightTopMultiple: 1.5
        mouseHeightBottomMultiple: 1.5

        anchors {
            right: parent.right
            bottom: parent.bottom
        }
        usingBeepSound: true
        enabled: itemActived && (value < (isNegative ? maximumValue / 2 : maximumValue))
        forceFocus: false
        icons: [defineModel.re_btn_plus_n, defineModel.re_btn_plus_n, defineModel.re_btn_plus_p, defineModel.re_btn_plus_d]
        onPressed: {
            if(enabled)
                signalItemSelected()
        }
        onReleased: {
            if(enabled) {
                increaseValue(1)
                signalMouseReleased()
            }
            timerAdd.stop()
        }
        onPressAndHold: {
            if (!timerAdd.running) {
                timerAdd.start()
            }
        }
        Timer {
            id: timerAdd
            interval: 1000 / (maximumValue - minimumValue); running: false; repeat: true
            onTriggered: {
                if (btnAdd.enabled && btnAdd.isPressed()) {
                    increaseValue(1)
                }
            }
        }
    }
    Q_ThemeImage {
        id: bg_slider_bar
        x: sliderBarX
        anchors.verticalCenter: btnAdd.verticalCenter
        themeSource: imgBg
        width: withslider
        height: 15
    }

    Item {
        id: barL
        visible: isNegative && itemActived
        x: (isNegative ? (value + maximumValue / 2) * (bg_slider_bar.width / 2) / (numOfStep / 2) : 0) + offsetSpaceX - 10
        y: 101
        Q_ThemeImage {
            property int _level: isNegative? Math.ceil(((value + maximumValue/2 < numOfStep/2) ? (bg_slider_bar.width/2 - (isNegative ? (value + maximumValue/2)*(bg_slider_bar.width/2)/(numOfStep/2) : 0) ) : 0)/(mouseWidthMax/numOfStep))
                                           : Math.ceil((value * bg_slider_bar.width / numOfStep)/(mouseWidthMax/numOfStep))
            themeSource: imgBar
            width: _level * sourceSize.width
            height: sourceSize.height
        }
    }
    Item {
        id: barR
        x: (isNegative ? bg_slider_bar.width / 2 : 0) + offsetSpaceX
        y: 101
        Q_ThemeImage {
            themeSource: imgBar
            width: widthOffSet*(value - 1)
            height: 15
        }
    }
    Q_ThemeImage {
        id: ptr
        y: 78
        x: (value - 1)*widthOffSet + offsetSpaceX - 55
        themeSource: defineModel.re_btn_bar_n
    }

    Q_ThemeImage {
        id: vol_bubble
        anchors.bottom: ptr.top
        anchors.bottomMargin: -5
        x: ptr.x
        themeSource: defineModel.re_etc_bar_bubble
        function getPtrX() {
            var result = pointerOffsetX
            if (isNegative) {
                result += (value + maximumValue / 2) * (bg_slider_bar.width / numOfStep)
            }
            else {
                result += (value - minimumValue) * (bg_slider_bar.width / numOfStep)
            }

            return result
        }
        visible: mousePTR.pressed
    }
    QText {
        id: labelStr
        x: ptr.x
        anchors.centerIn: ptr
        width: ptr.width
        height: ptr.height - 12
        visible: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment:   Text.AlignVCenter
        text: isNegative ?((value > 0 ? "+" + value : (isOffAvailable ? TEXT.OFF : value))) : (isOffAvailable && value == 0 ? TEXT.OFF : value)
        font.pixelSize: 33
        color: "#000000"
        textBold: true
    }
    QText {
        id: labelStr2
        x: ptr.x
        anchors.centerIn: vol_bubble
        width: ptr.width
        height: ptr.height - 12
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment:   Text.AlignVCenter
        text: isNegative ?(value > 0 ? "+" + value : value) : value
        font.pixelSize: 33
        color: "#ffffff"
        visible: mousePTR.pressed
    }
    Item {
        id: rectang
        width: bg_slider_bar.width
        height: 40
        anchors.verticalCenter: btnAdd.verticalCenter
        x: sliderBarX
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            enabled: true
            onPressed: {
                signalItemSelected()
            }
            onReleased: {
                updateValue(mouse.x)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                signalMouseReleased()
            }
            onExited: {
                signalMouseReleased()
            }
        }
    }
    QEnlargedMouseArea {
        id: mousePTR

        customParent: ptr

        widthLeftMultiple: pressed ? 1.0 : 1.5
        widthRightMultiple: pressed ? 1.0 : 1.5
        heightTopMultiple: pressed ? 1.0 : 1.7
        heightBottomMultiple: pressed ? 1.0 : 1.7

        onPressed: {
            customParent = rectang
        }

        onReleased: {
            signalMouseReleased()
            customParent = ptr
        }

        onPositionChanged: {
            updateValue(mouse.x)
        }
    }
    function updateValue(mouseX) {
        //var step = mouseWidthMax/numOfStep
        //var temp = Math.round(mouseX/step)
        var temp = Math.round(mouseX/widthOffSet)

        if (isNegative) {
            if (mouseX < 0 || mouseX > mouseWidthMax) {
                return
            }
            setValue(temp - maximumValue/2)
        }
        else {
            var outputValue = (temp >= maximumValue) ? maximumValue : ((temp + 1) <= minimumValue) ? minimumValue : (temp + 1)
            setValue(outputValue)
        }
    }
    function setValue(val)
    {
        if (val !== value)
        {
            signalValueChanged(val);
        }
    }
    function increaseValue(step) {
        var result
        if (isNegative) {
            result = (value + step) > maximumValue/2? maximumValue/2 : (value + step)
            setValue(result)
        }
        else {
            result = (value + step) > maximumValue ? maximumValue : (value + step)

            if (value + step <= maximumValue) {
                setValue(result)
            }
        }
        //signalValueChanged(result)
    }
    function decreaseValue(step) {
        var result
        if (isNegative) {
            result = (value - step) < -maximumValue/2? -maximumValue/2 : (value - step)
            setValue(result)
        }
        else {
            result = (value - step) < minimumValue ? minimumValue : (value - step)

            if (value - step >= minimumValue) {
                setValue(result)
            }
        }
        //signalValueChanged(result)

    }
    function canceled()
    {
        /*if (dragging)*/ mouseArea.canceled()
    }
    function getPtrX() {
        var result = pointerOffsetX
        if (isNegative) {
            result += (value + maximumValue / 2) * (bg_slider_bar.width / numOfStep)
        }
        else {
            result += (value - minimumValue) * (bg_slider_bar.width / numOfStep)
        }

        return result
    }
}
