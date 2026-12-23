import "../components/common"
import "../components/subcomponent/ev/MainScreen"
import "../components/subcomponent/phev/MainScreen"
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

    /******************************************  UI **********************************************/
    Rectangle{
        anchors.fill: parent
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_PLUGIN_HYBRID
    }

    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent

        QHMI_PHEV_MainScreenStationMap{
            id: mapID
            x: 15
            y: 189

            onReleased: {
                console.log("[3]logNavi: " + AppPHEVModel.naviExist)
                if(AppPHEVModel.naviExist){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI)
                }else
                {
                    AppPHEVModel.popupInfoText = "STR_EV_NAVI_NOT_AVAILABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
            }
        }

        QHMI_PHEV_MainScreenEnergyInfo{
            id: idEnergyInfo
            anchors.left: mapID.right
            anchors.top: mapID.top
            anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?15:10

            onReleased: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYINFO_MAIN)
            }
        }

        QHMI_PHEV_MainScreenScheduling {
            id: idScheduling
            anchors.left: idEnergyInfo.right
            anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?15:10
            anchors.top: mapID.top

            onReleased: {
                if((AppPHEVModel.timeValid && (1 === AppPHEVModel.HcuRdy)) || (1 === AppPHEVModel.obcReady))
                {
                    AppPHEVModel.leftType = APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_SCHEDULING_MAIN);
                }
                else {
                        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
            }
        }

        QHMI_PHEV_MainScreenECODriving {
            id: idEcoDriving
            /************************************ PROPERTIES ************************************/
            anchors.top: mapID.top
            anchors.left: idScheduling.right
            anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?15:10
            /************************************ SIGNALS ************************************/

            /************************************ UI ************************************/

            /************************************ FUCNTIONS ************************************/
            onReleased: {
                AppPHEVModel.leftType = APPENUMS.E_PHEV_LEFT_ECO
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ECODRIVING)
            }
        }

        QHMI_PHEV_MainScreenEnergyFlow {
            id: idEnergyFlow
            /************************************ PROPERTIES ************************************/
            anchors.top: idEcoDriving.bottom
            anchors.topMargin: 10
            anchors.left: idEcoDriving.left

            /************************************ SIGNALS ************************************/
            onReleased: {
                console.log("PHEV EnergyFlow")
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
            }

            /************************************ UI ************************************/

            /************************************ FUCNTIONS ************************************/
        }
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("phev_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
                                        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                     ]})
    }
}
