import QtQuick 2.1

import QtGraphicalEffects 1.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"


Rectangle {
    id: root
    //property string titleText : ""
    //height: ConstantModel.SCREEN_HEIGHT
    //color: ConstantModel.GENERAL_COLOR_BLACK_HMC
    color: HomeThemeHelper.normalTextColor//AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC ?  ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC

    property bool overlength: root.countWords(txtViewFunc.text) > 19
    property bool isDrivingRestriction:         AppHomeModel.drivingRestriction
    x: 0
    y: ConstantModel.MENU_BAR_Y
    height: DEVICE_HEIGHT - ConstantModel.MENU_BAR_Y
    width: AppHomeModel.isWideScr? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH

    property var optMenuModelData: AppHomeModel.manualMode === AppHome_Enum.APP_HOME_SETUP_MANUAL? [
                                                                                                       {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                       {indexOptItem: AppHome_Enum.E_OPT_SEARCH_FOR_SETTINGS,  label: TranslationsModel.STR_HOME_SEARCH_FOR_SETTINGS, isItemSelect: false, isEnabled: true}]
                                                                                                 : [
                                                                                                       {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                   ]
    QMenuBarSubmenu{
        id: headerMenu
        y: 0
        z: 1
        title: TranslationsModel.STR_HOME_MANUAL
        //visible: !isDrivingRestriction
        searchEnable: AppHomeModel.manualMode === AppHome_Enum.APP_HOME_SETUP_MANUAL? true : false
    }

    Q_ThemeImage {
        id: home_bg_image
        anchors.bottom: parent.bottom
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
        }
    Item {
        id: drivingLockoutTextContainer
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: parent.width
        height: 540
        QText {
            id: driving_lockout
            visible: isDrivingRestriction
            width: AppHomeModel.isWideScr? 1770 : 1130
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors {
                horizontalCenter: parent.horizontalCenter
                verticalCenter: parent.verticalCenter
                //verticalCenterOffset: 45
            }
            wrapMode: Text.WordWrap
            font.pixelSize: ConstantModel.APP_SETTING_FONT_SIZE_39
            color: HomeThemeHelper.normalContentTextColor
            text: TranslationsModel.STR_HOME_POP_TRY_AGAIN_DRIVING_VEHICLE
        }
    }
    Rectangle{
        id: contextArea
        visible: !isDrivingRestriction
        anchors.fill: parent
        color: "transparent"



        Rectangle {
            id: leftGuide
            color: "transparent"
            width:  ConstantModel.SCREEN_WIDTH

            anchors{
                left: parent.left
                top: parent.top
                bottom: parent.bottom
                topMargin: 90
            }
            //TExt Title
            QText {
                id: idManualSubTitle
                width: 1130//parent.width
                height: 128//qr_code_img.y
                anchors{
                    left: parent.left
                    leftMargin: 75
                }
                verticalAlignment: Text.AlignVCenter
                text: getTitle()
                color:  HomeThemeHelper.normalTextColor
                font.pixelSize: 42
                visible: AppHomeModel.manualMode !== AppHome_Enum.APP_MAIN_MANUAL_SCREEN
                //verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                textBold: true
            }
            //QRCODE
            QImage{
                id: qr_code_img
                width: sourceSize.width
                height: sourceSize.height
                source: getQRImage() === -1? ""
                                           : "image://AppHomeScreen/QRGenerator/" + AppHomeModel.region +"/" + AppHomeModel.language + "/" + getQRImage()
                anchors
                {
                    left: idManualDesc.left
                    leftMargin: -353
                    verticalCenter: idManualDesc.verticalCenter
                }
            }

            //Text manual description
            QText {
                id: idManualDesc
                width: 804
                height: AppHomeModel.manualMode !== AppHome_Enum.APP_MAIN_MANUAL_SCREEN ? 461 : 540
                anchors
                {
                    left: parent.left
                    leftMargin: 428
                    bottom: parent.bottom
                }
                text: TranslationsModel.STR_HOME_MANUAL_DESC.replace("app.",'app.\n')
                z: rightImage.z + 1
                verticalAlignment: Text.AlignVCenter
                color: HomeThemeHelper.normalTextColor
                wrapMode: Text.WordWrap
                // fontBold: false
                font.pixelSize:  ConstantModel.FONT_SIZE_39
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
            }
        }

        Q_ThemeImage {
            id: tabLine
            z:rightImage.z+1
            //height: ConstantModel.APP_SETTING_USM_MAIN_HEIGHT
            themeSource: defineModel.co_bg_list_tabline
            anchors {
                bottom: parent.bottom
                topMargin: 0
                left: parent.left; leftMargin: 1280
            }
        }
        /*----------------------Right GUide -----------------------------*/
        Rectangle{
            id: rightGuide
            width: 640
            height: 540
            visible: (!AppHomeModel.isWideScr) ? false : true
            anchors {
                left: parent.left
                leftMargin: 1280
                bottom: parent.bottom
            }
            color: "transparent"
            QText{
                id: txtViewFunc
                visible: false
                z: rightImage.z + 1
                width: 580
                anchors.horizontalCenter: parent.horizontalCenter
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                text: TranslationsModel.STR_HOME_MANUAL_DESC_2
                color: HomeThemeHelper.normalTextColor
                wrapMode: Text.WordWrap
                //fontBold: false
                font.pixelSize: ConstantModel.FONT_SIZE_30
                lineHeightMode: Text.FixedHeight
                lineHeight: 40
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: txtViewFunc.lineCount === 1 ? 40 : ((txtViewFunc.lineCount-1)*45/2+40)
            }

            Q_ThemeImage{
                id: rightImage
                anchors.fill:parent
                //visible: AppSettingModel.fullMode && AppSettingModel.isWideScreen
                visible: true
                themeSource: defineModel.set_bg_web_img
            }
            Component.onCompleted: {
                right_left_animation.startAnimation()
            }
        }
    }
    //get QR code
    function getQRImage() {
        var enum_Module = 0
        switch(AppHomeModel.manualMode) {
        case   AppHome_Enum.APP_HOME_SCREEN_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_HOME
            break;
        case AppHome_Enum.APP_HOME_ALL_MENU_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_ALL_MENU
            break;
        case AppHome_Enum.APP_FAVOURITES_MANUAL:
            enum_Module = AppHome_Enum.MODULE_HOME_FAV
            break;
        case AppHome_Enum.APP_DRIVING_INFO_MANUAL:
            enum_Module = AppHome_Enum.MODULE_HOME_DRV_INFO
            break;
        case   AppHome_Enum.APP_CLIMATE_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_CLIMATE
            break;
        case   AppHome_Enum.APP_EV_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_EV
            break;
        case   AppHome_Enum.APP_HEV_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_HEV
            break;
        case   AppHome_Enum.APP_PHEV_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_PHEV
            break;
        case AppHome_Enum.APP_INFORMATION_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_KIA_HYUNDAI_LIVE
            break;
        case AppHome_Enum.APP_HOME_SETUP_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_SETTING_MENU
            break;
        case AppHome_Enum.APP_REAR_CLIMATE_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_REAR_CLIMATE
            break;
        case AppHome_Enum.APP_DRIVER_TALK_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_DRIVER_TALK
            break;
        case AppHome_Enum.APP_QUIET_MODE_MANUAL :
            enum_Module = AppHome_Enum.MODULE_HOME_QUIET_MODE
            break;
        case AppHome_Enum.APP_MAIN_MANUAL_SCREEN:
            enum_Module = AppHome_Enum.MODULE_SETTING_MAIN_MANUAL
            break;
        case AppHome_Enum.APP_N_MODE_MANUAL:
            enum_Module = AppNModeModel.driveModeType === 0x03 || AppNModeModel.driveModeType === 0x04? -1 : AppHome_Enum.MODULE_HOME_N_MODE
            break;
        default:
            break;
        }
        console.log("[3] [CHECK Manual] ", enum_Module)
        return enum_Module
    }
    function getTitle() {
        var str_title = ""
        switch(AppHomeModel.manualMode) {
        case AppHome_Enum.APP_FAVOURITES_MANUAL: //case 0:
            str_title = TranslationsModel.STR_HOME_NAVI_FAVORITE
            break;
        case   AppHome_Enum.APP_CLIMATE_MANUAL : //case 1:
            str_title = TranslationsModel.STR_CLIMATE_TITLE
            break;
        case AppHome_Enum.APP_DRIVING_INFO_MANUAL: //case 2:
            str_title = TranslationsModel.STR_HOME_DRIVING_INFO
            break;
        case AppHome_Enum.APP_EV_MANUAL : //case 3:
            str_title = TranslationsModel.STR_EV_ELECTRIC_VEHICLE
            break;
        case AppHome_Enum.APP_HEV_MANUAL : //case 4:
            str_title = TranslationsModel.STR_HOME_HYBRID
            break;
        case AppHome_Enum.APP_PHEV_MANUAL : //case 5:
            str_title = TranslationsModel.STR_HOME_PLUGIN_HYBRID
            break;
        case AppHome_Enum.APP_HOME_SCREEN_MANUAL : //case 6:
            //str_title = TranslationsModel.STR_HOME_MENU
            str_title = TranslationsModel.STR_HOME_SCREEN //TBD
            break;
        case AppHome_Enum.APP_HOME_ALL_MENU_MANUAL : //case 7:
            str_title = TranslationsModel.STR_HOME_ALL_MENU
            break;
        case AppHome_Enum.APP_HOME_SETUP_MANUAL : //case 8:
            str_title = TranslationsModel.STR_HOME_SETUP
            break;
        case AppHome_Enum.APP_REAR_CLIMATE_MANUAL : //case 9:
            str_title = TranslationsModel.STR_CLIMETE_REAR_CLIMATE_CONTROL_TITME
            break;
        case AppHome_Enum.APP_INFORMATION_MANUAL : //case 10:
            str_title = AppHomeModel.region === AppHome_Enum.E_CountryVariantAustralia? TranslationsModel.STR_HOME_INFORMATION :
                                                                                        (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC? TranslationsModel.STR_HOME_HYUNDAI_LIVE : TranslationsModel.STR_HOME_KIA_LIVE)
            break;
        case AppHome_Enum.APP_DRIVER_TALK_MANUAL :
            str_title = TranslationsModel.STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK
            break;
        case AppHome_Enum.APP_QUIET_MODE_MANUAL :
            str_title = TranslationsModel.STR_HOME_QUIET_MODE
            break;
        case AppHome_Enum.APP_N_MODE_MANUAL:
            str_title = AppNModeModel.driveModeType === 0x03 || AppNModeModel.driveModeType === 0x04? "Performance Drive" : TranslationsModel.STR_HOME_N_MODE
            break;
        default:
            break;
        }
        return str_title
    }
    Component.onCompleted: {
        right_left_animation.startAnimation()
        right_left_animation_for_driving_text.startAnimation()
        AppHomeModel.screenNotSupportSS = true
        AppHomeModel.listOptMenu = Qt.binding(function(){return optMenuModelData})
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }

    }
    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contextArea
        opacityTarget: contextArea
    }
    QMainScreenAnimation {
        id: right_left_animation_for_driving_text
        positionTarget: drivingLockoutTextContainer
        opacityTarget: drivingLockoutTextContainer
    }
}


