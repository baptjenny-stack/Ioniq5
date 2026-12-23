import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/common/ev"
import "../components/common/phev"
import "../components/subcomponent/ev/Setting"


QRootScreen {
    /********************************************************************************************
      ID
      *******************************************************************************************/
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    Rectangle {
        id: _bgMain
        width: DEVICE_WIDTH//AppHomeModel.isFullMode ? 1920 : 1280
        height: 720
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    Rectangle {
        id: _bgEV
        y : 180
        width: DEVICE_WIDTH//AppHomeModel.isFullMode ? 1920 : 1280
        height: 540
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    //****************************************** TopBar ******************************************
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_CHARGING_MANAGEMENT
    }

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent
        QHMI_PHEV_Contain_Left {
            id : _left
            x : 0

            y : 180

        }

        Item {
            id: contentAreaRight
            x : 375
            y : 180
            width: isWideScreen?1545:905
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
                switch(AppPHEVModel.chargeManCurrentIndex)
                {
                case 1:
                    return TranslationsModel.STR_EV_SCHEDULED_CURRENT_HELP
                case 0:
                default:
                    return AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_PHEV ? TranslationsModel.STR_PHEV_SC_DEPARTURE_TIME + "\n" + TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP_SETTING : TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP + " " + TranslationsModel.STR_EV_SCHEDULED_CHARGE_HELP_SETTING
                }
            }
            visible: isWideScreen
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("ev_scheduling_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
    }
}
