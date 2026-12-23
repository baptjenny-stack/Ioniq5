import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    height: 89

    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property string textInfo: ""
    property string imageInfo: ""
    property bool isEnable: true

    /**CONTENTS**/
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9
        Q_ThemeImage {
            id: idAcImage
            themeSource: imageInfo
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: idAcText
            text: textInfo
            color: isEnable ? (isDay? "#000000"  : "#FFFFFF") : defineModel.TextColorClimate4e4e4e
            font.pixelSize: 42
            font.family: "HKMC_FONT_R"
        }
    }
}
