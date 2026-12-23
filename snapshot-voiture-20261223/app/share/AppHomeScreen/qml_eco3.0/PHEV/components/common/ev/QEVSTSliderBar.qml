import QtQuick 2.0
import HMIEVENTS 1.0
import "../"

QItem {
    id: rootScroll
    width:  360 + 255 + 351
    height: 69
    property alias maximumValue: slideBarStyle.maximumValue
    property alias minimumValue: slideBarStyle.minimumValue
    property alias isNegative: slideBarStyle.isNegative
    property alias mouseEnable: slideBarStyle.mouseEnable
    property bool isLargeType: false
    property bool name: value
    property real sliderX: 183//126 + 57
    property bool allowVisibleZero1: true
    property int offsetSpaceX1: 183//126 + 57

    signal updateValue(int value)
    property alias  value: slideBarStyle.value
    property alias imgBg: slideBarStyle.imgBg
    property alias imgBar: slideBarStyle.imgBar
    property alias offsetValue: slideBarStyle.offsetValue

    MouseArea {
        anchors.fill: parent
        id: mouse
        enabled: mouseEnable
    }

    // background bar
    QEVSlidebarStyle {
        id: slideBarStyle
        isSelected: rootScroll.focus
        maximumValue:maximumValue
        width: rootScroll.width
        sliderBarX: sliderX
        allowVisibleZero: allowVisibleZero1
        offsetSpaceX: offsetSpaceX1
        onSignalValueChanged: rootScroll.updateValue(value)
    }
}
