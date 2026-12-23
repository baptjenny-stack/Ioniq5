import QtQuick          2.0
import HMIEVENTS        1.0
import APPENUMS             1.0

Item {
    id: root
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: 640
    opacity: AppHomeModel.sysPopupShowing ? 0 : 1
    readonly property int _e_POPUP_TYPE_MINI: 0
    readonly property int _e_POPUP_TYPE_MIDDLE: 1
    readonly property int _e_POPUP_TYPE_MAX: 2

    property int popupType: _e_POPUP_TYPE_MINI
    property var bgImagesMini:[defineModel.co_bg_popup_mini_t, defineModel.co_bg_popup_mini_m, defineModel.co_bg_popup_mini_b]
    property var bgImagesMid: [defineModel.co_bg_popup_mid_t, defineModel.co_bg_popup_mid_m, defineModel.co_bg_popup_mid_b]
    property var bgImagesMax: [defineModel.co_bg_popup_max_t, defineModel.co_bg_popup_max_m, defineModel.co_bg_popup_max_b]
    property var bgImages: popupType == _e_POPUP_TYPE_MINI ? bgImagesMini : popupType == _e_POPUP_TYPE_MIDDLE ? bgImagesMid : bgImagesMax

    property var textWidths: [594, 888, 1176]
    property string infoText: "Info."
    property int timeExist: 3000
    property real opacityBg: 0.7
    property bool failPopupFlag: false


    signal closeRequested()

    QItem {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: 640
        Rectangle{
            id: bg1
            width: AppHomeModel.isShowingSSOSD ? ConstantModel.SCREEN_WIDE_WIDTH : parent.width
            height: parent.height
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: opacityBg
            MouseArea{
                anchors.fill: parent
                onClicked: {
                    if((AppPHEVModel.popupInfoText != "STR_EV_USE_FEATURE_AFTER_START" && AppPHEVModel.popupInfoText != "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE") | failPopupFlag){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        rec_parent.startCloseAnimation()
                    }
                }
            }
        }

        MouseArea{
            anchors
            {
                top: bg1.top
                topMargin: - ConstantModel.MENU_BAR_HEIGHT
                left: bg1.left
            }
            width: ConstantModel.SCREEN_FULL_WIDTH
            height: ConstantModel.MENU_BAR_HEIGHT
            onClicked: {
                if((AppPHEVModel.popupInfoText != "STR_EV_USE_FEATURE_AFTER_START" && AppPHEVModel.popupInfoText != "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE") | failPopupFlag){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    rec_parent.startCloseAnimation()
                }
            }
        }

        QPopupAnimationItem{
            id: rec_parent
            anchors.centerIn: parent
            width: parent.width
            height: ConstantModel.CONTENT_WITH_MENUBAR_AREA_HEIGHT
            QVerticalButton{
                id: idBG
                btnHeight:  204 + (idTxt.lineCount-1)*45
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
                MouseArea{
                    anchors.fill: parent
                }
            }

            onClosePopupFinish:
            {
                root.closeRequested()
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
        interval: timeExist
        running: false
        onTriggered: {
            console.log("closeTimer timeout")
            if(AppHomeModel.isAtOtherApp)
            {
                root.closeRequested()
            }
            else
            {
                rec_parent.startCloseAnimation()
            }
        }
    }

    Component.onCompleted:
    {
        timer.start()
        closeTimer.start()
    }
}
