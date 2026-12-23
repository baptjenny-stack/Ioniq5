import QtQuick 2.1

Item {
    id: root
    height: 89

    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property string textInfo: ""
    property bool isEnable: true

    /**CONTENTS**/

    Text {
        id: idAcText
        text: textInfo
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        width: parent.width
        color: isEnable ? (isDay? "#000000"  : "#FFFFFF") : defineModel.TextColorClimate4e4e4e
        font.pixelSize: 42
        font.family: "HKMC_FONT_R"
    }
}
