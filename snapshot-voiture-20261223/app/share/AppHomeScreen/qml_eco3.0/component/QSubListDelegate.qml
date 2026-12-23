import QtQuick 2.0
import "common"
import AppHome_Enum 1.0
QButton {
    id: root

    width:      ConstantModel.DELEGATE_SUBLIST_X
    height:     ConstantModel.DELEGATE_SUBLIST_Y
    usingBeepSound: true
    property int icoX: 0
    readonly property int icoXOffset: 100
    property alias themeSource: icon.source
    property alias labelItem: text
    property alias lineVisible: lineL.visible
    property var colorSelectedFocus: (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.ColorBrightGray    : defineModel.ColorBrightGray
    property var colorSelected:      (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.TextColorSelected : defineModel.ColorBrightGray
    property var colorNormal:        (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_SK3) ? defineModel.TextColorNormal   : defineModel.ColorSubTextGray

    icons: ["", defineModel.list_f, defineModel.list_p, ""]

    sourceX: -200//ConstantModel.IMAGE_FOCUS_X
    sourceY: ConstantModel.IMAGE_FOCUS_Y

    Q_ThemeImage {
        id: lineL
        z: -1
        y: 107
        themeSource: defineModel.list_line
    }

    Item {
        width: 661
        height: 98
        x: (icoX+icoXOffset)
        Q_ThemeImage {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left; anchors.leftMargin: 0
        }

        QText {
            id: text
            anchors.left: parent.left;
            anchors.leftMargin: icon.width + 53
            anchors.verticalCenter: parent.verticalCenter
            maximumLineCount : 1
            font.pixelSize: 35
            font.bold: root.forceFocus
        }
    }

}
