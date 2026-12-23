import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/common/ev"
import "../components/subcomponent/ev/Setting"


QRootScreen {
    /********************************************************************************************
      ID
      *******************************************************************************************/
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    focus: isOnTop

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    // function
    function getImgType(){
        var imgType = ""
        if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SEDAN){
            imgType = "sedan"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_HATCH){
            imgType = "hatch"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SUV){
            imgType = "suv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_MPV){
            imgType = "mpv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_WAGON){
            imgType = "wagon"
        }else{
            imgType = ""
        }
        return imgType
    }

    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: defineModel.home_main_bg_01
        anchors.horizontalCenter: parent.horizontalCenter
    }

    //****************************************** TopBar ******************************************
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_EV_SETTINGS
    }

    Q_ThemeImage{
        id: shadowImgline
        themeSource: defineModel.co_bg_title_bar_shadow
        anchors.left: headerMenu.left
        anchors.top: headerMenu.bottom
        width: 1920
        height: 10
    }



    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent

        QHMI_Contain_Left {
            id : _left
            x : 0

            y : 180
        }

        Item {
            id: contentAreaRight
            x : 375
            y : 180
            width: 1545
            height: 540

            QHMI_Contain_Right {
                id : _right
                anchors.fill: parent
                source: _left.containSource
            }
        }

        QContainRightGuideText{
            id: guideText
            y: 180
            label:
            {
                switch(AppPHEVModel.EVSettingCurrentIndex)
                {
                case 0:
                    return TranslationsModel.STR_EV_SCHEDULED_LIMIT_HELP
                case 1:
                    return TranslationsModel.STR_EV_SCHEDULED_CURRENT_HELP
                default:
                    return ""
                }
            }
            visible: AppPHEVModel.EVSettingCurrentIndex !==2  && AppPHEVModel.EVSettingCurrentIndex !==3
        }
        Q_ThemeImage{
            id: batterry
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: sourceSize.height
            width: sourceSize.width
            visible: (AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_WINTER_MODE
                                      || AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_UTILITY_MODE
                                      || AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_BATTERY_CONDITIONING_MODE) /*show image guide when winter mode or Ulility mode, Battery condition mode*/
            themeSource: AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_WINTER_MODE ? defineModel.ev_bg_wintermode_img :
                         AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_UTILITY_MODE ? defineModel.ev_bg_utilitymode_img.replace("@", getImgType()) :
                         AppPHEVModel.EVSettingCurrentIndex === APPENUMS.E_EV_ECO3_BATTERY_CONDITIONING_MODE ? defineModel.ev_bg_conditioning_img.replace("@", getImgType()) : ""
            Q_ThemeImage{
                id: idTabLine
                anchors.left: parent.left
                anchors.top: parent.top
                width: sourceSize.width
                height: sourceSize.height
                themeSource: defineModel.co_bg_list_tabline
            }
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("ev_setting_main onCompleted!")
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppHomeModel.naviSupport ? [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_CHARGING_STATIONS      , label: TranslationsModel.STR_HOME_CHARGING_STATION_AU     , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]
                                                                                         :[
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]})
    }
}
