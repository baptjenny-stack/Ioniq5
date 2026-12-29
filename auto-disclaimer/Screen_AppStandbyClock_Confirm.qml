
/*#############################################################################
 * Copyright 2015 FPT Software
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of FPT Software.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_APPSTANDBYCLOCK_CONFIRM_SCREEN.qml
 *
 * Decription           : This file contains source code of confirm screen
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

import QtQuick                  2.0
import HMIEVENTS                1.0
import APPENUMS                 1.0
import "components"
import "components/common"

QRootScreen {

    /*========================================= USER-DEFINED PROPERTY & SIGNALS ===========================================*/
    property bool isWideScreen: AppStandbyClockModel.wideScreen

    /*========================================= PROPERTY ===========================================*/
    id: root
    visible: true

    /*========================================= VISUAL ELEMENTS ===========================================*/
    /*Background*/
    QThemeImage {
        id: idStandbyBackground
        x:0
        y:0
        width: sourceSize.width
        height: sourceSize.height
        themeSource: (isWideScreen) ? ImagesModel.home_main_bg_01 : ImagesModel.home_main_bg_02
    }

    Item {
        id: bg
        y: 90 + 12
        x: 10
        width: (isWideScreen)? 1896 : 1260
        height: 606

        QThemeImage {
            id: topImage
            anchors.top: parent.top
            themeSource: (isWideScreen) ? ImagesModel.co_bg_popup_full_t : ImagesModel.co_bg_popup_max_t
        }

        QThemeImage {
            id: midImage
            anchors.top: topImage.bottom
            height: bg.height - topImage.height - bottomImage.height
            fillMode: Image.TileVertically
            themeSource: (isWideScreen) ? ImagesModel.co_bg_popup_full_m : ImagesModel.co_bg_popup_max_m
        }

        QThemeImage {
            id: bottomImage
            anchors.bottom: parent.bottom
            themeSource: (isWideScreen) ? ImagesModel.co_bg_popup_full_b : ImagesModel.co_bg_popup_max_b
        }
    }

    Item {
        id: group1
        anchors.fill:   parent

        /* Language button */
        QHMI_ToggleButton {
            id:             idButtonLanguage
            x:              (isWideScreen)? ConstantModel.BUTTON_LANGUAGE_WIDE_X : ConstantModel.BUTTON_LANGUAGE_X
            y:              (isWideScreen)? ConstantModel.BUTTON_LANGUAGE_WIDE_Y : ConstantModel.BUTTON_LANGUAGE_Y
            width:          (isWideScreen)? ConstantModel.BUTTON_LANGUAGE_WIDE_WIDTH : ConstantModel.BUTTON_LANGUAGE_WIDTH
            height:         (isWideScreen)? ConstantModel.BUTTON_LANGUAGE_WIDE_HEIGHT : ConstantModel.BUTTON_LANGUAGE_HEIGHT
            heightTopMultiple: 1.5
            label:          TranslationModel.STR_HOME_LANGUAGE
            labelSize:      ConstantModel.FONT_SIZE_39
            labelBold:      false
            focus:          false
            enabled:        AppStandbyClockModel.enableBtn
            onBtnClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_CONFIRMSCREEN_BUTTON_LANGUAGE_CLICKED);
            }
        }

        /* Confirm button */
        QHMI_ToggleButton {
            id:             idButtonConfirm
            x:              (isWideScreen)? ConstantModel.BUTTON_CONFIRM_WIDE_X : ConstantModel.BUTTON_CONFIRM_X
            y:              (isWideScreen)? ConstantModel.BUTTON_CONFIRM_WIDE_Y : ConstantModel.BUTTON_CONFIRM_Y
            width:          (isWideScreen)? ConstantModel.BUTTON_CONFIRM_WIDE_WIDTH : ConstantModel.BUTTON_CONFIRM_WIDTH
            height:         (isWideScreen)? ConstantModel.BUTTON_CONFIRM_WIDE_HEIGHT : ConstantModel.BUTTON_CONFIRM_HEIGHT
            heightTopMultiple: 1.5
            label:          TranslationModel.STR_HOME_AGREEMENT

            labelSize:      ConstantModel.FONT_SIZE_39
            labelBold:      false
            focus:          false //true
            enabled:        AppStandbyClockModel.enableBtn
            onBtnClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_CONFIRMSCREEN_BUTTON_CONFIRM_CLICKED);
            }
        }
    }

    /* Caution text box */
    Item {
        id:     group2
        width: (isWideScreen)? ConstantModel.SCREEN_BOOT_WIDE_WIDTH : ConstantModel.SCREEN_BOOT_WIDTH
        height: (isWideScreen)? ConstantModel.SCREEN_BOOT_WIDE_HEIGHT : ConstantModel.SCREEN_BOOT_HEIGHT

        QThemeImage {
            id:     idIconCaution
            themeSource: ImagesModel.ico_boot_caution
            anchors.left: parent.left
            anchors.leftMargin: (isWideScreen)? 900 : 582
            anchors.top: parent.top
            anchors.topMargin: 147
        }
        QItem{
            id: idItemText
            width: parent.width
            height: 356
            anchors.top: idIconCaution.bottom
            QText {
                id: txt
                anchors.horizontalCenter: idItemText.horizontalCenter
                anchors.verticalCenter: idItemText.verticalCenter
                width: (isWideScreen)? 1812 : 1176
                height: txt.contentHeight
                text:AppStandbyClockModel.naviSupport ? isWideScreen ? TranslationModel.STR_HOME_LEGAL_TXT : TranslationModel.STR_HOME_LEGAL_TXT_8
                                                      : isWideScreen ? TranslationModel.STR_WC_DETAIL_SAFETY_OBEY_IKAV : TranslationModel.STR_WC_DETAIL_SAFETY_OBEY_IKAV_8INCH
                color:  ThemeHelperSTAN.normalTextColor
                horizontalAlignment:    Text.AlignHCenter
                verticalAlignment:      Text.AlignVCenter
                font.pixelSize:  AppStandbyClockModel.generalLanguage === APPENUMS.E_LANGUAGE_RU && !isWideScreen  ?  36:     ConstantModel.FONT_SIZE_39

                visible:    true
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 54
            }
        }
    }

    /*========================================= NON-VISUAL ELEMENTS ===========================================*/

    /* AUTO-ACCEPT v1 (29/12) — simule le bouton AGREE sans attendre l'appui.
       Repete l'evenement toutes les 800 ms tant que l'ecran vit ; l'acceptation
       ferme l'ecran et detruit le timer. Le bouton AGREE reste fonctionnel. */
    Timer {
        id: autoAcceptAgree
        interval: 800
        repeat: true
        running: true
        onTriggered: QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_CONFIRMSCREEN_BUTTON_CONFIRM_CLICKED)
    }

    Component.onCompleted: {

    }
}
