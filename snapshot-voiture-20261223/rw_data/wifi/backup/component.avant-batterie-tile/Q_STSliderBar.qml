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
 *  20160721      DucNV10
 *
############################################################################*/

import QtQuick 2.0
import HMIEVENTS 1.0

import "../component/common"

Q_Item {
    id: rootScroll
    width: 966
    height: 143
    property alias maximumValue: slideBarStyle.maximumValue
    property alias minimumValue: slideBarStyle.minimumValue
    property alias isNegative: slideBarStyle.isNegative
    property alias mouseEnable: slideBarStyle.mouseEnable
    property bool isLargeType: false
    property bool name: value
    property real sliderX: 182.5
    property bool allowVisibleZero1: false
    property bool offAvailable: false
    property int offsetSpaceX1: 182
    property int spacingValue: 0
    signal updateValue(int value)
    signal requestWheelLeft()
    signal requestWheelRight()
    signal requestReleased()
    signal mouseCancelDraged()
    signal mouseDraged()
    property alias  value: slideBarStyle.value
    property alias imgBg: slideBarStyle.imgBg
    property alias imgBar: slideBarStyle.imgBar
    property bool isLoading: false

    Q_SlidebarStyle {
        id: slideBarStyle
        isSelected: rootScroll.focus
        itemActived: rootScroll.enabled
        maximumValue:maximumValue
        width: rootScroll.width
        allowVisibleZero: allowVisibleZero1
        isOffAvailable: offAvailable
        spacingValue: rootScroll.spacingValue
        mouseEnable: rootScroll.enabled
        onSignalMouseReleased: {
            console.log("Call requestReleased")
            rootScroll.requestReleased()
        }
        onSignalValueChanged: rootScroll.updateValue(value)

        onSignalMouseDraged: {
            mouseDraged()
        }

        onSignalMouseCancelDraged: {
            mouseCancelDraged()
        }
        isLoading: rootScroll.isLoading
    }
}
