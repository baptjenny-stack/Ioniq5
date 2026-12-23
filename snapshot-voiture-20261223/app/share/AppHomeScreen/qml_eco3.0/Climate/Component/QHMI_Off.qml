import QtQuick 2.0

import "../../component/common"

Item {
    width: 300
    height: 90
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool isTitle: false
    property string title: "FRONT"
    property bool statusOff: true
    property int windValue: 5
    property bool isEU: appClimateModel.countryVariant != 12

    function getWindLevelImage(value){
        if (value < 0){
            value = 0
        }else if (value > 8){
            value = 8
        }
        var constUrl = "image://AppHomeScreen/climate/clm_ic_step_ani_osd_0";
        return (constUrl + value + ".png")
    }

    Text {
        text: title
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: statusOff ? 53 : 73
        anchors.horizontalCenter: parent.horizontalCenter
        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
        font.family: "HKMC_FONT_R"
        font.pixelSize: 33
        visible: false
    }

    Item {
        id: item
        width: ic_fan.width + bloweroff.width+26
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        Q_ThemeImage {
            id: ic_fan
            width: 33
            height: 33
            themeSource: defineModel.clm_btn_fan_n
            anchors.verticalCenter:  parent.verticalCenter
            visible: statusOff
        }
        Text {
            id: bloweroff
            anchors.verticalCenter: ic_fan.verticalCenter
            anchors.left: ic_fan.right
            anchors.leftMargin: 26
            font.pixelSize: 42
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            text: "OFF"
            visible:statusOff
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 52
        Q_ThemeImage { // Wind icon
            id: idWindIcon
            themeSource: defineModel.clm_btn_fan_n
            x: 18
            y: 57
            visible: !statusOff
        }

        Q_ThemeImage { // Wind level indicator
            id: idWindIndicator
            themeSource: getWindLevelImage(windValue - 1)
            x: 84
            y: 32
            visible: !statusOff
        }
    }
}
