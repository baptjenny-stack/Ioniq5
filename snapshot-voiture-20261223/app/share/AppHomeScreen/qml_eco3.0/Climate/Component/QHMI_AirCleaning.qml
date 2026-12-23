import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 72
    height: 72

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

    Q_ThemeImage{
        id: air_clean
        anchors.centerIn: parent
        themeSource: defineModel.clm_ic_aircleaner + (airCleanType === 5 || airCleanType === 6 ? "mono" : getAirCleanColor(airCleanColor)) + "_view.png"
        visible: isAirCleaningSupport && (airCleanType >= 2 && airCleanType <= 6 && airCleanType !== 3) && ((airCleanColor >= 1 && airCleanColor <= 6) || airCleanColor === 14)
    }

    Q_ThemeImage{
        id: air_clean_00
        anchors.centerIn: parent
        themeSource: defineModel.clm_ic_aircleaner + getAirCleanColor(airCleanColor) + "_00_view.png"
        visible: isAirCleaningSupport && (airCleanType === 3) && ((airCleanColor >= 1 && airCleanColor <= 6) || airCleanColor === 14)
    }

    Q_ThemeImage{
        id: air_clean_cir
        anchors.centerIn: parent
        themeSource: defineModel.clm_ic_aircleaner + getAirCleanColor(airCleanColor) + "_circle_view.png"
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

}
