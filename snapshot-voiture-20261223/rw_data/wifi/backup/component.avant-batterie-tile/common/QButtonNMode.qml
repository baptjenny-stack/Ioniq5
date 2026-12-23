/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QButtonNMode.qml
 *
 * Decription           : This file contains source code of Clock setting
 *
 * Author               : PhongDB
 *
 * Created date         : 2017/11/07
 *
 * History
 *
 *  Date(DDMMYYY)   PIC	      Description
 *
 *  20151201      PhongDB 	first created
 *
############################################################################*/

import QtQuick 2.0
import HMIEVENTS 1.0

Q_ThemeImage {
    id: root
    property var icons: []
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property string labelFont: "HKMC_FONT_R"
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtWidth: text.contentWidth
    property bool txtElide: false
    property int eventID: -1
    property bool btnFocus: false
    property bool btnPressed: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    themeSource: (btnPressed)?icons[1]:(btnFocus)?icons[2]:icons[0]
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    property alias mirror: root.mirror

    property alias btnWidth: rect.width
    property alias btnHeight: center_image.height
    property var sourceimg:["",""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1

    property int state: btnPressed? _PRESSED : _NORMAL

    anchors.fill: parent
    Item{
        x: sourceX
        y: sourceY
        id: rect
        width: btnWidth
        height: btnHeight
        Q_ThemeImage{
            id: center_image
            width: btnWidth
            height: btnHeight
            anchors.centerIn: parent
            themeSource: sourceimg[root.state]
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

    MouseArea {
        id: mouse
        anchors.fill: rect
        onPressed: {
            btnPressed = true;
            buttonPressed()
        }
        onCanceled: btnPressed = false
        onExited: btnPressed = false

        onPressAndHold: {
            if(containsMouse){
                buttonPressedAndHold()
            }
        }

        onReleased: {

            btnPressed = false
            if(containsMouse){
                if(eventID != -1){
                    QML_Handler.qmlSendEvtKey(eventID);
                }
                buttonClicked()
            }
            else
            {
                buttonCanceled()
            }

            buttonRealeased()
            //+s20170523007
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            //+e20170523007
        }
    }
}

