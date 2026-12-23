import QtQuick 2.0
import "."
import "../"

Item {
    property alias itemLabel: itemLable.text
    property alias itemFontSize: itemLable.fontSize
    property alias iconVisible: icon.visible
    property alias itemValue: itemValue.text
    property alias itemUnit: itemUnit.text
//    property alias loadingVisible: loadingIcon.visible
    property bool loadingVisible: false
    property int unitMargin: 6
    width: 401
    height: 170

    QText{
        id: itemLable//range
        fontSize: ConstantModel.FONT_SIZE_36
        color: ConstantModel.GENERAL_COLOR_WHITE
        width: 353
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 52
        horizontalAlignment: Text.AlignHCenter
    }

    Item{
        id: valueSec

//        visible: !loadingIcon.visible
        width: icon.visible ? (icon.width + itemValue.width + itemUnit.width + 20) : (itemValue.width + itemUnit.width + unitMargin)
        anchors
        {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.top
            verticalCenterOffset: 116
        }
        Q_ThemeImage {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            themeSource: defineModel.ev_ic_battery_charging
        }

        QText{
            id: itemValue
            fontSize: ConstantModel.FONT_SIZE_45
            color: ConstantModel.GENERAL_COLOR_GREEN
            anchors.left: icon.visible ? icon.right : parent.left
            anchors.leftMargin: icon.visible ? 14 : 0
            anchors.verticalCenter: parent.verticalCenter
            font.family: "HKMC_FONT_B"
            horizontalAlignment: Text.AlignRight
        }
        QText{
            id: itemUnit
            fontSize: ConstantModel.FONT_SIZE_27
            color: ConstantModel.GENERAL_COLOR_GREEN
            anchors.left: itemValue.right
            anchors.leftMargin: unitMargin
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 6
            font.family: "HKMC_FONT_B"
        }
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors{
//            top: parent.top
//            topMargin: 85
//            horizontalCenter: parent.horizontalCenter
//        }
//    }
}

