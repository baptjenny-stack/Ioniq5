import QtQuick          2.0
import HMIEVENTS        1.0
import AppClimateEnum       1.0
import AppHome_Enum 1.0
import "../PHEV/components"
import "../PHEV/components/common"
import "../PHEV/components/common/ev"
import "../component/common"
import "./Component"

QRootScreen{
    id: root
    y: 90
    width: (AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr) ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: ConstantModel.SCREEN_HEIGHT - 90 //20170617001_Add Begin: hide status bar when popup is showing
    readonly property int _e_POPUP_TYPE_MINI: 0
    readonly property int _e_POPUP_TYPE_MIDDLE: 1
    readonly property int _e_POPUP_TYPE_MAX: 2

    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int popupType: _e_POPUP_TYPE_MIDDLE
    property var bgImagesMini:[defineModel.co_bg_popup_mini_t, defineModel.co_bg_popup_mini_m, defineModel.co_bg_popup_mini_b]
    property var bgImagesMid: [defineModel.co_bg_popup_mid_t, defineModel.co_bg_popup_mid_m, defineModel.co_bg_popup_mid_b]
    property var bgImagesMax: [defineModel.co_bg_popup_max_t, defineModel.co_bg_popup_max_m, defineModel.co_bg_popup_max_b]
    property var bgImages: popupType == _e_POPUP_TYPE_MINI ? bgImagesMini : popupType == _e_POPUP_TYPE_MIDDLE ? bgImagesMid : bgImagesMax
    property string infoText: TranslationsModel.STR_N_MODE_CONTROLLER_ERROR
    property var textWidths: [594, 888, 1176]
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing

    Item {
        id: rec
        width: (AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr) ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: ConstantModel.SCREEN_HEIGHT - 90 //20170617001_Add Begin: hide status bar when popup is showing
        Rectangle{
            anchors.fill: parent
            color: ConstantModel.GENERAL_COLOR_BLACK
            opacity: ConstantModel.GENERAL_OPACITY_PERCENT_70
            MouseArea{
                anchors.fill: parent
                anchors.topMargin: -90
                onPressed:
                {
                    rec_parent.startCloseAnimation()
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
            }
        }
    }
    QPopupAnimationItem{
        id: rec_parent
        //color: "transparent"
        anchors.centerIn: rec
        width: rec.width
        height: 300//ConstantModel.CONTENT_WITH_MENUBAR_AREA_HEIGHT

        Q_VerticalButton{
            id: idBG
            btnHeight:  297 + (idTxt.lineCount-1)*45
            topImages: bgImages[0]
            middleImages: bgImages[1]
            botImages: bgImages[2]
            anchors.centerIn: parent

            MouseArea
            {
                anchors.fill: parent
                enabled: true
            }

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
                //width: textWidths[popupType]
                width: AppHomeModel.language === AppHome_Enum.E_LANGUAGE_DE ? 1000 : textWidths[popupType]
                wrapMode: Text.WordWrap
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
                    labelColor: HomeThemeHelper.normalTextColor
                    label: TranslationsModel.STR_EV_OK
                    imagePattern: "general/co_btn_bottom"
                    onReleased: {
                        rec_parent.startCloseAnimation()
                    }
                }
            }
        }

        onClosePopupFinish:
        {
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_SET_CAN_CLIMATE)
        }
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

