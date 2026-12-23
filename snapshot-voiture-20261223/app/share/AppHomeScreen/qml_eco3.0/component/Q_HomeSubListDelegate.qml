import QtQuick 2.0
import "common"
import AppHome_Enum 1.0

QButton {
    id: root
    width: 1238
    height: 112
    usingBeepSound: true
    property int icoX: 0
    property alias labelItem: text
    property alias themeSource: icon.source

    property var colorSelectedFocus: (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.ColorBrightGray    : defineModel.ColorBrightGray
    property var colorSelected:      (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.TextColorSelected : defineModel.ColorBrightGray
    property var colorNormal:        (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.TextColorNormal   : defineModel.ColorSubTextGray

    icons: ["", defineModel.list_f, defineModel.list_p, ""]
    Q_ThemeImage {
        id: lineL
        anchors.bottom: parent.bottom
        themeSource: defineModel.list_line
    }

    Item {
        width: 661
        height: 98
        x: icoX
        Q_ThemeImage {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left; anchors.leftMargin: 0
        }

        QText {
            id: text
            anchors.left: parent.left;
            anchors.leftMargin: icon.width
            anchors.verticalCenter: parent.verticalCenter
            maximumLineCount : 1
            font.pixelSize: 35
            font.bold: root.forceFocus
        }
    }
}

