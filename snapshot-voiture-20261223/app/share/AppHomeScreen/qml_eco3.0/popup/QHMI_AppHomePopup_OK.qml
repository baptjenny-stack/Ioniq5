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
    readonly property int _OSD_ID: 6
    readonly property int _POPUP_MIN: 0
    readonly property int _POPUP_MID: 1
    readonly property int _POPUP_MAX: 2
    property bool isSysPopupShowing: AppHomeModel.sysPopupShowing

    Item {
        width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED && AppHomeModel.currentHomeAdvancedPageIdx === 0) ? DEVICE_HEIGHT : DEVICE_HEIGHT - 90
        MouseArea {
            anchors.fill: parent
            onPressed:
            {
                rec_parent.startCloseAnimation()
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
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
            width: getPopupWidth()
            height: recparentHeight()
            QVerticalButton{
                id: popup_background
                btnWidth: parent.width
                btnHeight: parent.height
                topImages: getTopImage()
                middleImages: getMiddleImage()
                botImages: getBottomImage()
                MouseArea
                {
                    anchors.fill: parent
                    enabled: true
                }
            }
            Q_ThemeImage{
                x: getIconX()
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
                width: getPopupWidth() - 84
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
                verticalAlignment: Text.AlignVCenter
                text:  getDescription()
            }

            Item{
                width: getPopupWidth() - 24
                height: ConstantModel.APP_HOME_POPUP_BUTTON_HEIGHT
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
                    mirror: false
                    txtColor: HomeThemeHelper.normalTextColor
                    labelSize: ConstantModel.FONT_SIZE_39
                    labelFont: "HKMC_FONT_R"
                    onButtonClicked: {
                        rec_parent.startCloseAnimation()
                    }
                }
                QText {
                    font.pixelSize: ConstantModel.FONT_SIZE_39
                    color: HomeThemeHelper.normalTextColor
                    anchors.centerIn: parent
                    text: TranslationsModel.STR_HOME_OK
                }
            }
            onClosePopupFinish: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP, _OSD_ID)
            }
        }
    }

    Component.onCompleted: {
        rec_parent.startOpenAnimation()
        console.log("isFullMode = " + AppHomeModel.isFullMode)
        console.log("isWideScr = " + AppHomeModel.isWideScr)
        console.log("parent.width = " + root.width)
        console.log("parent.height = " + root.height)
    }

    Component.onDestruction: {
        if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VEHICEL_POWER_ADVANCE ||
           AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_STARTING_VEHICLE){
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_IGN_POPUP)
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

    function getPopupType(){
        switch (AppHomeModel.popupOkType){
        case AppHome_Enum.E_POPUP_CONNECTIVITY:
            return _POPUP_MAX
        default:
            return _POPUP_MID
        }
    }
    function getPopupWidth(){
        if (getPopupType() === _POPUP_MIN) return ConstantModel.APP_HOME_POPUP_WIDTH_MIN
        else if (getPopupType() === _POPUP_MID) return ConstantModel.APP_HOME_POPUP_WIDTH_MID
        else return ConstantModel.APP_HOME_POPUP_WIDTH_MAX
    }
    function getTopImage(){
        if (getPopupType() === _POPUP_MIN) return [defineModel.co_bg_popup_mini_t]
        else if (getPopupType() === _POPUP_MID) return [defineModel.co_bg_popup_mid_t]
        else return [defineModel.co_bg_popup_max_t]
    }
    function getMiddleImage(){
        if (getPopupType() === _POPUP_MIN) return [defineModel.co_bg_popup_mini_m]
        else if (getPopupType() === _POPUP_MID) return [defineModel.co_bg_popup_mid_m]
        else return [defineModel.co_bg_popup_max_m]
    }
    function getBottomImage(){
        if (getPopupType() === _POPUP_MIN) return [defineModel.co_bg_popup_mini_b]
        else if (getPopupType() === _POPUP_MID) return [defineModel.co_bg_popup_mid_b]
        else return [defineModel.co_bg_popup_max_b]
    }
    function getIconX(){
        return (getPopupWidth() - 68)/2
    }
    // get rectange area height
    function recparentHeight(){
        // check number of content lines
        if (textNotice.lineCount == 1) return ConstantModel.APP_HOME_POPUP_1LINE_HEIGHT
        else if (textNotice.lineCount == 2) return (ConstantModel.APP_HOME_POPUP_1LINE_HEIGHT + ConstantModel.APP_HOME_POPUP_TEXT_LINE_SPACING)
        else if (textNotice.lineCount==3) return (ConstantModel.APP_HOME_POPUP_1LINE_HEIGHT + 2*ConstantModel.APP_HOME_POPUP_TEXT_LINE_SPACING)
        else if(textNotice.lineCount==4)  return (ConstantModel.APP_HOME_POPUP_1LINE_HEIGHT + 3*ConstantModel.APP_HOME_POPUP_TEXT_LINE_SPACING)
        else return (ConstantModel.APP_HOME_POPUP_1LINE_HEIGHT + 4*ConstantModel.APP_HOME_POPUP_TEXT_LINE_SPACING)
    }

    function getDescription(){
        console.log("[3] getDescription")
        console.warn(AppHomeModel.popupOkType)
        console.warn(AppHomeModel.buyerType)
        if( AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_CONNECTIVITY){
            return TranslationsModel.STR_HOME_POP_CANNOT_CHANGE_USB
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VEHICEL_VCUREADY){
            return TranslationsModel.STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE  //STR_HOME_POPUP_VEHICLE_CONTROLLER_ISNOT_READY
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_SETUP_VEHICLE_IGN1_WAIT_ONLY){
            return TranslationsModel.STR_HOME_POPUP_WARNING  //STR_HOME_POPUP_VEHICLE_CONTROLLER_ISNOT_READY
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_NO_MEDIA_FILE){
            return TranslationsModel.STR_HOME_OSD_CONNMEDIA
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VEHICEL_POWER_ADVANCE){
            return TranslationsModel.STR_N_MODE_FEATURE_AFTER_STARTING
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_W_PHONE_SMS_POP_I008){
            return TranslationsModel.STR_HOME_NOT_AVAILABLE_RECORDING
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_SML_DRIVING){
            return TranslationsModel.STR_HOME_POP_TRY_AGAIN_PARKING_VEHICLE
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_CUSTOM_MODE_INIT){
            return TranslationsModel.STR_HOME_CUSTOM_MODE_INIT
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_EXISTS_CUSTOM_MODE){
            return TranslationsModel.STR_HOME_EXISTS_CUSTOM_MODE
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_STARTING_VEHICLE) {
            return (AppHomeModel.ecoType !== AppHome_Enum.E_ECO_EV_TYPE ? TranslationsModel.STR_HOME_POP_STARTING_VEHICLE_NORMAL : TranslationsModel.STR_HOME_POP_STARTING_VEHICLE)
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_ERROR_SPEED_VALUE) {
            return TranslationsModel.STR_HOME_ERROR_SPEED_VALUE
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_ERROR_SET_VALUE) {
            return TranslationsModel.STR_N_MODE_NOT_SAVED_AGAIN_LATER
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_RESET_SUCCESS_CM_VALUE){
            return TranslationsModel.STR_N_MODE_HIS_RESET
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_NO_MEDIA_FILE_MOUNTED){
            return TranslationsModel.STR_HOME_MESSAGE_NOMEDIAFILES
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_NO_SUPPORTS_MESSAGE){
            return TranslationsModel.STR_HOME_NO_SUPPORTS_MESSAGE
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VALET_MODE_ClEAN){
            return (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC? TranslationsModel.STR_PROVISION_ADDITIONAL_SETUP_REQUIRED_CONTACT_CENTER_KIA : TranslationsModel.STR_PROVISION_ADDITIONAL_SETUP_REQUIRED_CONTACT_CENTER_HMC)
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VALET_MODE_ACTIVATED){
            return (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC?TranslationsModel.STR_PROVISION_TEXT_UVO_NOT_ACTIVATE_CONTACT_KIA_CUSTOMER_ASSISTANCE_1_877_542_2886 : TranslationsModel.STR_PROVISION_TEXT_BLUELINK_NOT_ACTIVATE_CONTACT_HYUNDAI_CUSTOMER_ASSISTANCE_1_844_258_5656)
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_N_MODE_NAVIGATION_CLUSTER){
            return TranslationsModel.STR_N_MODE_NAVIGATION_CLUSTER
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_LAUNCH_CONTROL_ACTIVATE_FAIL){
            return TranslationsModel.STR_N_MODE_L_CONTROL_ACTIVATE_FAIL
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VALET_CONTACT_EXPIRED){
            return ((AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC) ? TranslationsModel.STR_PROVISION_POPUP_REQ_KIA_CONTACT : TranslationsModel.STR_PROVISION_POPUP_REQ_HYUNDAI_CONTACT)
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_SERVICE_PHONE_OFF){
            if(AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC)
            {
                return TranslationsModel.STR_HOME_POP_TEXT_SERVICE_OFF_PRIVATE_MODE_UVO
            }
            else
            {
                return TranslationsModel.STR_HOME_POP_TEXT_SERVICE_OFF_MODE_BLUELINK
            }
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_VALET_TMS_SERVICE_OFF){
            if(AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC)
            {
                return TranslationsModel.STR_PROVISION_UVO_IS_NOT_ACTIVE
            }
            else
            {
                return TranslationsModel.STR_PROVISION_BLUE_LINK_IS_NOT_ACTIVE
            }
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_OK_TYPE_GIS_OFF_MODE_RU_FULL){
            if(AppHomeModel.region === AppHome_Enum.E_CountryVariantRussia)
            {
                return (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_HMC_RU_FULL : TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_KMC_RU_FULL)
            }
            else{
                return (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_HMC : TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_KMC)
            }
        }else if(AppHomeModel.popupOkType === AppHome_Enum.E_POPUP_OK_TYPE_GIS_OFF_MODE_RU_BASIC){
            if(AppHomeModel.region === AppHome_Enum.E_CountryVariantRussia)
            {
                return AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_HMC_RU_BASIC : TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_KMC_RU_BASIC
            }
            else
            {
                return AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_HMC_RU_BASIC : TranslationsModel.STR_PROVISION_TEXT_SUBSCRIPTION_SERVICE_STATUS_OFF_KMC_RU_BASIC
            }
        }else{
            return ""
        }
    }
}
