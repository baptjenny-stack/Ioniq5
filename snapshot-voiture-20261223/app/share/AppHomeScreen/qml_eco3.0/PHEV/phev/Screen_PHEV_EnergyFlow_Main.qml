import "../components/common"
import "../components/common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import QtGraphicalEffects 1.0

QSubScreenCenter{
    id: root
    y: ConstantModel.MENU_BAR_HEIGHT

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    readonly property int  flowMode             :  AppPHEVModel.flowMode

    readonly property var _TABLE_FLOW_MODE:
    [
        TranslationsModel.STR_PHEV_IDLE_MODE,
        TranslationsModel.STR_PHEV_IDLE_MODE,
        TranslationsModel.STR_PHEV_ELECTRIC_MODE,
        TranslationsModel.STR_PHEV_HYBRID_MODE,
        TranslationsModel.STR_PHEV_ENGINE_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        TranslationsModel.STR_PHEV_ENGINE_BRAKE_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        TranslationsModel.STR_PHEV_CHARGING_MODE,
        "",
        "",
        "",
        TranslationsModel.STR_PHEV_IDLE_MODE,
    ]


    screenTitle: TranslationsModel.STR_PHEV_ENERGY_FLOW
    //screenIco: defineModel.ev_ic_title_flow

    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent

       QText{
           id: idMode
           anchors.left: parent.left
           anchors.leftMargin: 107
           anchors.verticalCenter: parent.top
           anchors.verticalCenterOffset: 137
           width: 386
           fontSize: ConstantModel.FONT_SIZE_38
           horizontalAlignment: Text.AlignLeft
           text: _TABLE_FLOW_MODE[root.flowMode]
       }

       QEnergyFlowItem
       {
           id: idFlow
           anchors
           {
               left: parent.left
               leftMargin: isWideScreen ? 245 : 38
               top: parent.top
               topMargin: 69
           }
       }

       Glow {
           anchors.fill: idFuelEngine
           radius: 6
           samples: 12
           color: "#000000"
           source: idFuelEngine
           spread: 0.69
           opacity: 0.55
       }

       QText{
           id: idFuelEngine
           anchors.left: parent.left
           anchors.leftMargin: isWideScreen ? 344 : 137
           anchors.top: parent.top
           anchors.topMargin: 411
           width: 230
           fontSize: ConstantModel.FONT_SIZE_30
           horizontalAlignment: Text.AlignHCenter
           text: TranslationsModel.STR_PHEV_FUEL_ENGINE
       }


       Glow {
           anchors.fill: idElectricMotor
           radius: 6
           samples: 12
           color: "#000000"
           source: idElectricMotor
           spread: 0.69
           opacity: 0.55
       }

       QText{
           id: idElectricMotor
           anchors.left: idFuelEngine.right
           anchors.leftMargin: isWideScreen ? 271 : 191
           anchors.top: idFuelEngine.top
           width: 230
           fontSize: ConstantModel.FONT_SIZE_30
           horizontalAlignment: Text.AlignHCenter
           text: TranslationsModel.STR_PHEV_ELECTRIC_MOTOR
       }

       QText{
           id: idBattery
           anchors.left: idElectricMotor.right
           anchors.leftMargin: isWideScreen ? 271 : 231
           anchors.top: idFuelEngine.top
           width: 230
           fontSize: ConstantModel.FONT_SIZE_30
           horizontalAlignment: Text.AlignHCenter
           text: TranslationsModel.STR_EV_BATTERY
       }

       QText{
           id: idWheel
           anchors.horizontalCenter: idFuelEngine.right
           anchors.horizontalCenterOffset: isWideScreen ? 136 : 97
           anchors.verticalCenter: idFuelEngine.top
           anchors.verticalCenterOffset: 172
           fontSize: ConstantModel.FONT_SIZE_30
           horizontalAlignment: Text.AlignHCenter
           text: TranslationsModel.STR_PHEV_WHEEL
       }

    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("phev_energyInfo_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
    }
}
