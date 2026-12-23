import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 382
    height: 100

    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property string temperatureValue: "25.5℃" //"25℉"
    property string temperatureName: "TEMP"
    property int templateUnit: 0
    property bool statusOff: false
    property int type: 1 // 1. Normal  2. small  3. xsmall
    property int level: 1 //via COLD & HOT AIR ratio
    property bool isDisplayText: true
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isEV: appClimateModel.getEcoType() == 0x08
    property bool isEU: appClimateModel.countryVariant != 12
    property bool isTempOff: statusOff || level == 0

    function getBackgroundImage(value){
        var constUrl = "image://AppHomeScreen/climate/clm_top_temp_btn_bg_";

        if(value == 0 || statusOff){
            return constUrl + "d" +  ".png";
        }

        if(value > 27){
            value = 23
        }else if(value < 5)
            value = 1
        else {
            value = value - 4
        }

        if(value >= 1 && value <=12){
            return constUrl + "b" + ".png";
        //if(value >= 1 && value <=8){
        //    return constUrl + "b" + ".png";
        //}else if(value > 8 && value <= 17){
        //    return constUrl + "d" + ".png";
        //}else if(value >= 18){
        //    return constUrl + "r" + ".png";
        //}
        }else if(value > 12){
            return constUrl + "r" + ".png";
        }
    }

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
    Q_ThemeImage {
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_bg_n.png"
    }
    Item {
        width: 100
        height: 100
        anchors.horizontalCenter: parent.horizontalCenter
        Q_ThemeImage { //Background
            anchors.horizontalCenter: parent.horizontalCenter
            themeSource: getBackgroundImage(level)
        }
        Item {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            Text { // Integer part of the temperature
                id: idInteger
                x: -50
                anchors.verticalCenter: parent.verticalCenter
                text: getTempInteger()
                font.pixelSize: 45
                font.family: "HKMC_FONT_R"
                color: isDay? "#000000"  : "#FFFFFF"
                visible: !isTempOff && !textLoHi.visible
            }
            Text { // Residual temperature
                id: idResidual
                x: idInteger.x + idInteger.width + 3
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 8
                font.pixelSize: 24
                font.family: "HKMC_FONT_R"
                color: isDay? "#000000"  : "#FFFFFF"
                visible: templateUnit != 2 && !isTempOff && !textLoHi.visible
            }
            Text {//Text HI, LO
                id: textLoHi
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
                font.pixelSize: 45
                font.family: "HKMC_FONT_R"
                color: isDay? "#000000"  : "#FFFFFF"
                visible: !isTempOff && getVisibleLoHi()
            }

            Q_ThemeImage {
                id: imageIcon
                x: idResidual.x + idResidual.width + 5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -10
                themeSource: textLoHi.visible ? "" :
                                   (templateUnit != 2 ? "image://AppHomeScreen/climate/clm_top_temp_btn_c_d.png"
                                      : "image://AppHomeScreen/climate/clm_top_temp_btn_f_d.png")
                visible: !isTempOff
            }
            Text { //OFF
                text: "OFF"
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: type == 1 ? 159 : (type == 2 ? 120 : 88)
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: type == 1 ? 90 : (type == 2 ? 69 : 48)
                font.family: "HKMC_FONT_B"
                color: isDay? "#000000"  : "#FFFFFF"
                visible: false //statusOff
            }
        }
    }
}
