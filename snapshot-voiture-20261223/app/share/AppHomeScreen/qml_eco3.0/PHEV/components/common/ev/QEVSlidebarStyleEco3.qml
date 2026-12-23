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
    property int maximumValue: 5
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property int offsetValue: 5
    property bool isNegative: false
    property bool supportDrag: true
    property bool itemActived: true
    property bool isSelected: false
    property int valueptr: 0
    property bool allowVisibleZero: false

    signal signalSavedata()
    signal signalValueChanged(var value)


    readonly property int pointerOffsetX: 0
    readonly property int pointerOffsetY: 0
    readonly property int mouseWidthMax: rootBar.width - 38 - 37
    readonly property int pointerOffset: 0
    property int offsetSpaceX: 0
    property int offsetSpaceY: 0
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property string imgSource: ""

    property string imgBg: ""
    property string imgBar: ""
    property bool isOnlyPress: false
    property int distanceX: 0

    width: 905
    height:176
    function updateValue(mouseX) {
        var step = mouseWidthMax/(numOfStep + 1)
        var temp = Math.floor(mouseX/step)

        var outputValue = (temp >= maximumValue) ? maximumValue : (temp <= minimumValue) ? minimumValue : temp
        setValue(outputValue)
        signalValueChanged(outputValue + minimumValue)

    }

    function setValue(val)
    {
        if (val !== valueptr)
        {
            valueptr = val
            signalValueChanged(val);
        }
    }

    function canceled()
    {
        if (dragging) mouseArea.canceled()
    }

    function getPtrX() {
        var result = 0
            result = valueptr *134
        return result
    }


    Q_ThemeImage{
        id:ev_plug_left
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 59
        themeSource: defineModel.ev_etc_plug_l
    }

    Q_ThemeImage{
        id:ev_plug_right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 59
        themeSource: defineModel.ev_etc_plug_r
    }
    Rectangle{
        color: "transparent"
        anchors.left: parent.left
        anchors.leftMargin: 161
        anchors.top:parent.top
        anchors.topMargin: 77
        height: 36
        width:  584
        Row{
            spacing: 86
            Repeater{
                model: 5
                Q_ThemeImage{
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.ev_etc_plug_dash_01
                }
            }
        }
    }

    Rectangle{
        id:percent_bar
        color: "transparent"
        anchors.left: parent.left
        anchors.leftMargin: 38
        anchors.top:parent.top
        anchors.topMargin: 14
        height: 162
        width:  830
        Row{
            spacing: -26
            Repeater{
                model: 6
                Rectangle{
                    width: 160
                    height: 162
                    color:"transparent"
                    QTextEco3_double{
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        value: index*10 + 50
                        unit:"%"
                        fontSizeValue: ConstantModel.FONT_SIZE_36
                        fontSizeUnit: ConstantModel.FONT_SIZE_24
                        colorValue: HomeThemeHelper.normalTextEVColor
                        colorUnit:  HomeThemeHelper.normalTextEVColor
                        widthUnit: 19
                        offset: 4
                        spacing: 2
                    }
                }
            }
        }
    }

    Q_ThemeImage {
        id: ptr
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 7
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: getPtrX() + 38
        themeSource: defineModel.ev_etc_plug_bg_01
    }

    QTextEco3_double{
        id: labelStr
        anchors.centerIn: ptr
        value: (valueptr + offsetValue)/(maximumValue+offsetValue)*100
        unit:"%"
        fontSizeValue: ConstantModel.FONT_SIZE_48
        fontSizeUnit: ConstantModel.FONT_SIZE_30
        colorValue: HomeThemeHelper.firstTextPHEVColor
        colorUnit:  HomeThemeHelper.firstTextPHEVColor
        widthUnit: 26
        offset: 4
        spacing: 2
    }

    Rectangle
    {
        id: rectang
        color: "transparent"
        width: percent_bar.width
        height: percent_bar.height
        y: ptr.y
        x: 38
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
            }

            onReleased: {
                if(dragging && containsMouse){
                    updateValue(mouse.x)
                    if(supportDrag && dragging){
                        updateValue(mouse.x)
                    }
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                }
                dragging = false
                signalSavedata()
            }
            onCanceled: {
                dragging = false

            }
        }
    }

    MouseArea {
        id: mousePTR
        width:ptr.sourceSize.width
        height:ptr.sourceSize.height
        anchors {
            left: ptr.left
            top: ptr.top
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
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
            height = ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            width = ptr.sourceSize.width
            dragging = false
            distanceX = 0
            signalSavedata()
        }

        onExited: {
            distanceX = 0
        }

        onCanceled: {
            distanceX = 0
            height = ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            distanceX = 0
            width = ptr.sourceSize.width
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
                updateValue(mouse.x)
            }
        }
    }

//    onDraggingChanged: {
//        if (dragging === false)
//        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
//    }
}
