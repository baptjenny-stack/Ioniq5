import QtQuick 2.0

Text {
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    id: rootTxt
    color: isDay? "#000000"  : "#FFFFFF"
    font.pixelSize: 30
    font.family: fontBold ? "HKMC_FONT_B": "HKMC_FONT_R"
    property bool fontBold: false
    property bool  textBold: false
}
