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
    height: 640 //20170617001_Add Begin: hide status bar when popup is showing
    opacity: AppHomeModel.sysPopupShowing ? 0 : 1
    MouseArea{
        anchors.fill: parent
    }

    Rectangle{
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: 640 //20170617001_Add Begin: hide status bar when popup is showing
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: 0.7
        MouseArea{
            anchors.fill: parent
            onClicked: {
                rec_parent.startCloseAnimation()
            }
        }

        MouseArea{
            anchors
            {
                top: prent.top
                topMargin: - ConstantModel.MENU_BAR_HEIGHT
                left: parent.left
            }
            width: ConstantModel.SCREEN_FULL_WIDTH
            height: ConstantModel.MENU_BAR_HEIGHT
            onClicked: {
                rec_parent.startCloseAnimation()
            }
        }

        QPopupAnimationItem{
            id: rec_parent
            //color: "transparent"
            anchors.centerIn: parent
            width: 678
            height: 204

            Rectangle{
                id: rect
                anchors.fill: parent
                color: "transparent"
                Q_ThemeImage{
                    id: top_image
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mini_t
                }

                Q_ThemeImage{
                    id: mid_image
                    fillMode: Image.TileVertically
                    verticalAlignment: Image.AlignTop
                    anchors.top: top_image.bottom
                    width: sourceSize.width
                    height: rec_parent.height - top_image.height - bot_image.height
                    themeSource: defineModel.co_bg_popup_mini_m
                }

                Q_ThemeImage {
                    id: bot_image
                    anchors.top: mid_image.bottom
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mini_b
                }

            }
            Q_ThemeImage{
                id: img
                x: 42 + 410 - 147
                y: 27
                //                anchors.horizontalCenter:  parent
                themeSource: defineModel.co_ic_info

            }
            Text{
                id: textInfo
                anchors.verticalCenter: img.bottom
                anchors.verticalCenterOffset: 42
                font.family: "HKMC_FONT_R"
                font.pixelSize: 39
                color: defineModel.TextColorNormal
                wrapMode: Text.WordWrap
                text: TranslationsModel.STR_EV_DELETED
                anchors.horizontalCenter: rec_parent.horizontalCenter
            }

            onClosePopupFinish: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_DELETED)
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

    Timer {
        id: closeTimer
        interval: 3000
        running: false
        onTriggered: {
            console.log("closeTimer timeout")
            rec_parent.startCloseAnimation()
        }
    }

    Component.onCompleted:
    {
        timer.start()
        closeTimer.start()
    }
}
