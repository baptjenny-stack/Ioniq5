import QtQuick 2.0
import "common"

Item {
    id: root
    property var slotID
    property alias sourceItem: home_item.source
    property alias iconLabel: id_label.text
    property bool isActiveDrag: false
    property bool isFromLefttList: false

    signal swapSource(var slotIDSelected, var slotIDUnSelected)
    width: container_drap.width
    height: container_drap.height

    Q_ThemeImage {
        id: container_drap
        height: sourceSize.height
        width: sourceSize.width
        themeSource: "image://AppHomeScreen/home/home_bg_edit_list_move.png"
        anchors.left: parent.left
        anchors.leftMargin: 7
        visible: isActiveDrag
    }

    QText {
        id: id_label
        width: 240//id_label.contentWidth
        height: id_label.contentHeight
        anchors.top: parent.top
        anchors.topMargin: 182 - font.pixelSize
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeight: 30
        font.pixelSize: 30
        visible: !isActiveDrag || (isActiveDrag && !isFromLefttList)
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.Wrap
    }
    Q_ThemeImage {
        id: home_item
        visible: isActiveDrag && isFromLefttList
        anchors.centerIn: parent
    }

    DropArea {
        id: id_drop
        anchors.fill: parent
        enabled: !isActiveDrag

        onEntered: {
//            console.log("onEntered")
        }

        onDropped: {
            console.log("drop target:" + root.slotID)
            console.log("drop themeSource:" + drag.source.slotID)
            swapSource(drag.source.slotID, root.slotID)

            root.slotID     = drag.source.slotID
            root.sourceItem = drag.source.sourceItem
            root.iconLabel      = drag.source.iconLabel
        }
    }

    Drag.active: isActiveDrag
    Drag.hotSpot.x: root.width / 2
    Drag.hotSpot.y: root.height / 2
}
