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

Item{
    id: rootBar
    property int maximumValue: 0
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property int offsetValue: 5
    property bool isNegative: false
    property bool supportDrag: true
    property bool itemActived: true
    property bool isSelected: false
    property int value: 0
    property real sliderBarX: 183//126 + 57
    property bool allowVisibleZero: false

    signal signalItemSelected()
    signal signalValueChanged(var value)


    readonly property int pointerOffsetX: 100
    readonly property int pointerOffsetY: -36
    readonly property int mouseWidthMax: rootBar.width - offsetSpaceX * 2
    readonly property int pointerOffset: 15*3
    property int offsetSpaceX: 183//126 + 57
    property int offsetSpaceY: 20
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property string imgSource: ""

    property string imgBg: ""
    property string imgBar: ""
    property bool isOnlyPress: false
    property int distanceX: 0

    width: 966
    height:69
    function updateValue(mouseX) {
        var step = mouseWidthMax/numOfStep
        var temp = Math.round(mouseX/step)

        if (isNegative) {
            if (mouseX < 0 || mouseX > mouseWidthMax) {
                return
            }
            setValue(temp - maximumValue/2)
            signalValueChanged(temp - maximumValue/2)
        }
        else {
            var outputValue = (temp >= maximumValue) ? maximumValue : (temp <= minimumValue) ? minimumValue : temp
            setValue(outputValue)
            signalValueChanged(outputValue + minimumValue)
        }
    }

    function setValue(val)
    {
        if (val != value)
        {
            //signalValueChanged(val);
        }
    }
    function extendMouseArea()
    {
        mousePTR.height = 1.7*ptr.sourceSize.height
        mousePTR.anchors.left= ptr.left
        mousePTR.anchors.top= ptr.top
        mousePTR.anchors.topMargin= -0.35*ptr.sourceSize.height
        if (value === 0 || value ===5)
            mousePTR.width = 1.25*ptr.sourceSize.width
        else
            mousePTR.width = 1.5* ptr.sourceSize.width

        if (value === 0)
            mousePTR.anchors.leftMargin = 0
        else
            mousePTR.anchors.leftMargin = -0.25*ptr.sourceSize.width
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
        signalValueChanged(result)
        extendMouseArea()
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
        signalValueChanged(result)
        extendMouseArea()
    }

    function canceled()
    {
        if (dragging) mouseArea.canceled()
    }

    function getPtrX() {
        var result = 0
        if (isNegative) {
            result += (value + maximumValue / 2) * (bg_slider_bar.width / numOfStep)
        }
        else {
            result += (value - minimumValue) * (bg_slider_bar.width / numOfStep)
        }

        return result
    }

    QButtonExtend {
        id: btnSub
        widthLeftMultiple: 1.5
        widthRightMultiple: value === 0 ? 1:1.5
        heightBottomMultiple: 1.5
        heightTopMultiple: 1.5
        anchors {
            verticalCenter: parent.verticalCenter
            left: parent.left
        }
        enabled: itemActived /*&& value > (minimumValue + 1)*/
        mouseEnable: itemActived && value > (minimumValue + 1)
        usingBeepSound: false
        forceFocus: false
        icons: [defineModel.ev_btn_zoomout_n, defineModel.ev_btn_zoomout_f, defineModel.ev_btn_zoomout_p, defineModel.ev_btn_zoomout_d]

        onEnabledChanged: {
            if (!btnSub.enabled)
                timerSub.stop()
        }

        onPressed: {
            if(btnSub.enabled) signalItemSelected()
        }
        onCanceled: {
            timerSub.stop()
        }

        onReleased: {
            if(btnSub.enabled) decreaseValue(1)
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
            timerSub.stop()
        }

        onPressAndHold: {
            if (!timerSub.running) {
                timerSub.start()
            }
        }

        Timer {
            id: timerSub
            interval: 1000/(maximumValue - minimumValue); running: false; repeat: true
            onTriggered: {
                if (btnSub.enabled && btnSub.isPressed()) {
                    decreaseValue(1)
                }
            }
        }
    }

    QButtonExtend {
        id: btnAdd
        widthLeftMultiple: value === 5 ? 1 : 1.5
        widthRightMultiple: 1.5
        heightBottomMultiple: 1.5
        heightTopMultiple: 1.5
        anchors {
            verticalCenter: parent.verticalCenter
            right: parent.right
        }

        usingBeepSound: false
        enabled: itemActived /*&& value < maximumValue*/
        mouseEnable: itemActived && value < maximumValue
        forceFocus: false
        icons: [defineModel.ev_btn_zoomin_n, defineModel.ev_btn_zoomin_f, defineModel.ev_btn_zoomin_p, defineModel.ev_btn_zoomin_d]

        onEnabledChanged: {
            if (!btnAdd.enabled)
                timerAdd.stop()
        }

        onPressed: {
            if(btnAdd.enabled) signalItemSelected()
        }
        onCanceled: {
            timerAdd.stop()
        }

        onReleased: {
            if(btnAdd.enabled)
                increaseValue(1)
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
            timerAdd.stop()
        }

        onPressAndHold: {
            if (!timerAdd.running) {
                timerAdd.start()
            }
        }

        Timer {
            id: timerAdd
            interval: 1000/(maximumValue - minimumValue); running: false; repeat: true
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
        anchors.verticalCenter: parent.verticalCenter
        themeSource: imgBg
        fillMode: Image.TileHorizontally
        width: 600
        height: sourceSize.height
    }

    Rectangle {
        id: barL
        color: "transparent"
        visible: isNegative && itemActived
        x: (isNegative ? (value + maximumValue/2)*(bg_slider_bar.width/2)/(numOfStep/2) : 0) + offsetSpaceX
        y: bg_slider_bar.y
        Row{
            Repeater{
                id: left_repeat2
                model: isNegative? Math.ceil(((value + maximumValue/2 < numOfStep/2) ? (bg_slider_bar.width/2 - (isNegative ? (value + maximumValue/2)*(bg_slider_bar.width/2)/(numOfStep/2) : 0) ) : 0)/(mouseWidthMax/numOfStep))
                                 : Math.ceil((value * bg_slider_bar.width / numOfStep)/(mouseWidthMax/numOfStep))
                Q_ThemeImage{
                    themeSource: imgBar
                    fillMode: Image.TileHorizontally
                    width: sourceSize.width
                    height: sourceSize.height
                }
            }
        }
    }

    Rectangle {
        id: barR
        color: "transparent"
        x: (isNegative ? bg_slider_bar.width / 2 : 0) + offsetSpaceX
        y: bg_slider_bar.y
        Row{
            Repeater{
                id: right_repeat
                width: (value + maximumValue/2 > numOfStep/2) ? (value + maximumValue/2 - numOfStep/2)*(bg_slider_bar.width/2)/(numOfStep/2) : 0
                model: (value + maximumValue/2 > numOfStep/2) ? Math.ceil((value + maximumValue/2 - numOfStep/2)*(bg_slider_bar.width/2)/(numOfStep/2)/(mouseWidthMax/numOfStep))
                                                              : 0
                Q_ThemeImage{
                    themeSource: imgBar
                    fillMode: Image.TileHorizontally
                    width: sourceSize.width
                    height: sourceSize.height
                }
            }
        }
    }

    Q_ThemeImage {
        id: ptr
        anchors.verticalCenter: parent.verticalCenter
        visible: true
        x: getPtrX() + offsetSpaceX - 55
        themeSource: /*!rootBar.dragging ? defineModel.ev_btn_bar_n : defineModel.ev_btn_bar_p*/ defineModel.ev_btn_bar_n
    }
    Q_ThemeImage {
        id: vol_bubble
        anchors.bottom: ptr.top
        anchors.bottomMargin: -5
        x: getPtrX() + offsetSpaceX - 55
        themeSource: defineModel.ev_etc_bar_bubble
        function getPtrX() {
            var result = 0
            if (isNegative) {
                result += (value + maximumValue / 2) * (bg_slider_bar.width / numOfStep)
            }
            else {
                result += (value - minimumValue) * (bg_slider_bar.width / numOfStep)
            }

            return result
        }
        visible: mousePTR.pressed && rootBar.dragging
    }


    // label
    QText{
        id: labelStr
        x: ptr.x
        anchors.centerIn: ptr
        width: ptr.width
        height: ptr.height - 18
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment:   Text.AlignVCenter
        text: (value+offsetValue)/(maximumValue+offsetValue)*100+"%"
        font.family: "HKMC_FONT_B"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: /*(mousePTR.pressed && rootBar.dragging && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC)? ConstantModel.GENERAL_COLOR_WHITE :*/ ConstantModel.GENERAL_COLOR_BLACK
    }
    QText{
        id: labelStr2
        x: ptr.x
        anchors.horizontalCenter: vol_bubble.horizontalCenter
        anchors.verticalCenter: vol_bubble.top
        anchors.verticalCenterOffset: 29
        width: ptr.width
        height: ptr.height - 18
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment:   Text.AlignVCenter
        text: (value+offsetValue)/(maximumValue+offsetValue)*100+"%"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: ConstantModel.GENERAL_COLOR_WHITE
        visible: mousePTR.pressed && rootBar.dragging
    }

    Rectangle
    {
        id: rectang
        color: "transparent"
        width: bg_slider_bar.width + ptr.width*0.4
        height: ptr.height*2
        y: ptr.y - offsetSpaceY
        x: offsetSpaceX -pointerOffset/2
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            enabled: true
            property bool posChanged: false
            property int _startX: 0
            property int _startY: 0
            onPressed: {
                dragging = true
                signalItemSelected()
                if(supportDrag === false){
                    updateValue(mouse.x)
                }
                extendMouseArea()
            }

            onReleased: {
                if(dragging && containsMouse){
                    updateValue(mouse.x)
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                    if(supportDrag && dragging){
                        updateValue(mouse.x)
                    }
                    extendMouseArea()
                }
                dragging = false
            }

            onCanceled: {
                dragging = false

            }
        }
    }

    MouseArea {
        id: mousePTR
        width:value === 0 || value ===5 ? 1.25*ptr.sourceSize.width : 1.5*ptr.sourceSize.width
        height:1.7*ptr.sourceSize.height
        anchors {
            left: ptr.left
            leftMargin: value === 0 ? 0 : -0.25*ptr.sourceSize.width
            top: ptr.top
            topMargin: -0.35*ptr.sourceSize.height
        }
        onPressed: {
            isOnlyPress = true
            //anchors.fill = rectang
            anchors.left = rectang.left
            anchors.leftMargin = 0
            anchors.top = rectang.top
            anchors.topMargin = 0
            width = rectang.width
            height = rectang.height
            dragging = true
            distanceX = ptr.x
        }

        onReleased: {
            height = 1.7*ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            anchors.topMargin= -0.35*ptr.sourceSize.height
            if (value === 0 || value ===5)
                width = 1.25*ptr.sourceSize.width
            else
                width = 1.5* ptr.sourceSize.width

            if (value === 0)
                anchors.leftMargin = 0
            else
                anchors.leftMargin = -0.25*ptr.sourceSize.width
            dragging = false
            distanceX = 0
        }

        onExited: {
            distanceX = 0
        }

        onCanceled: {
            distanceX = 0
            height = 1.7*ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            anchors.topMargin= -0.35*ptr.sourceSize.height
            distanceX = 0

            if (value === 0 || value ===5)
                width = 1.25*ptr.sourceSize.width
            else
                width = 1.5* ptr.sourceSize.width

            if (value === 0)
                anchors.leftMargin = 0
            else
                anchors.leftMargin = -0.25*ptr.sourceSize.width
            dragging = false
        }

        onPositionChanged: {
            var deltaY = mouse.y - mousePTR.y
            if (deltaY > ptr.height || deltaY <= 0) {
                isOnlyPress = false
            }
            if (distanceX >= mouse.x + ptr.width/2 || distanceX <= mouse.x - ptr.width/2) {
                isOnlyPress = false
            }

            if(supportDrag && dragging && !isOnlyPress){
                updateValue(mouse.x - ptr.width/2)
            }
        }
    }

    onDraggingChanged: {
        if (dragging === false)
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
    }
}
