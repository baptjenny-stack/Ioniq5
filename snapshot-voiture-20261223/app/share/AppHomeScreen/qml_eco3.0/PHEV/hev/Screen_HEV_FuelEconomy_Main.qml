import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/subcomponent/hev/FuelEconomy"

QRootScreen {
    /********************************************************************************************
      ID
      *******************************************************************************************/
    id: root
    width: isWideScreen ? 1920 : 1280
    height: 720

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    Rectangle {
        id: _bgMain
        width: isWideScreen ? 1920 : 1280
        height: 720
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    Rectangle {
        id: _bgEV
        y : 180
        width: isWideScreen ? 1920 : 1280
        height: 540
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    //****************************************** TopBar ******************************************
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_FUEL_ECONOMY
    }

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
        id: contentArea
        anchors.fill: parent
        QHMI_HEV_Fuel_Economy{
            id: fuelEconomy
            y: 181
            x: 0
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("Screen_HEV_FuelEconomy_Main.qml onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
    }
}
