import QtQuick 2.0
import "common"

Item {
    id: root
    property var slotID
    property alias sourceItem: home_item.source
    property alias iconLabel: id_label.text
    property bool isActiveDrag: false
    property bool isFromLefttList: false
    property int pos
    property bool icoFocus: false
    property bool icoMove: false

    width: isActiveDrag? home_bg_ic_change.width : container_drop.width
    height: isActiveDrag? home_bg_ic_change.height : container_drop.height

    Q_ThemeImage {
        id: container_drop
        height: sourceSize.height
        width: sourceSize.width
        themeSource: "image://AppHomeScreen/home/home_bg_edit_list_f.png"
        anchors.left: parent.left
        anchors.leftMargin: 7
        visible: icoFocus
    }

    Q_ThemeImage {
        id: home_bg_hightlight
        visible: icoFocus || (isActiveDrag && !isFromLefttList)
        anchors.top: parent.top
        anchors.topMargin: 15
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: "image://AppHomeScreen/home/home_bg_highlight.png"
    }

    Q_ThemeImage {
        id: home_bg_ic_change
        visible: isActiveDrag && !isFromLefttList
        anchors.left: parent.left
        height: sourceSize.height
        width: 252//sourceSize.width
        anchors.top: parent.top
        anchors.topMargin: 13
        anchors.leftMargin: 7
        themeSource: "image://AppHomeScreen/home/home_bg_ic_change.png"
    }

    Q_ThemeImage {
        id: home_item
        anchors.top: parent.top
        anchors.topMargin: 45
        anchors.horizontalCenter: parent.horizontalCenter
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
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.Wrap
    }
}
