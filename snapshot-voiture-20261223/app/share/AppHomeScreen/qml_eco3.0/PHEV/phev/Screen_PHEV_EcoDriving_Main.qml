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
    width: DEVICE_WIDTH === 1920 ? 1920 : 1280
    height: DEVICE_HEIGHT
    focus: isOnTop

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property int anyItemChecked: 0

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
        title: AppPHEVModel.isDeleteHistory === 2 ? (TranslationsModel.STR_EV_DELETE_HISTORY + " (" + anyItemChecked +")") : TranslationsModel.STR_EV_ECO_DRIVING
    }

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    QGeneral_ScreenAnimationItem{
        id: animationRight
        startX: _right.width
        target: _right // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent
        QHMI_PHEV_Contain_Left {
            id : _left
            x : 0

            y : 180
            visible: AppPHEVModel.isDeleteHistory !== 2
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

                onSourceChanged: {
                    animationRight.startAnimation()
                }
            }
        }

        QContainRightGuideText{
            id: guideText
            y: 180
            label:
            {
                switch(AppPHEVModel.phev_ecoCurrentIndex)
                {
                case 1:
                default:
                    return TranslationsModel.STR_EV_DRIVING_HISTORY_HELP
                }
            }
            visible: isWideScreen && (AppPHEVModel.phev_ecoCurrentIndex === 1)
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("phev_ecodriving_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return AppPHEVModel.isDeleteHistory === 1 ?
                    ((AppPHEVModel.ecodrivingHistory.length > 0 && AppPHEVModel.isDeleteHistory === 1) ?
                         [
                             {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: true},
                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                         ] :
                         [
                             {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: false},
                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                         ])
                  :[{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
    }
}
