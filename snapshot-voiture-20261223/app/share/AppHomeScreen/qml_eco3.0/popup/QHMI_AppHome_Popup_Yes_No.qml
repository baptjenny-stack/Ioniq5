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
            height: 297 + ((textInfo.lineCount - 1) * 45)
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
                text: getDescription()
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
                    label: TranslationsModel.STR_HOME_YES            //20170717003
                    onBtnRelease: {
                        if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_YES_NO_OPTION_CM_ESC) {
                            //don't apply animation for E_POPUP_YES_NO_OPTION_CM_ESC
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK,ConstantModel.CONST_POSITION_ESC);
                        } else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_CUSTOM_MODE) {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
                        } else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_DEFAULT_HOME_MENU) {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
                        } else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_DEFAULT_SETTING_MENU) {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
                        }
                        else {
                            root.clickYesBtn = true
                            rec_parent.startCloseAnimation()
                        }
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
                    label: TranslationsModel.STR_HOME_NO   //20170717003
                    onBtnRelease: {
                        root.clickYesBtn = false
                        rec_parent.startCloseAnimation()
                    }
                }
            }
            onClosePopupFinish: {
                if(root.clickYesBtn) {
                    if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_YES_NO_OPTION_CM_ESC){
                        //don't apply animation for E_POPUP_YES_NO_OPTION_CM_ESC
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK,ConstantModel.CONST_POSITION_ESC);
                    }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_CUSTOM_MODE){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
                    }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_VALET_MODE_PRE_SELL){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_VALET_MODE_POPUP)
                    }else{
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
                    }
                }
                else {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_NO_BUTTON_CLICK);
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
        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_POPUP_YES_BUTTON_CLICK);
    }
    function getDescription(){
        if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_YES_NO_OPTION_CM_ESC){
            return TranslationsModel.STR_N_MODE_OFF_THE_ESC;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_GFORCE){
            return TranslationsModel.STR_N_MODE_G_FORCE_HISTORY;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_TURBO){
            return TranslationsModel.STR_N_MODE_TURBO_BOOST_HISTORY;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_TORQUE){
            return TranslationsModel.STR_N_MODE_TORQUE_HISTORY;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_POWER){
            return TranslationsModel.STR_N_MODE_POWER_HISTORY;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_DUAL_GAUGES){
            return TranslationsModel.STR_N_MODE_POPUP_DUAL_GAUGES_HISTORY_RESET_QUESTION;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_GAUGE_HISTORY){
            return TranslationsModel.STR_N_MODE_RESET_GAUGE_HISTORY;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_CUSTOM_MODE){
            return TranslationsModel.STR_N_MODE_CUSTOM_SETTINGS
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_VALET_MODE_PRE_SELL)
        {
            if(AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC)
            {
                return TranslationsModel.STR_PROVISION_TEXT_UVO_NOT_ACTIVE_ACTIVATE_NOW
            }
            else
            {
                return TranslationsModel.STR_PROVISION_TEXT_BLUELINK_NOT_ACTIVATED_ACTIVATE_NOW
            }
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_AA_ICON_ENABLE){
            return "Android Auto has been disconnected. Reconnect to it?"
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_PUP_TELE_PRIVATE_MODE){
            if(AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC)
            {
                return TranslationsModel.STR_HOME_POP_TEXT_PRIVATE_MODE_UVO
            }
            else if(AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC)
            {
                return TranslationsModel.STR_HOME_POP_TEXT_PRIVATE_MODE_BLUELINK
            }else{
                return TranslationsModel.STR_HOME_POP_TEXT_PRIVATE_MODE_GENESIS
            }
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_YES_NO_SWITCH_MODE){
            return TranslationsModel.STR_PROFILE_POP_CHANGE_USERMODE
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_DEFAULT_HOME_MENU){
            return TranslationsModel.STR_HOME_RESET_MENU;
        }else if(AppHomeModel.popupYesNoType === AppHome_Enum.E_POPUP_RESET_DEFAULT_SETTING_MENU){
            return TranslationsModel.STR_HOME_RESET_MENU;
        }else{
            return ""
        }
    }
}


