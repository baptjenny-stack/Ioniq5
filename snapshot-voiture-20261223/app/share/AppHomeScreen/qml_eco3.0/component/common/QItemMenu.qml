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
 * Author               : TuNA8
 *
 * Created date         : 10/11/2015
 *
 * History
 *
 *  Date(DDMMYYY)   PIC	      Description
 *
 *  10112015      TuNA8 	First creation
 *  24112015      TuNA8 	update
 *
############################################################################*/

import QtQuick          2.0
import HMIEVENTS        1.0

Item {
    id: root
    /******************************************************************************
          Properties
          *****************************************************************************/
    //property var    background element:      []
    property var    bgTop: [defineModel.co_bg_box_t_l, defineModel.co_bg_box_t_m, defineModel.co_bg_box_t_r]
    property var    bgMid: [defineModel.co_bg_box_m_l, defineModel.co_bg_box_m_m, defineModel.co_bg_box_m_r]
    property var    bgBot: [defineModel.co_bg_box_b_l, defineModel.co_bg_box_b_m, defineModel.co_bg_box_b_r]
    property var    bgOne: [defineModel.co_bg_box_l, defineModel.co_bg_box_m, defineModel.co_bg_box_r]
    property string  labelItem:      ""
    property bool   isTopElement: false
    property bool   isBotElement: false
    property bool   isOneElement: false
    property alias  labelSize:  label.font.pixelSize
    property alias  labelColor: label.color
    property alias  labelBold:  label.font.bold
    property bool   enable: false
//    property bool   isFocused: false
    property bool   itemSelect: false
    property bool   otherCheckBox : false
    property bool   isChecked: false
    property bool isPressed: false

    /******************************************************************************
          Signal(s)
          *****************************************************************************/
    signal clicked()
    signal pressed()
    signal cancel()
    signal released()
    signal pressAndHold()
    signal releasedTimer()

//    state: (mouse.pressed && mouse.containsMouse)? "press" : (enable == false) ? "disable"  : isFocused ? "focus" : "norm"
    state: (mouse.pressed && mouse.containsMouse && isPressed)? "press" : (enable == false) ? "disable"  : "norm"
    //leftImg
    Q_ThemeImage {
        id: leftImage
        anchors.left: parent.left
        themeSource: isOneElement ? bgOne[0] : isBotElement ? bgBot[0] : (isTopElement ? bgTop[0] : bgMid[0])
    }

//    Q_ThemeImage {
//        id: leftBoxLineImage
//        visible: isTopElement ? false : true
//        anchors {
//            left: parent.left
//            bottom: parent.top
//        }
//        themeSource: defineModel.co_bg_box_line_menu_s
//    }
    //Mid
    Q_ThemeImage {
        id: midImage
        anchors.left: leftImage.right
        width: root.width - leftImage.width
        fillMode: Image.TileHorizontally
        themeSource: isOneElement ? bgOne[1] : isBotElement ? bgBot[1] : (isTopElement ? bgTop[1] : bgMid[1])
    }

//    Q_ThemeImage {
//        id: midBoxLineImage
//        visible: isTopElement ? false : true
//        anchors {
//            left: leftBoxLineImage.right
//            bottom: parent.top
//        }
//        width: root.width - leftBoxLineImage.width - rightBoxLineImage.width
//        themeSource: defineModel.co_bg_box_line_menu_s
//    }

    //Right
    Q_ThemeImage {
        id: rightImage
        anchors.right: parent.right
        themeSource: isOneElement ? bgOne[2] : isBotElement ? bgBot[2] : (isTopElement ? bgTop[2] : bgMid[2])
    }

    Q_ThemeImage {
        id: boxLineImage
        visible: isTopElement ? false : true
        anchors {
            left: parent.left
            bottom: parent.top
        }
        themeSource: AppHomeModel.isWideScr ?  defineModel.co_bg_box_line_menu : defineModel.co_bg_box_line_menu_s
    }

    // the background image when pressing or focussing
    Q_ThemeImage {
        id: bgBoxListImage
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.top
            topMargin: (isOneElement || isTopElement && !isBotElement) ? 2 : 0
        }
        themeSource: ""
    }

    //checkbox
    Q_ThemeImage {
        id: imageBox
        x: 15
        anchors.verticalCenter: parent.verticalCenter
        themeSource: root.enable? ((mouse.pressed && mouse.containsMouse && isPressed) ? defineModel.co_btn_check_off_p : defineModel.co_btn_check_off_n) : defineModel.co_btn_check_off_d
        visible: !imageCheck.visible && itemSelect
    }

    // For select item
    Q_ThemeImage{
        id: imageCheck
        x: 15
        anchors.verticalCenter: parent.verticalCenter
        themeSource: (mouse.pressed && mouse.containsMouse && isPressed) ? defineModel.co_btn_check_on_p : defineModel.co_btn_check_on_n
        visible:  otherCheckBox == false ? (itemSelect && !AppHomeModel.isFullModeforSS) : isChecked
    }

    /******************************************************************************
          Components
    *****************************************************************************/
    QText {
        id: label
        x: itemSelect === false ? 30: 87//(15 + 60 + 12)
//        visible: lineCount === 1
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        text: ""
        color: HomeThemeHelper.normalOptTextColor
        maximumLineCount: 2
        font.pixelSize: 42
        width: parent.width - 60
        wrapMode: Text.Wrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 42

        onTextChanged: {
            if(label.text === "") return
            label.font.pixelSize =  ConstantModel.FONT_SIZE_42
            label.lineHeight = ConstantModel.FONT_SIZE_42
            if(label.lineCount > 1){
                label.font.pixelSize =  ConstantModel.FONT_SIZE_36
                label.lineHeight = ConstantModel.FONT_SIZE_36
            }
        }

        Component.onCompleted: {
            label.text = parent.labelItem
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        onReleased: {
            releasedTimer()
            if(enable == false){
                root.state ='disable'
                return
            }else{
                if(containsMouse && isPressed){
                    root.released()
                }else{
                    root.cancel()
                }
            }
        }
        onPressed: {
            isPressed = true
            if(enable == false){
                root.state ='disable'
                return
            }else{
                root.pressed()
            }        }

        onExited: {
            isPressed = false
            if(enable == false){
                root.state ='disable'
                return
            }
        }
        onCanceled: {
            isPressed = false
            root.cancel()
        }
    }
    /******************************************************************************
          States
          *****************************************************************************/
        states: [
            State {
                name: "norm"
                PropertyChanges {
                    target: bgBoxListImage
                    themeSource: "";
                }
                PropertyChanges {
                    target: label
                    color: (itemSelect && imageCheck.visible) ? HomeThemeHelper.selectedOptTextColor : HomeThemeHelper.normalOptTextColor
                }
            },
            State {
                name: "press"
                PropertyChanges {
                    target: bgBoxListImage
                    themeSource: defineModel.co_bg_box_list_p
                }
                PropertyChanges {
                    target: label
                    color: HomeThemeHelper.pressOptTextColor
                }
            },
            State {
                name: "disable"
                PropertyChanges {
                    target: bgBoxListImage
                    themeSource: ""
                }
                PropertyChanges {
                    target: label
                    color: HomeThemeHelper.disableOptTextColor
                    opacity: 0.2
                }
            }
        ]
}

