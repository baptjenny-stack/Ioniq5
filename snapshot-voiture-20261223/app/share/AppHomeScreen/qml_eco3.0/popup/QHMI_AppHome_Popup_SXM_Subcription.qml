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
    property string sxmRadioStatus: (AppHomeModel.sxmRadioStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmSportStatus: (AppHomeModel.sxmSportStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmTrafficStatus: (AppHomeModel.sxmTrafficStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmFuelPriceStatus: (AppHomeModel.sxmFuelPriceStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmWeatherStatus: (AppHomeModel.sxmWeatherStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmMovieStatus: (AppHomeModel.sxmMovieStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmStockStatus: (AppHomeModel.sxmStockStatus === 1)? "Subscribed" : "Unsubscribed"
    property string sxmAGWStatus: (AppHomeModel.sxmAGWStatus === 1)? "Subscribed" : "Unsubscribed"
    readonly property int _GROUP_BTN_YES: 1
    readonly property int _GROUP_BTN_NO: 2
    readonly property int _OSD_ID: 20
    property int numberItemToAdd: 0
    property bool clickYesBtn: false
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing
    Item {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : DEVICE_HEIGHT - 90
        MouseArea {
            anchors.fill: parent
        }
        Rectangle {
            id: rec
            anchors.fill: parent
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
        }
        QPopupAnimationItem {
            id: rec_parent
            anchors.centerIn: parent
            width: 972
            height: textInfo.contentHeight + 94 + ico.height + btnArea.height//342 - 45
            Item{
                id: rect
                width: parent.width
                Q_ThemeImage{
                    id: top_image
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mid_t
                }
                Q_ThemeImage{
                    id: mid_image
                    fillMode: Image.TileVertically
                    verticalAlignment: Image.AlignTop
                    anchors.top: top_image.bottom
                    width: sourceSize.width
                    height: rec_parent.height - top_image.height - bot_image.height
                    themeSource: defineModel.co_bg_popup_mid_m
                }
                Q_ThemeImage {
                    id: bot_image
                    anchors.top: mid_image.bottom
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_popup_mid_b
                }
            }
            Q_ThemeImage{
                id: ico
                x: 452
                y: 27
                themeSource: defineModel.co_ic_question
            }
            QText{
                id: textInfo
                x: 70
                anchors.top: ico.bottom; anchors.topMargin: 42 - 25/2
                width: 888
                font.pixelSize: 25
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
                anchors.horizontalCenter: parent.horizontalCenter
                text: "SXM Radio: " + sxmRadioStatus +
                      "\nSXM Traffic: " + sxmTrafficStatus +
                      "\nSXM Weather: " + sxmWeatherStatus +
                      "\nSXM Sports: " + sxmSportStatus +
                      "\nSXM Fuel Price: " + sxmFuelPriceStatus +
                      "\nSXM AGW: " + sxmAGWStatus +
                      "\nRadio ID : " + AppHomeModel.sxmRadioID +
                      "\nCall(800) 643-2112" + AppHomeModel.sxmPhone + " to enable Services."
            }
            Item{
                id: btnArea
                width: 468
                height: 78
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.bottom: rec_parent.bottom
                anchors.bottomMargin: 12
                QHMI_ToggleButton {
                    id: buttonYes
                    width: parent.width
                    height: parent.height
                    labelSize: 36
                    labelColor: HomeThemeHelper.normalTextColor
                    label: TranslationsModel.STR_HOME_YES
                    onBtnRelease:
                    {
                        root.clickYesBtn = true
                        rec_parent.startCloseAnimation()
                    }
                }
            }
            Item{
                width: 468
                height: 78
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.bottom: rec_parent.bottom
                anchors.bottomMargin: 12
                QHMI_ToggleButton{
                    id: buttonCall
                    width: parent.width
                    height: parent.height
                    labelSize: 36
                    labelColor: HomeThemeHelper.normalTextColor
                    label: TranslationsModel.STR_HOME_POPUP_CALL
                    onBtnRelease: {
                        root.clickYesBtn = false
                        rec_parent.startCloseAnimation()
                    }
                }
            }
            onClosePopupFinish: {
                if(root.clickYesBtn) {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, _OSD_ID);
                }
                else {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_CALL_SXM);
                }
            }
        }
    }
    Connections {
        target: AppHomeModel
        onIsDisplayOffChanged: {
            if (AppHomeModel.popupSXM) {
                if (AppHomeModel.isDisplayOff) {
                    if (_timer.running)
                        _timer.stop()
                }
                else {
                    _timer.start()
                }
            }
        }
    }

    Timer{
        id: _timer
        interval: 10000
        repeat: false
        running: true
        onTriggered: {
            root.clickYesBtn = true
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

    Component.onCompleted: {
        timer.start()
        AppHomeModel.popupSXM = true;
    }
    Component.onDestruction: {
        AppHomeModel.popupSXM = false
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


