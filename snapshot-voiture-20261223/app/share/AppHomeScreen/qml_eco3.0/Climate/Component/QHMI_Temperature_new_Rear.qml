import QtQuick 2.1
import "../../component/common"
import AppHome_Enum 1.0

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
    property bool isEV: appClimateModel.getEcoType() === 0x08
    property bool isEU: appClimateModel.countryVariant != 12
    property bool isTempOff: statusOff || (level === 0) || (level === 0xff) //Invalid value is 0x00 or 0xFF
    property bool isDrag: false
    property string fontColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
    property string fontColor_dis: "#8b8b8d"
    property int iconX: 0


//    function getDragImage(mouseX){
//        var position = mouseX
//        if(position <= 36){
//            return "5"
//        }else if (position > 36 && position <= 48){
//            return "4"
//        }else if (position > 48 && position <= 96){
//            return "3"
//        }else if (position > 96 && position <= 216){
//            return "2"
//        }else if (position > 216 ){
//            return "1"
//        }

//    }


    function getDragImage(mouseX){
        var position = level*0.5 + 14
        if(position <= 17.5){
            return "5"
        }else if (position >= 18 && position <= 20){
            return "4"
        }else if (position > 20 && position <= 24.5){
            return "3"
        }else if (position >= 25 && position <= 27){
            return "2"
        }else if (position > 27 ){
            return "1"
        }

    }




    function getBackgroundImage(value){
        var constUrl = "image://AppHomeScreen/climate/clm_top_temp_btn_bg_";
        if(isTempOff){
            return defineModel.clm_top_temp_btn_bg_ + "d.png" ;
        }
        if(tempDisp_Sts){
            if( value <= 14){
                return defineModel.clm_top_temp_btn_bg_ + "b" + ".png";
            }else {
                return defineModel.clm_top_temp_btn_bg_  + "r" + ".png";
            }
        }else{
            if(isEU){
                if(level < 15)
                    return defineModel.clm_top_temp_btn_bg_  + "b" + ".png";
                else{
                    return defineModel.clm_top_temp_btn_bg_  + "r" + ".png";
                }

            }else{
                if(level < 18){
                    return defineModel.clm_top_temp_btn_bg_  + "b" + ".png";
                }else{
                    return defineModel.clm_top_temp_btn_bg_  + "r" + ".png";
                }
            }
        }


    }

    function getBackgroundImageDrag(value){
        var constUrl = defineModel.clm_bg_gauge_h_on_
        return constUrl + getDragImage(iconX) + ".png"

    }

    function getTempInteger(){
        if(level == 255)
            return "--"
        if(templateUnit == 2){
            return (level + 56) + (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC? "°F" : "℉")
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
        if (tempDisp_Sts == 1) {
            // TYPE-B
            // 0x01 : LO, 0xFE : HI
            if((level <= 5 || level >= 27) && !isEV)
                return true;
            else
                return false
        } else {
            // TYPE-A
            if(!isEV){
                if (isEU) {
                    // Europe, Russia
                    if (templateUnit != 2) {
                        // C : level 0x02 ~ 0x24(36) : 15 ~ 32
                        //     level 0x02 ~ 0x20(32) : 15 ~ 30 (LO ~ HI)
                        if (level <= 2 || level >= 32) return true
                    } else {
                        // F : level 0x02 ~ 0x22(34) : 58 ~ 90
                        //     level 0x02 ~ 0x1F(31) : 58 ~ 87 (LO ~ HI)
                        if (level <= 2 || level >= 31) return true
                    }
                } else {
                    // Others
                    if (templateUnit != 2) {
                        // C : level 0x02 ~ 0x24(36) : 15 ~ 32
                        //     level 0x06 ~ 0x24(36) : 17 ~ 32 (LO ~ HI)
                        if (level <= 6 || level >= 36) return true
                    } else {
                        // F : level 0x02 ~ 0x22(34) : 58 ~ 90
                        //     level 0x06 ~ 0x22(34) : 62 ~ 90 (LO ~ HI)
                        if (level <= 6 || level >= 35) return true
                    }
                }
            }else{
                return false
            }
        }
        return false
    }

    function getTextTemperature(){

        //tempDisp_Sts
        if((level === 0) || (level === 0xff)) {
            return "OFF"
        }

        if(tempDisp_Sts == 1)
        {
            // C : level 0x02 ~ 0x24(36) : 15 ~ 32
            //     level 0x02 ~ 0x20(32) : 15 ~ 30 (LO ~ HI)
            if (level <= 5) return "LO"
            else return "HI"
        } else {
            // TYPE-A
            if(!isEV){
                if (isEU) {
                    // Europe, Russia

                    if (templateUnit != 2) {
                        // C : level 0x02 ~ 0x24(36) : 15 ~ 32
                        //     level 0x02 ~ 0x20(32) : 15 ~ 30 (LO ~ HI)
                        if (level <= 2) return "LO"
                        else return "HI"
                    } else {
                        // F : level 0x02 ~ 0x22(34) : 58 ~ 90
                        //     level 0x02 ~ 0x1F(31) : 58 ~ 87 (LO ~ HI)
                        if (level <= 2) return "LO"
                        else return "HI"
                    }
                } else {
                    // AUStralia
                    if (templateUnit != 2) {
                        // C : level 0x02 ~ 0x24(36) : 15 ~ 32
                        //     level 0x02 ~ 0x20(32) : 15 ~ 30 (LO ~ HI)
                        if (level <= 6) return "LO"
                        else return "HI"
                    } else {
                        // F : level 0x02 ~ 0x22(34) : 58 ~ 90
                        //     level 0x02 ~ 0x1F(31) : 58 ~ 87 (LO ~ HI)
                        if (level <= 6) return "LO"
                        else return "HI"
                    }
                }
            }else{


            }
        }
//        return false;
    }

    function getItemTopTempX( varLevel) {
        // 5 - 27
        // 9 - 371 = 362, 0x24(36), 0x22(34)
//          var varX = 53 + ((varLevel-5)*12)

        var varX = varLevel ;
        if((level === 0) || (level === 0xff)) {
            varX = width/2 -itemTopTemp.width/2
        } else
        if(tempDisp_Sts){
            if(varX >= 27){
                varX = 23
            }else if(varX <= 5){
                varX = 1
            }else{
                varX = varX - 4
            }

            varX  = 3 + ((varX-1) * 12)
        }
        else{
            if(!isEV)
            {
                if(isEU){
                    if(templateUnit == 1){
                        if(varX >= 32){
                            varX = 32
                        }else if(varX <= 2){
                            varX = 2
                        }
                        varX  = 17 + ((varX-2) * 8)
                    }else{
                        if(varX >= 31){
                            varX = 31
                        }else if(varX <= 2){
                            varX = 2
                        }
                        varX  = 6 + ((varX-2) * 9)
                    }
                }else{
                    if(templateUnit == 1){
                        if(varX >= 36){
                            varX = 36
                        }else if(varX <= 6){
                            varX = 6
                        }
                        varX  = 17 + ((varX-6) * 8)
                    }else{
                        if(varX >= 35){
                            varX = 35
                        }else if(varX <= 6){
                            varX = 6
                        }
                        varX  = 6 + ((varX-6) * 9)
                    }
                }
            }
            else{
                if(isEU){
                if(templateUnit == 1){
                    if(varX >= 31){
                        varX = 31
                    }else if(varX <= 3){
                        varX = 3
                    }
                    varX  = 11 + ((varX-3) * 9)
                }else{
                    if(varX >= 30){
                        varX = 30
                    }else if(varX <= 3){
                        varX = 3
                    }
                    varX  = 15 + ((varX-3) * 9)
                }}else{
                    if(templateUnit == 1){
                        if(varX >= 35){
                            varX = 35
                        }else if(varX <= 7){
                            varX = 7
                        }
                        varX  = 11 + ((varX-7) * 9)
                    }else{
                        if(varX >= 34){
                            varX = 34
                        }else if(varX <= 7){
                            varX = 7
                        }
                        varX  = 15 + ((varX-7) * 9)
                    }
                }
            }
        }
        return varX
    }

    /**CONTENTS**/
//    Q_ThemeImage {
//        themeSource: defineModel.clm_top_temp_bg_n
//    }
    Item{
        id: itemTopTemp
        x: getItemTopTempX(level)
        width: 100
        height: 100
        visible: isDrag || isWaitingForFeedback ? false : true
        Q_ThemeImage { //Background
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            themeSource: getBackgroundImage(level)
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            width: !getVisibleLoHi()? (templateUnit == 2 ? idInteger.width : idInteger.width + idResidual.width ): textLoHi.width
            height: idInteger.height

            Text { // Integer part of the temperature
                id: idInteger
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                text: getTempInteger()
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: isTempOff ? 0.2 : 1
                visible: !textLoHi.visible
            }

            Text { // Residual temperature
                id: idResidual
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 8
                anchors.left: idInteger.right
                anchors.top: idInteger.top
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: isTempOff ? 0.2 : 1
                visible: templateUnit != 2 && !textLoHi.visible
            }

            Text {//Text HI, LO, OFF
                id: textLoHi
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                text: getTextTemperature()
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: isTempOff ? 0.2 : 1
                visible: getVisibleLoHi()
            }
        }
    }

    Item {
        id:itemDrag
        width: 194
        height: 331 - (29 + root.height)
        visible: isDrag || isWaitingForFeedback ? true : false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        Q_ThemeImage {
            id: imgBackground_1
            x: iconX+53 - itemDrag.width
            themeSource: getBackgroundImageDrag(level)
        }
        Q_ThemeImage {
            x: (imgBackground_1.width/2) + (iconX + 53 -itemDrag.width)
            y: 197
            themeSource: "image://AppHomeScreen/climate/clm_top_temp_gauge_dot.png"
        }

        Text { // Integer part of the temperature
            id: txtInteger
            x: (templateUnit != 2
                ? imgBackground_1.x+((imgBackground_1.width - (width + txtResidual.width))/2)
                : imgBackground_1.x+((imgBackground_1.width - (width + txtResidual.width))/2))
            y: 231
            width: 105
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: getTempInteger()
            font.pixelSize: 90
            font.family: "HKMC_FONT_R"
            color: fontColor
            visible: !txtMax.visible
            style: Text.Outline
            styleColor: isDay? "#f0f0f0" : "#161618"
        }

        Text { // Residual temperature
            id: txtResidual
            x: txtInteger.x + txtInteger.width
            y: txtInteger.y
            text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 90
            font.family: "HKMC_FONT_R"
            color: fontColor
            visible: templateUnit != 2 && !txtMax.visible
            style: Text.Outline
            styleColor: isDay? "#f0f0f0" : "#161618"
        }

        Text {//Text HI, LO
            id: txtMax
            x: imgBackground_1.x + 44
            y: 231
            width: 105
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: getTextTemperature() //tempDisp_Sts ? (level <= 1 ? "LO" : "HI") : ((isEU ? level <= 15 : level <= 17) ? "LO" : "HI")
            font.pixelSize: 90
            font.family: "HKMC_FONT_R"
            color: fontColor
            visible: getVisibleLoHi()
            style: Text.Outline
            styleColor: isDay? "#f0f0f0" : "#161618"
        }
    }
}
