/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_PopupDelegateRadio.qml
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
 *  20160803      Ducnv10 	refact
 *
############################################################################*/

import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QHorizontalListButton{
    id: btn
    readonly property int normalType: 1
    readonly property int largeType: 2
    property int delegateType: normalType
    property string textDisplay: ""
    property alias textFontSize: txt.fontSize
    property alias textColor: txt.color
    property bool isListLine: false
    property bool itemSelected: false
    property int leftdistance: 33
    signal deleteButtonRelease()
   // width: 1920-375//595
    height: 108
    usingBeepSound: true
    isSelectedRoot: itemSelected
    btnWidth: btn.width

    Rectangle {
        id: rec1
        color: "transparent"
        y: 23
        height: 60
        QText{
            id: txt
            anchors.left: parent.left; anchors.leftMargin:checkboxBtn.x + 72
            anchors.verticalCenter: parent.verticalCenter
            width: 1260 -33-60-15
            text: textDisplay
            fontSize:ConstantModel.FONT_SIZE_39
            color:  HomeThemeHelper.normalTextEVColor

        }
        Q_ThemeImage {
            id: checkboxBtn
            anchors.left: parent.left; anchors.leftMargin:leftdistance//19+20
            anchors.verticalCenter: parent.verticalCenter
            width: sourceSize.width
            height: sourceSize.height
            themeSource: itemSelected? (isPressed()? defineModel.co_btn_radio_on_p : defineModel.co_btn_radio_on_n) : (isPressed()? defineModel.co_btn_radio_off_p : defineModel.co_btn_radio_off_n)
        }
    }
}
