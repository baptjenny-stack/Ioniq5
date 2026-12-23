import QtQuick 2.1
import "../../component/common"
import AppHome_Enum 1.0

Item {
    id: root
    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int templateUnit: 0
    property bool statusOff: false
    property int type: 1 // 1. Normal  2. small  3. xsmall
    property int level: 1 //via COLD & HOT AIR ratio
    property bool isDisplayText: true
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isEV: appClimateModel.getEcoType() == 0x08
    property bool isEU: appClimateModel.countryVariant != 12
    property bool isTempOff: statusOff || level == 0
    property bool isDrag: false
    property string fontColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
    property string fontColor_dis: "#8b8b8d"
    property int iconY: 0
    property bool isDriveCtrl: true
    property bool isDisablePassenger: !isDriveCtrl && appClimateModel.driverOnly == 1
    property bool isLeftSlider: (isDriveCtrl && !condition) || (!isDriveCtrl && condition)

    function getBackgroundImage(value){

        if(value == 0 || statusOff || isDisablePassenger){
            return defineModel.clm_top_temp_btn_bg_d
        }

        if(value <= 7) {
            return defineModel.clm_top_temp_btn_bg_05
        } else if(8 <= value && value <= 12) {
            return defineModel.clm_top_temp_btn_bg_04
        } else if(13 <= value && value <= 21) {
            return defineModel.clm_top_temp_btn_bg_03
        } else if(22 <= value && value <= 26) {
            return defineModel.clm_top_temp_btn_bg_02
        } else if(27 <= value) {
            return defineModel.clm_top_temp_btn_bg_01
        }
    }

    function getBackgroundImageDrag(value){
        if(value <= 7){
            return defineModel.clm_top_temp_btn_bg_5
        }
        else if(8 <= value && value <= 12){
            return defineModel.clm_top_temp_btn_bg_4
        }
        else if(13 <= value && value <= 21){
            return defineModel.clm_top_temp_btn_bg_3
        }
        else if(22 <= value && value <= 26){
            return defineModel.clm_top_temp_btn_bg_2
        }else if(27 <= value){
            return defineModel.clm_top_temp_btn_bg_1
        }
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
    function resetLevelTemp(levelCan){
        if (tempDisp_Sts == 1){
            // TYPE-B
            // 0x01 : LO, 0xFE : HI
            if (levelCan <= 0x5) return 0x1;
            else if(levelCan >= 0x1B) return 0xFE;
        }
        else{ //type-A
            if(isEU){
                if(tempUnit == 2){
                    if (levelCan <= 0x2) return 0x1;
                    else if(levelCan >= 0x1F) return 0xFE; //for EU, not EV, F, typeA
                }
                else{
                    if (levelCan <= 0x2) return 0x1;
                    else if(levelCan >= 0x20) return 0xFE; //for EU, not EV, C, typeA
                }
            }
            else{
                if(tempUnit == 2){
                    if (levelCan <= 0x6) return 0x1;
                    else if(levelCan >= 0x22) return 0xFE; //for AU, not EV, F, typeA
                }
                else{
                    if (levelCan <= 0x6)return 0x1;
                    else if(levelCan >= 0x24) return 0xFE;//for AU, not EV, C, typeA
                }
            }
        }
    }
    function getVisibleLoHi(){
        if(!isEV){
            if(resetLevelTemp(level) === 0x1 || resetLevelTemp(level) === 0xFE)
                return true;
        }
        return false;
    }
    function getItemTopTempY(varLevel) {
        if((heightSlide - stepPixel*(varLevel-subLevel)) <= 0)
            return -135/2
        else if((heightSlide - stepPixel*(varLevel-subLevel)) >= heightSlide)
            return heightSlide -135/2
        return (heightSlide - stepPixel*(varLevel-subLevel)) -135/2;
    }

    Item {
        width: 135
        height: 135
        y: isDrag || isWaitingForFeedback ? (iconY-135/2): getItemTopTempY(level)
        visible: isDrag || isWaitingForFeedback ? false : true
        anchors.horizontalCenter: parent.horizontalCenter
        Q_ThemeImage { //Background
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            themeSource: getBackgroundImage(level)
        }
        Item {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            width: !getVisibleLoHi()? idInteger.width+idResidual.width : textLoHi.width
            Text { // Integer part of the temperature
                id: idInteger
                anchors.verticalCenter: parent.verticalCenter
                text: getTempInteger()
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: (isTempOff || isDisablePassenger) ? 0.2 : 1.0
                visible: !textLoHi.visible
            }
            Text { // Residual temperature
                id: idResidual
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                anchors.left: idInteger.right
                anchors.top: idInteger.top
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 8
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: (isTempOff || isDisablePassenger) ? 0.2 : 1.0
                visible: templateUnit != 2 && !textLoHi.visible
            }
            Text {//Text HI, LO
                id: textLoHi
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
                font.pixelSize: 36
                font.family: "HKMC_FONT_R"
                color: fontColor
                opacity: (isTempOff || isDisablePassenger) ? 0.2 : 1.0
                visible: getVisibleLoHi()
            }

//            Q_ThemeImage {
//                id: imageIcon
//                x: idResidual.x + idResidual.width + 5
//                anchors.verticalCenter: parent.verticalCenter
//                anchors.verticalCenterOffset: -10
//                themeSource: textLoHi.visible ? "" :
//                                                (templateUnit != 2 ? "image://AppHomeScreen/climate/clm_top_temp_btn_c_d.png"
//                                                                   : "image://AppHomeScreen/climate/clm_top_temp_btn_f_d.png")
//                //visible: !isTempOff
            //            }
        }
    }

    Item {
        id: itemDrag
        width: 138
        height: parent.height
        x: -16
        visible: isDrag || isWaitingForFeedback ? true : false
        anchors.verticalCenter: parent.verticalCenter
        Q_ThemeImage {
            id: imgBackground_1
            y: iconY-138/2 //138 image/2
            themeSource: getBackgroundImageDrag(level)
        }

        Item{
            id: textbtn
            width: 84
            height: 33
            anchors.horizontalCenter: imgBackground_1.horizontalCenter
            anchors.verticalCenter: imgBackground_1.verticalCenter

            Text { // Integer part of the temperature
                id: txtIntegerInBtn
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -txtResidualInBtn.contentWidth/2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: getTempInteger()
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#62797f" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: !txtMaxInBtn.visible
            }

            Text { // Residual temperature
                id: txtResidualInBtn
                anchors.left: txtIntegerInBtn.right
                anchors.verticalCenter: txtIntegerInBtn.verticalCenter
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#62797f" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: templateUnit != 2 && !txtMaxInBtn.visible
            }

            Text {//Text HI, LO
                id: txtMaxInBtn
                anchors.centerIn: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#62797f" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: getVisibleLoHi()
            }
        }

        Q_ThemeImage {
            id: imgBubbleLeft
            width: 129
            height: 78
            anchors.left: itemDrag.right
            anchors.leftMargin: -6
            y: iconY-height/2
            themeSource: defineModel.clm_btn_bubble_l
            visible: isLeftSlider
            Text { // Integer part of the temperature
                id: txtInteger
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -txtResidual.contentWidth/2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: getTempInteger()
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: !txtMax.visible
            }

            Text { // Residual temperature
                id: txtResidual
                anchors.left: txtInteger.right
                anchors.verticalCenter: txtInteger.verticalCenter
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: templateUnit != 2 && !txtMax.visible
            }

            Text {//Text HI, LO
                id: txtMax
                anchors.centerIn: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: getVisibleLoHi()
            }
        }
        Q_ThemeImage {
            id: imgBubbleRight
            width: 129
            height: 78
            anchors.right: itemDrag.left
            anchors.rightMargin: -6
            y: iconY-height/2
            themeSource: defineModel.clm_btn_bubble_r
            visible: !isLeftSlider
            Text { // Integer part of the temperature
                id: txtIntegerRight
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -txtResidual.contentWidth/2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: getTempInteger()
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: !txtMaxRight.visible
            }

            Text { // Residual temperature
                id: txtResidualRight
                anchors.left: txtIntegerRight.right
                anchors.verticalCenter: txtIntegerRight.verticalCenter
                text: isFrench? getTempResidual().replace('.',',') : getTempResidual()
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: templateUnit != 2 && !txtMaxRight.visible
            }

            Text {//Text HI, LO
                id: txtMaxRight
                anchors.centerIn: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: tempDisp_Sts ? (level == 1 ? "LO" : "HI") : ((isEU ? level <= 2 : level <= 6) ? "LO" : "HI")
                font.pixelSize: 33
                font.family: "HKMC_FONT_R"
                color: isDay? "#ffffff" : "#b6c1c8"
                opacity: isTempOff ? 0.2 : 1.0
                visible: getVisibleLoHi()
            }
        }


//        Q_ThemeImage {
//            id: imgTemp
//            y: txtResidual.y + txtResidual.height
//            x: 217 + 29
//            themeSource: txtMax.visible ? "" :
//                                          (templateUnit != 2 ? "image://AppHomeScreen/climate/clm_temp_gauge_c.png"
//                                                             : "image://AppHomeScreen/climate/clm_temp_gauge_f.png")
//        }
    }
}

