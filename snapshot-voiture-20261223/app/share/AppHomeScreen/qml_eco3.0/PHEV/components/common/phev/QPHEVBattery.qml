import QtQuick 2.0
import "../"

Item{
    property bool isLowBattery: batCapacity <= 3
    property int batCapacity: 15 // battery capacity (21 displaying ranges)

    property string bgImg: defineModel.phev_ic_battery_bg
    property string batRedImg: "ev/phev_ic_battery_bar_white"
    property string batGreenImg: "ev/phev_ic_battery_bar"

    property int batteryWidth: 172
    property bool isCharging: false

    Q_ThemeImage{
        id: idBG
        width:sourceSize.width
        height: sourceSize.height
        themeSource: bgImg
    }
    QCustomImage{
        id: redBat
        anchors.left: idBG.left
        anchors.leftMargin: 5
        anchors.top: idBG.top
        imagePath: batRedImg
        width: (batCapacity/defineModel.BATTERY_RANGE_COUNT)*(batteryWidth)
        visible: batCapacity > 0 && (isLowBattery  && !isCharging)
    }

    QCustomImagenew{
        id: greenBat
        anchors.left: idBG.left
        anchors.leftMargin: batCapacity === defineModel.BATTERY_RANGE_COUNT ? 0 : 5
        anchors.top: idBG.top
        imagePath: batGreenImg
        width: (batCapacity/defineModel.BATTERY_RANGE_COUNT)*(batteryWidth)
        visible: batCapacity > 0 && (!(isLowBattery  && !isCharging))
    }

    Q_ThemeImage {
        id: chargeSts
        anchors.centerIn: idBG
        visible: isCharging
        themeSource: defineModel.phev_ic_battery_charging
    }
}

