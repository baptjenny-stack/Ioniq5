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

    property bool visibleLoadingIcon: false
    property real opacity_value: 1
    readonly property int pointerOffsetX: 0
    readonly property int pointerOffsetY: 0
    readonly property int mouseWidthMax: rootBar.width
    readonly property int pointerOffset: 0
    property int offsetSpaceX: 0
    property int offsetSpaceY: 0
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property string imgSource: ""
    property alias width_change: rootBar.width

    property string imgBg: ""
    property string imgBar: ""
    property bool isOnlyPress: false
    property int distanceX: 0
    property bool useWideScreenPro: true
    property bool isWideScreen: rootBar.useWideScreenPro ? (AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH) : false
    width: isWideScreen ? 808 : 568
    height: 180
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property bool isCharging: false
    property alias round_icon_image: ptr

    property alias  time1: valueTime
    property alias  time2: valueTimeBottom
    property alias lable1: valueTimeLable
    property alias lable2: valueTimeBttomLable

    function updateValue(mouseX) {
        var step = (mouseWidthMax - 108)/(numOfStep)
        var temp = Math.round((mouseX -54)/step)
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
        var step =(mouseWidthMax - ptr.width)/numOfStep
            result = valueptr * step
        return result
    }

    Q_ThemeImage {
        id: ptr
        anchors.top: parent.top
        anchors.topMargin: 16
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: getPtrX() < 0 ? 0 : getPtrX()
        themeSource: defineModel.ev_etc_level_info
    }

    QText{
        id: valueTimeLable
        fontSize: ConstantModel.FONT_SIZE_30
        height:30
        color: HomeThemeHelper.normalTextEVColor
        anchors.verticalCenter: valueTime.verticalCenter
        anchors.right: valueTime.left
        anchors.rightMargin: 15
        horizontalAlignment: Text.AlignRight
        text: TranslationsModel.STR_EV_ECO_STATION
        visible: false
    }


    QText{
        id: valueTime
        fontSize: ConstantModel.FONT_SIZE_30
        height:30
        color: HomeThemeHelper.normalTextEVColor
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: isCharging ? 40 : 45
        anchors.right: ptr.left
        anchors.rightMargin: 15
        horizontalAlignment: Text.AlignRight
        visible: text !== ""
    }


    QText{
        id: valueTimeBttomLable
        fontSize: ConstantModel.FONT_SIZE_30
        height:30
        color: HomeThemeHelper.normalTextEVColor
        anchors.verticalCenter: valueTimeBottom.verticalCenter
        anchors.right: valueTimeBottom.left
        anchors.rightMargin: 15
        horizontalAlignment: Text.AlignRight
        text: TranslationsModel.STR_EV_ECO_PORTABLE
        visible: false
    }


    QText{
        id: valueTimeBottom
        fontSize: ConstantModel.FONT_SIZE_30
        height:30
        color: HomeThemeHelper.normalTextEVColor
        anchors.verticalCenter: valueTimeLable.verticalCenter
        anchors.verticalCenterOffset: 78
        anchors.right: ptr.left
        anchors.rightMargin: 15
        horizontalAlignment: Text.AlignRight
        visible: text !== ""
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors{
//            centerIn: ptr
//        }
//        visible: visibleLoadingIcon
//    }

    QTextEco3_double{
        id: labelStr
        anchors.centerIn: ptr
        value: valueptr >= 0 ? (valueptr + offsetValue)/(maximumValue+offsetValue)*100 : "---"
        unit:"%"
        fontSizeValue: ConstantModel.FONT_SIZE_30
        fontSizeUnit: ConstantModel.FONT_SIZE_21
        colorValue: HomeThemeHelper.firstTextPHEVColor
        colorUnit:  HomeThemeHelper.firstTextPHEVColor
        widthUnit: 17
        offset: 4
        spacing: 2
        opacity: opacity_value
//        visible: !visibleLoadingIcon
    }

    Q_ThemeImage{
        id: ev_etc_bubble_level
        themeSource: defineModel.ev_etc_bubble_level
        width: sourceSize.width
        height: sourceSize.height
        anchors.horizontalCenter: ptr.horizontalCenter
        anchors.top: parent.top
        visible: mousePTR.pressed && rootBar.dragging
    }

    QTextEco3_double{
        id: percent_limit_infor
        anchors.horizontalCenter: ev_etc_bubble_level.horizontalCenter
        anchors.verticalCenter: ev_etc_bubble_level.top
        anchors.verticalCenterOffset: 24
        value: valueptr >= 0 ? (valueptr + offsetValue)/(maximumValue+offsetValue)*100 : "---"
        fontSizeValue: ConstantModel.FONT_SIZE_30
        colorValue: checkDayGui ? "#ffffff" : "#b6c1c8"
        unit: "%"
        fontSizeUnit: ConstantModel.FONT_SIZE_21
        colorUnit: checkDayGui ? "#ffffff" : "#b6c1c8"
        widthUnit: 16
        spacing: 3
        offset: 4
        visible: mousePTR.pressed && rootBar.dragging
    }

    QText{
        id: txtDistance
        visible: !isV2G && !txtDistanceS.visible
        fontSize: ConstantModel.FONT_SIZE_24
        horizontalAlignment: Text.AlignLeft
        anchors.horizontalCenter: ptr.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 152

        text:
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                return "(" + TranslationsModel.STR_PHEV_ABOUT_RANGE + " " + distanceNumber.toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_KM + ")"
            }else
            {
                return "(" + TranslationsModel.STR_PHEV_ABOUT_RANGE + " " +(distanceNumber*256.0/412.0).toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_MILE + ")"
            }
        }

    }

    QText{
        id: txtDistanceS
        visible: !isV2G && !isWideScreen && (percent_limit_infor.value === "100")
        fontSize: ConstantModel.FONT_SIZE_24
        horizontalAlignment: Text.AlignLeft
        anchors.right: ptr.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 152

        text:
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                return "(" + TranslationsModel.STR_PHEV_ABOUT_RANGE + " " +  distanceNumber.toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_KM + ")"
            }else
            {
                return "(" + TranslationsModel.STR_PHEV_ABOUT_RANGE + " " +(distanceNumber*256.0/412.0).toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_MILE + ")"
            }
        }
    }

    Rectangle
    {
        id: rectang
        color: "transparent"
        width: rootBar.width
        height: rootBar.height
        y: ptr.y
        x: 0
        MouseArea {
            id: mouseArea
            anchors.fill: parent
//            enabled: !visibleLoadingIcon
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
//        enabled: !visibleLoadingIcon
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
