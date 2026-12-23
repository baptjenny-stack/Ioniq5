import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../common"

Item {
    id:root
    width:  isWideScreen ? 1611 : 971
    height: 5
    property real listContentX: 0
    property real listContentWidth: 0
    property real listWidth: 0
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    Rectangle {
        id: source_scroll_bg
        color: "transparent"
        anchors.fill: parent
    }

    Q_ThemeImage {
        id: source_scroll
        anchors.verticalCenter: source_scroll_bg.verticalCenter
        anchors.left: source_scroll_bg.left
        anchors.leftMargin: listContentX/(listContentWidth - listWidth) * (root.width - sourceSize.width)
        visible: true
        width:  sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.ev_etc_graph_scroll
    }
}
