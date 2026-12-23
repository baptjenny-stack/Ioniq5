/*#############################################################################
 * Copyright 2015 FPT Software
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of FPT Software.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_ToggleButton.qml
 *
 * Decription           : This file contains source code of QToggleButton component
 *
 *
 * Created date         : 09/05/2017 reuse component standbyclock
 *
 * History
 *
 *  Date(DDMMYYY)   PIC	      Description
 *
############################################################################*/

import QtQuick          2.0
import HMIEVENTS        1.0
import "../"
import "common"
Item {
    id: root


    state: (mouse.pressed&&mouse.containsMouse)? "press": "norm"

    /******************************************************************************
          Properties
            *****************************************************************************/
    property var    iconsLeft:     [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, defineModel.co_btn_bottom_l_n]
    property var    iconsMid:      [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, defineModel.co_btn_bottom_m_n]
    property var    iconsRight:    [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, defineModel.co_btn_bottom_r_n]
    property alias  label:      label.text
    property alias  labelSize:  label.font.pixelSize
    property alias  labelColor: label.color
    property alias  labelBold:  label.font.bold
    property int    widthText: label.contentWidth

    property alias  btnText:      text.text
    property alias  btnTextSize:  text.font.pixelSize
    property alias  btnTextColor: text.color
    property bool isPressedInButon: false

    property bool isActiveType: false
    property bool isCheckType: false
    property bool isChecked: false
    /******************************************************************************
          Signal(s)
          *****************************************************************************/
//    signal btnClicked()
    signal btnPressed()
    signal btnCancel()
    signal btnRelease()
    function selected(){
    }

    Q_ThemeImage {
        id: leftImage
        anchors.left: parent.left
        themeSource: root.state === "norm"? iconsLeft[0] : (root.state === "press" && root.isPressedInButon)? iconsLeft[1] : iconsLeft[2]
    }

    Q_ThemeImage {
        id: midImage
        anchors.left: leftImage.right
        width: root.width - leftImage.width - rightImage.width
        fillMode: Image.TileHorizontally
        themeSource: root.state === "norm"? iconsMid[0] : (root.state === "press" && root.isPressedInButon)? iconsMid[1] : iconsMid[2]
    }

    Q_ThemeImage {
        id: rightImage
        anchors.right: parent.right
        themeSource: root.state === "norm" ? iconsRight[0] : (root.state === "press" && root.isPressedInButon)? iconsRight[1] : iconsRight[2]
    }

    /******************************************************************************
          Components
          *****************************************************************************/

    Q_ThemeImage{
        height: 60
        width: 60
        source:  isChecked ? defineModel.co_btn_check_on_n : defineModel.co_btn_check_off_n
        anchors{
            left: parent.left
            leftMargin: 21
            verticalCenter: parent.verticalCenter
        }
        visible: isCheckType && !loadingIcon.visible
    }
    QText {
        id: text
        anchors{
            left: parent.left
            leftMargin: 84
            verticalCenter: parent.verticalCenter
        }

        font.pixelSize: 39
        visible: isActiveType || isCheckType ? true : false
//        width: (text.contentWidth > 200) ? 190 : text.contentWidth
        horizontalAlignment:  Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
    }

    QText {
        id: label
        anchors.centerIn: parent
        visible: isActiveType || isCheckType ? false : true
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        onReleased: {
            if(root.isPressedInButon){
//                root.btnClicked()
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                root.btnRelease()
            }else
                root.btnCancel()
        }
//        onClicked: {
//            root.btnPressed = true
//            root.btnPressed()
//        }
        onPressed: {
            root.isPressedInButon = true
            root.btnPressed()
        }
        onPressAndHold: {
            if(containsMouse) {
                root.btnPressed()
            }
        }
        onCanceled: root.isPressedInButon = false
        onExited: root.isPressedInButon = false
    }

    /******************************************************************************
          States
    *****************************************************************************/
    states: [
        State {
            name: "norm"
        },

        State {
            name: "focus"
        },

        State {
            name: "press"
        }
    ]
}
