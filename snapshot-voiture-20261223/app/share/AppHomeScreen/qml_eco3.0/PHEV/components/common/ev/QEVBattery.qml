import QtQuick 2.0
import "../"

Item{
    property bool isLowBattery: batCapacity <= 3
    property int batCapacity: 15 // battery capacity (21 displaying ranges)

    property string bgImg: defineModel.ev_ic_battery_bg
    property string batRedImg: "ev/ev_ic_battery_bar_red"
    property string batGreenImg: "ev/ev_ic_battery_bar"

    property int batteryWidth: 171
    property bool isCharging: false

    Q_ThemeImage{
        id: idBG
        width:sourceSize.width
        height: sourceSize.height
        themeSource: bgImg
    }
    QCustomImage{
        id: idRemainBt
        anchors.left: idBG.left
        anchors.leftMargin: 12
        anchors.top: idBG.top
        anchors.topMargin: 7
        imagePath: isLowBattery  && !isCharging? batRedImg : batGreenImg
        width: (batCapacity/defineModel.BATTERY_RANGE_COUNT)*(batteryWidth)
        visible: batCapacity > 0
    }

    Q_ThemeImage {
        id: chargeSts
        anchors.centerIn: idBG
        visible: isCharging
        themeSource: defineModel.ev_ic_battery_charging_02
    }
}

