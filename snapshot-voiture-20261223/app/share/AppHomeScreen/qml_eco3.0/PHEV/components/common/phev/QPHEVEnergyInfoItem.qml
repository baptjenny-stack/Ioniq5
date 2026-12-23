import QtQuick 2.0
import "../ev"
import "../"

Item {
    id: root
    property alias infoItemWidth: root.width
    property alias itemWidth: itemLable.width
    property alias itemLabel: itemLable.text
    property alias itemLabelColor: itemLable.color
    property alias itemLabelFontsize: itemLable.fontSize
    property alias iconVisible: icon.visible
    property alias itemValue: itemValue.text
    property alias itemValueColor: itemValue.color
    property alias itemValueFontsize: itemValue.fontSize
    property alias itemUnit: itemUnit.text
    property alias itemUnitFontsize: itemUnit.fontSize
//    property alias loadingVisible: loadingIcon.visible
    property bool loadingVisible: false
    property int unitMargin: 15
    property int unitVerticalMargin: 5
    width: 355
    height: 170

    QText{
        id: itemLable//range
        fontSize: ConstantModel.FONT_SIZE_36
        color: ConstantModel.GENERAL_COLOR_WHITE
        width: 295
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
            fontSize: ConstantModel.FONT_SIZE_50
            color: ConstantModel.GENERAL_COLOR_GREEN
            anchors.left: icon.visible ? icon.right : parent.left
            anchors.leftMargin: icon.visible ? 14 : 0
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
        }
        QText{
            id: itemUnit
            fontSize: ConstantModel.FONT_SIZE_36
            color: itemValue.color
            anchors.left: itemValue.right
            anchors.leftMargin: unitMargin
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: unitVerticalMargin
        }
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        visible: loadingVisible
//        anchors{
//            top: parent.top
//            topMargin: 116
//            horizontalCenter: parent.horizontalCenter
//        }
//    }
}

