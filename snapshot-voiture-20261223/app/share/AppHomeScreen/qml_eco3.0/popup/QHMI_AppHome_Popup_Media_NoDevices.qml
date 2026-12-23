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
    property int _OSD_ID: 5
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing

    Item {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : DEVICE_HEIGHT - 90

        MouseArea {
            anchors.fill: parent
        }
        Rectangle {
            anchors.fill: parent
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
        }
        QPopupAnimationItem {
            id: rec_parent
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
            }
            width: 972
            height: recparentHeight()
            QVerticalButton{
                id: popup_background
                btnWidth: parent.width
                btnHeight: parent.height
                topImages: [defineModel.co_bg_popup_mid_t]
                middleImages: [defineModel.co_bg_popup_mid_m]
                botImages: [defineModel.co_bg_popup_mid_b]
            }
            Q_ThemeImage{
                x: 452
                y: 27
                themeSource: defineModel.co_ic_info
            }
            QText {
                id : textNotice
                horizontalAlignment: Text.Center
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: ConstantModel.FONT_SIZE_39
                color: HomeThemeHelper.normalTextColor
                wrapMode: Text.Wrap
                width: 888
                verticalAlignment: Text.AlignVCenter
                text: TranslationsModel.STR_HOME_OSD_CONNMEDIA
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
            }
            Item{
                width: 936 //(972 - 12 - 12 - 12)
                height: 78
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.bottom: rec_parent.bottom
                anchors.bottomMargin: 12
                anchors.horizontalCenter: parent.horizontalCenter
                QHorizontalButton {
                    id: buttonOk
                    btnWidth: parent.width
                    btnHeight: parent.height
                    icons: ["","",""]
                    leftImages: [defineModel.co_btn_bottom_l_n,defineModel.co_btn_bottom_l_p]
                    middleImages: [defineModel.co_btn_bottom_m_n,defineModel.co_btn_bottom_m_p]
                    rightImages: [defineModel.co_btn_bottom_r_n,defineModel.co_btn_bottom_r_p]
                    mirror:false
                    txtColor: HomeThemeHelper.normalTextColor
                    labelSize: ConstantModel.FONT_SIZE_39
                    labelFont: "HKMC_FONT_R"
                    onButtonClicked: {
                        rec_parent.startCloseAnimation()
//                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, _OSD_ID);
                    }
                }
                QText {
                    font.pixelSize: ConstantModel.FONT_SIZE_39
                    color: HomeThemeHelper.normalTextColor
                    anchors.centerIn: parent
                    text: TranslationsModel.STR_HOME_OK
                }
            }
            onClosePopupFinish: QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, _OSD_ID);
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

    function recparentHeight(){
        // check number of content lines
        if (textNotice.lineCount === 1) return 297
        else if (textNotice.lineCount === 2) return 342
        else return 387
    }
}
