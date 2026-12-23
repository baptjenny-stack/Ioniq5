import QtQuick 2.1
import "../../component/common"
import AppHome_Enum 1.0
import AppClimateEnum 1.0
import HMIEVENTS 1.0

QHMI_Button_new {
    id: root
    width: 150
    height: 150
    btnWidth: 150
    btnHeight: 150
    bgImage: air_clean.visible || air_clean_00.visible? [defineModel.clm_btn_circle_aircleaner_n, defineModel.clm_btn_circle_aircleaner_p, defineModel.clm_btn_circle_aircleaner_n, defineModel.clm_btn_circle_aircleaner_n] : ["", "", "", ""]
    property int airCleanType: appClimateModel.datcArClnSmblType
    property int airCleanColor: appClimateModel.datcArClnStepClr
    property bool isAirCleaningSupport: appClimateModel.isAirCleaningSupport

    function getAirCleanColor(color){
        var pathImage = ""

        if(color === 1){
            pathImage = "mono"
        } else if (color === 2) {
            pathImage = "blue"
        } else if (color === 3) {
            pathImage = "green"
        } else if (color === 4) {
            pathImage = "orange"
        } else if (color === 5) {
            pathImage = "red"
        } else if (color === 6) {
            pathImage = "yellow"
        } else if (color === 14) {
            pathImage = "gray"
        } else{

        }
        return pathImage
    }

    Q_ThemeImage {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 25
        themeSource: appClimateModel.airCleaningState == 2? defineModel.clm_btn_led_04_on : defineModel.clm_btn_led_04_off
        visible: air_clean.visible || air_clean_00.visible
    }

    Q_ThemeImage{
        id: air_clean
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 50
        themeSource: defineModel.clm_ic_aircleaner_l + (airCleanType === 5 || airCleanType === 6 ? "mono" : getAirCleanColor(airCleanColor)) + ".png"
        visible: isAirCleaningSupport && (airCleanType >= 2 && airCleanType <= 6 && airCleanType !== 3) && ((airCleanColor >= 1 && airCleanColor <= 6) || airCleanColor === 14)
    }

    Q_ThemeImage{
        id: air_clean_00
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 50
        themeSource: defineModel.clm_ic_aircleaner_l + getAirCleanColor(airCleanColor) + "_00.png"
        visible: isAirCleaningSupport && (airCleanType === 3) && ((airCleanColor >= 1 && airCleanColor <= 6) || airCleanColor === 14)
    }

    Q_ThemeImage{
        id: air_clean_cir
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 50
        themeSource: defineModel.clm_ic_aircleaner_l + getAirCleanColor(airCleanColor) + "_circle.png"
        visible: isAirCleaningSupport && (airCleanType >= 4 && airCleanType <= 6) && ((airCleanColor >= 1 && airCleanColor <= 6) || airCleanColor === 14)

        RotationAnimation on rotation {
            loops: Animation.Infinite
            from: 0
            to: 360
            duration: 8000
            running: airCleanType == 4 || airCleanType == 6

            onRunningChanged: {
                if(running === false){
                    air_clean_cir.rotation = 0
                }
            }
        }
    }

    onButtonRealeased:
    {
        if (appClimateModel.airCleaningState == 2) {
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_AIR_CLEANING, 0)
        } else {
            appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_AIR_CLEANING, 1)
        }
    }

}
