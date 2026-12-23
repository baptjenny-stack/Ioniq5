import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: idTempSymbol.visible ? (idTempSymbol.width + idTempSymbol.x) : (idTempValue.width + idTempValue.x)
    //height: 90

    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property string temperatureValue: "25℃"
    property int templateUnit: 1


    function getTempUnitIcon(tempValue)
    {
        if(templateUnit != 2)
            return "image://AppHomeScreen/climate/clm_top_temp_c.png"
        return "image://AppHomeScreen/climate/clm_top_temp_f.png"
    }

    function getTempValue(inputString)
    {
        if (inputString.indexOf("℃") !== -1
                || inputString.indexOf("℉") !== -1 )
        {
            return inputString.slice(0, -1)
        }

        return inputString;
    }
    /**CONTENTS**/

    // Outside Text
    Text {
        id: idOutsideText
        text: TranslationsModel.STR_CLIMATE_OUTSIDE //"OUTSIDE"
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        font.family: "HKMC_FONT_R"
        font.pixelSize: 33
        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
        visible: temperatureValue != ""
    }

    // Temperature value
    Text {
        id: idTempValue
        text: temperatureValue == "" ? ("--") : getTempValue(root.temperatureValue)
        anchors.verticalCenter: parent.verticalCenter
        anchors.left:  idOutsideText.right
        anchors.leftMargin: 18
        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
        font.family: "HKMC_FONT_R"
        font.pixelSize: 42
        visible: temperatureValue != ""
    }

    // Temperature symbol
    Q_ThemeImage {
        id: idTempSymbol
        anchors.left: idTempValue.right
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        themeSource: getTempUnitIcon(root.temperatureValue)
        visible: temperatureValue != ""
    }
}
