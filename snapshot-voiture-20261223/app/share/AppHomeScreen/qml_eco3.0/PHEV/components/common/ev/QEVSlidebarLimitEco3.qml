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
    property int maximumValue: 2
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property bool supportDrag: true
    property int valueptr: 0
    signal signalSavedata()
    signal signalValueChanged(var value)
    property bool visibleLoadingIcon: false
    readonly property int mouseWidthMax: rootBar.width - 36 - 40
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property bool isOnlyPress: false
    property int distanceX: 0
    property var chargingText: [TranslationsModel.STR_EV_MAXIMUM, TranslationsModel.STR_EV_DECELERATION, TranslationsModel.STR_EV_LOW]
    width: 905
    height:189
    property bool  checkHaveTextLager: false

    function updateValue(mouseX) {
        var step = 303//mouseWidthMax/numOfStep
        var temp = Math.round(mouseX/step)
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
            result = (valueptr)*(177 + 126)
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
           anchors.leftMargin: 229
           anchors.top:parent.top
           anchors.topMargin: 77
           height: 36
           width: 447
           Row{
               spacing: 159
               Repeater{
                   model: 2
                   Q_ThemeImage{
                       width: sourceSize.width
                       height: sourceSize.height
                       themeSource: defineModel.ev_etc_plug_dash_02
                   }
               }
           }
       }

    Rectangle{
        id:percent_bar
        color: "transparent"
        anchors.left: parent.left
        anchors.leftMargin: 61
        anchors.top:parent.top
        height: 189
        width:  783
        Row{
            spacing: 126
            Repeater{
                model: 3
                Rectangle{
                    width: 177
                    height: 189
                    color:"transparent"
                    QText{
                        id: text_lable
                        anchors.centerIn: parent
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        width: 143
                        wrapMode: Text.WrapAnywhere
                        onTextChanged: {
                            text_lable.font.pixelSize = 34   // set size maximum, if text line count > 1 =>  set size text is 20
                            if(text_lable.lineCount > 1){
                                checkHaveTextLager = true
                            }
                            text_lable.font.pixelSize = Qt.binding(function(){return (rootBar.checkHaveTextLager ? 20 : 30)})
                        }

                        Component.onCompleted: {
                           text_lable.text = Qt.binding(function(){return chargingText[(2-index)]})
                        }
                    }
                }
            }
        }
    }

       Q_ThemeImage {
           id: ptr
           anchors.verticalCenter: parent.verticalCenter
           width: sourceSize.width
           height: sourceSize.height
           visible: true
           x: getPtrX() + 61
           themeSource: defineModel.ev_etc_plug_bg_02
       }

       QText{
           id: labelStr
           anchors.centerIn: ptr
           text: chargingText[(2 - valueptr)]
           color: HomeThemeHelper.firstTextPHEVColor
           verticalAlignment: Text.AlignVCenter
           horizontalAlignment: Text.AlignHCenter
           width: 143
           wrapMode: Text.WrapAnywhere
           font.pixelSize : checkHaveTextLager ? 20 : 34
           font.family: "HKMC_FONT_B"
       }
       Rectangle
        {
            id: rectang
            color: "transparent"
            width: percent_bar.width
            height: percent_bar.height
            y: ptr.y
            x: 61
            MouseArea {
                id: mouseArea
                anchors.fill: parent
                enabled: true
                property bool posChanged: false
                property int _startX: 0
                property int _startY: 0
                onPressed: {
                    dragging = true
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
                    updateValue(mouse.x - ptr.width/2)
                }
            }
        }

//        onDraggingChanged: {
//            if (dragging === false)
//            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
//        }
}
