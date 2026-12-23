import "../components/common"
import "../components/subcomponent/hev/MainScreen"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

QRootScreen{
    id: root
    focus: isOnTop
    width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?ConstantModel.SCREEN_FULL_WIDTH:ConstantModel.SCREEN_NORMAL_WIDTH
    height: ConstantModel.SCREEN_HEIGHT

    property int _saveIdQml
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    readonly property int contentTopMargin: 59//30+27+2

    /******************************************  UI **********************************************/
    Rectangle{
        anchors.fill: parent
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_HYBRID
    }


    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent

        QHMI_HEV_MainScreenFuelEconomy{
            id: fuelEconomy
            /************************************ PROPERTIES ************************************/
            y: 189
            x: 15
            /************************************ SIGNALS ************************************/
            onReleased: {
                if(AppPHEVModel.IGNControl || 1 == AppPHEVModel.Hcu_HevRdy
                        || AppPHEVModel.listAvgFCI.length > 0 || AppPHEVModel.listAvgMGPwr.length > 0)
                {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_HEV_FUEL_ECONOMY_MAIN);
                }else
                {
                    AppPHEVModel.popupInfoText = "STR_EV_USE_FEATURE_HELP"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
            }
            /************************************ UI ************************************/

            /************************************ FUCNTIONS ************************************/

        }

        QHMI_HEV_MainScreenEnergyFlow{
            id: energyFlow
            /************************************ PROPERTIES ************************************/
            y: 189
            anchors.left: fuelEconomy.right
            anchors.leftMargin: 12
            /************************************ SIGNALS ************************************/

            onReleased: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN);
            }

            /************************************ UI ************************************/

            /************************************ FUCNTIONS ************************************/
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("hev_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
                                        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                     ]})
    }
}

