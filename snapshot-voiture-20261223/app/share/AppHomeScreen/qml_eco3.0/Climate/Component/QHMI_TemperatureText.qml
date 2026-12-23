import QtQuick 2.1
import "../../component/common"
import AppHome_Enum 1.0

Item {
    id: root
    width: 150
    height: 84//(appClimateModel.vehicleMode == 0 && !isFrontControl)? 108 : 84

    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property string temperatureValue: "25.5℃" //"25℉"
    property string temperatureName: "TEMP"
    property int templateUnit: 0
    property bool statusOff: false
    property bool isDisplayText: true
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property int level: 1 //via COLD & HOT AIR ratio
    property bool isEV: appClimateModel.getEcoType() == 0x08
    property bool isEU: appClimateModel.countryVariant != 12
    property bool isTempOff: statusOff || level == 0
    property bool isFrontControl: appClimateModel.getControllable == 1
    property int drModeDisp: appClimateModel.drModeDisp

    function getTempInteger(){
        if(level == 255)
            return "--"
        if(templateUnit == 2){
            return (level + 56)
        }else{
            var template = level*0.5 + 14
            return (template.toString().slice(0, 2))
        }
    }
    function getTempResidual(){
        if(level == 255)
            return (templateUnit != 2 ? ".-" : "")
        if(templateUnit == 2)
            return ""
        var template = level*0.5 + 14
        if(template.toString().indexOf(".") !== -1)
            return "." + template.toString().slice(3, 4)
        return ".0"
    }
    function getVisibleLoHi(){
        if(level == 255 || isEV)
            return false;
        if(tempDisp_Sts){
            if(level == 1 || level == 254)
                return true;
            return false;
        }else{
            if(isEU && (level <= 2 || (level >= 32 && templateUnit != 2) || (level >= 31 && templateUnit == 2)))
                return true;
            if(!isEU && (level <= 6 || (level >= 36 && templateUnit != 2) || (level >= 34 && templateUnit == 2)))
                return true;
            return false;
        }
    }

    /**CONTENTS**/

    Text { // Temperature name
        text: root.temperatureName
        visible: isDisplayText
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 19
        anchors.horizontalCenter: parent.horizontalCenter
        font.pixelSize: 24
        font.family: "HKMC_FONT_R"
        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
    }

    Item {
        width: isTempOff ? txtOFF.contentWidth : getVisibleLoHi() ? textLoHi.contentWidth : idInteger.contentWidth + (templateUnit != 2 ? idResidual.contentWidth : tempF.contentWidth )
        height: isTempOff ? txtOFF.contentHeight : getVisibleLoHi() ? textLoHi.contentHeight : idInteger.contentHeight
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 58
        anchors.horizontalCenter: parent.horizontalCenter
        Text { // Integer part of the temperature
            id: idInteger
            text: getTempInteger()
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            font.pixelSize: 45
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: !isTempOff && !textLoHi.visible
        }
        Text { // Residual temperature
            id: idResidual
            text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: idInteger.right
            font.pixelSize: 45
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: templateUnit != 2 && !isTempOff && !textLoHi.visible
        }
        Text {//Text HI, LO
            id: textLoHi
            text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 45
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: !isTempOff && getVisibleLoHi()
        }

        Text {
            id: tempF
            text: AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC? "°F" : "℉"
            anchors {
                verticalCenter: idInteger.verticalCenter
                left: idInteger.right; leftMargin: 9
            }
            font.pixelSize: 45
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: templateUnit == 2 && !isTempOff && !textLoHi.visible // Follow UX- 0.11. General > Unit setting : only show unit of ℉
        }

        Text { //OFF
            id: txtOFF
            text: "OFF"
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            font.pixelSize: 45
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: isTempOff
        }
    }
}
