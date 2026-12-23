import QtQuick          2.0
import HMIEVENTS        1.0
import APPENUMS             1.0
import "../components"
import "../components/common"
import "../components/common/ev"

QRootScreen{
    id: root
    y: 90
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: ConstantModel.SCREEN_HEIGHT //20170617001_Add Begin: hide status bar when popup is showing
    opacity: AppHomeModel.sysPopupShowing ? 0 : 1
    readonly property int _e_POPUP_TYPE_MINI: 0
    readonly property int _e_POPUP_TYPE_MIDDLE: 1
    readonly property int _e_POPUP_TYPE_MAX: 2

    property int popupType: _e_POPUP_TYPE_MIDDLE
    property var bgImagesMini:[defineModel.co_bg_popup_mini_t, defineModel.co_bg_popup_mini_m, defineModel.co_bg_popup_mini_b]
    property var bgImagesMid: [defineModel.co_bg_popup_mid_t, defineModel.co_bg_popup_mid_m, defineModel.co_bg_popup_mid_b]
    property var bgImagesMax: [defineModel.co_bg_popup_max_t, defineModel.co_bg_popup_max_m, defineModel.co_bg_popup_max_b]
    property var bgImages: popupType == _e_POPUP_TYPE_MINI ? bgImagesMini : popupType == _e_POPUP_TYPE_MIDDLE ? bgImagesMid : bgImagesMax
    property string infoText: TranslationsModel.getDefineLocalize(AppPHEVModel.popupInfoText)
    property var textWidths: [594, 888, 1176]

    Item{
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: ConstantModel.SCREEN_HEIGHT //20170617001_Add Begin: hide status bar when popup is showing
        Rectangle{
            width: AppHomeModel.isShowingSSOSD ? ConstantModel.SCREEN_WIDE_WIDTH : parent.width
            height: parent.height
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: 0.7
            MouseArea{
                anchors.fill: parent
            }
        }

        QPopupAnimationItem{
            id: rec_parent
            //color: "transparent"
            anchors.centerIn: parent
            width: parent.width
            height: ConstantModel.CONTENT_WITH_MENUBAR_AREA_HEIGHT
            QVerticalButton{
                id: idBG
                btnHeight:  297 + (idTxt.lineCount-1)*45
                topImages: bgImages[0]
                middleImages: bgImages[1]
                botImages: bgImages[2]
                anchors.centerIn: parent

                Q_ThemeImage{
                    id: idIc
                    anchors.top: parent.top
                    anchors.topMargin: 27
                    themeSource: defineModel.co_ic_info
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                QText{
                    id: idTxt
                    text: infoText
                    anchors.verticalCenter: idIc.bottom
                    anchors.verticalCenterOffset: 42+(lineCount-1)*45/2
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: textWidths[popupType]
                    lineHeight: 45
                    lineHeightMode: Text.FixedHeight
                    horizontalAlignment: Text.AlignHCenter
                }
                Item{
                    width: 948
                    height: 78
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    QEvButtonBox {
                        id: buttonYes
                        width: parent.width
                        height: parent.height
                        labelSize: 36
                        //                    labelColor: ConstantModel.GENERAL_COLOR_BRIGHT_GREY
                        label: TranslationsModel.STR_HOME_YES
                        imagePattern: "general/co_btn_bottom"
                        onReleased: {
                            rec_parent.startCloseAnimation()
                        }
                    }
                }
            }

            onClosePopupFinish:
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_OK)
            }
        }
    }

    Timer {
        id: timer
        interval: 20
        running: false
        onTriggered: {
            rec_parent.startOpenAnimation()
        }
    }

    Component.onCompleted:
    {
        timer.start()
    }
}

