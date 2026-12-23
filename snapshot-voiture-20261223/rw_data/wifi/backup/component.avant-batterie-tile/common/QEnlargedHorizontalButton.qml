/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_Button.qml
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
import HMIEVENTS 1.0

Q_ThemeImage {
    id: root
    themeSource: (btnPressed)?icons[1]:(btnSelected ? icons[2]:icons[0])
    property var icons: []
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property string labelFont: "HKMC_FONT_R"
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtWidth: text.contentWidth
    property bool txtElide: false
    property int eventID: -1
    property int dataEvent: -1
    property bool btnSelected: false
    property bool btnPressed: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    property alias mirror: root.mirror
    property alias btnWidth: rect.width
    property alias btnHeight: left_image.height
    property var leftImages:["", "", ""]
    property var middleImages:["", "", ""]
    property var rightImages:["", "", ""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _SELECTED: 2
    property int state: btnPressed? _PRESSED : (btnSelected? _SELECTED : _NORMAL)
    property bool isBeepSound: true

    property alias mouseWidthLeftMultiple:      mouse.widthLeftMultiple
    property alias mouseWidthRightMultiple:     mouse.widthRightMultiple
    property alias mouseHeightTopMultiple:     mouse.heightTopMultiple
    property alias mouseHeightBottomMultiple:   mouse.heightBottomMultiple

    function cancelPress() {
        console.log("cancelPress")
        btnPressed = false
    }

    Item{
        x: sourceX
        y: sourceY
        id: rect
        width: btnWidth
        height: btnHeight
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: btnHeight//sourceSize.height
            themeSource: leftImages[root.state]
        }
        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            width: btnWidth - left_image.width - right_image.width//sourceSize.width
            height: btnHeight//sourceSize.height
            themeSource: root.middleImages[root.state]
        }
        Q_ThemeImage {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: btnHeight//sourceSize.height
            themeSource: rightImages[root.state]
        }
    }
    Text {
        id: text
        anchors.centerIn: rect
        font.pixelSize: 20
        font.family: labelFont
        visible: (!clipText)
        width: (text.contentWidth > 200) ? 190 : text.contentWidth
        elide: (txtElide) ? Text.ElideRight : Text.ElideNone
        horizontalAlignment:  Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    QEnlargedMouseArea {
        id: mouse
        enabled: mouseEnable
        customParent: rect
        onPressed: {
            btnPressed = true;
            buttonPressed()
        }
        onCanceled: {
            btnPressed = false
        }
        onExited: {
            btnPressed = false
        }

        onPressAndHold: {
            if(containsMouse){
                buttonPressedAndHold()
            }
        }
        onReleased: {
            if(btnPressed){
                if(eventID != -1){
                    if(dataEvent != -1){
                        QML_Handler.qmlSendEvtKey(eventID,dataEvent);
                    }else{
                        QML_Handler.qmlSendEvtKey(eventID);
                    }
                }
                if(isBeepSound){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                buttonClicked()
                buttonRealeased()
            }
            else
            {
                buttonCanceled()
            }
            btnPressed = false
        }
    }
}

