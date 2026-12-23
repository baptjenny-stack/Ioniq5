import QtQuick 2.0
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    y: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? 0 : 90
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : DEVICE_HEIGHT - 90
    focus: true
    property string itemsName: "there Items"
    readonly property int _GROUP_BTN_YES: 1
    readonly property int _GROUP_BTN_NO: 2
    property int numberItemToAdd: 0
    property bool clickYesBtn: false
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing
    Item {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : DEVICE_HEIGHT - 90
        MouseArea {
            anchors.fill: parent
            onPressed:
            {
                root.clickYesBtn = false
                rec_parent.startCloseAnimation()
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
        Rectangle {
            id: bg1
            anchors.fill: parent
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
        }
        QPopupAnimationItem {
            id: rec_parent
            anchors.centerIn: parent
            width: 1260
            height: 297
            Item{
                id: rect
                width: parent.width
                Q_ThemeImage{
                    id: top_image
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_max_t
                }

                Q_ThemeImage{
                    id: mid_image
                    fillMode: Image.TileVertically
                    verticalAlignment: Image.AlignTop
                    anchors.top: top_image.bottom
                    width: sourceSize.width
                    height: rec_parent.height - top_image.height - bot_image.height
                    themeSource: defineModel.co_bg_popup_max_m
                }
                Q_ThemeImage {
                    id: bot_image
                    anchors.top: mid_image.bottom
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_max_b
                }
            }
            Q_ThemeImage{
                anchors.horizontalCenter: parent.horizontalCenter
                y: 27
                themeSource: defineModel.co_ic_question
            }
            QText{
                id: textInfo
                horizontalAlignment: Text.Center
                anchors.centerIn: parent
                font.pixelSize: ConstantModel.FONT_SIZE_39
                color: HomeThemeHelper.normalTextColor
                wrapMode: Text.Wrap
                width: parent.width - 84
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
                verticalAlignment: Text.AlignVCenter
                text: TranslationsModel.STR_HOME_POP_GUEST_MODE
            }
            MouseArea{
                anchors.fill: parent //mouse area overlap popup
            }
            Item{
                width: (parent.width - 36) / 2
                height: 78
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.bottom: rec_parent.bottom
                anchors.bottomMargin: 12
                QHMI_ToggleButton {
                    id: buttonYes
                    width: parent.width
                    height: parent.height
                    labelSize: ConstantModel.FONT_SIZE_39
                    labelColor: HomeThemeHelper.normalTextColor
                    label: TranslationsModel.STR_HOME_USER_PROFILE_SETTINGS
                    onBtnRelease: {
                        root.clickYesBtn = true
                        rec_parent.startCloseAnimation()
                    }
                }

            }
            Item{
                width: (parent.width - 36) / 2
                height: 78
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.bottom: rec_parent.bottom
                anchors.bottomMargin: 12
                QHMI_ToggleButton{
                    id: buttonNo
                    width: parent.width
                    height: parent.height
                    labelSize: ConstantModel.FONT_SIZE_39
                    labelColor: HomeThemeHelper.normalTextColor
                    label: TranslationsModel.STR_HOME_CANCEL
                    onBtnRelease: {
                        root.clickYesBtn = false
                        rec_parent.startCloseAnimation()
                    }
                }
            }
            onClosePopupFinish: {
                if(root.clickYesBtn) {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_VALETMODE_GUEST_RIGHT_BUTTON_CLICK);
                }
                else {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_VALETMODE_GUEST_LEFT_BUTTON_CLICK);
                }
            }
        }
    }

    Component.onCompleted: {
        rec_parent.startOpenAnimation()
    }

    onIsSysPopupShowingChanged: {
        if(isSysPopupShowing)
        {
            root.opacity = 0
        }
        else
        {
            root.opacity = 1
        }
    }

    function btnOkClickedhandler(){
        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_VALETMODE_GUEST_RIGHT_BUTTON_CLICK);
    }
}


