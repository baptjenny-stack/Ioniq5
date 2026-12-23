import QtQuick 2.0

Item {
    id: root
    property string souceicon: ""
    property int  widthbtn: 10

    Image {
        id: bg_graph_bar_
        source: souceicon
        anchors.fill: parent
    }
    Image {
        id: bg_graph_bar

        anchors.right: parent.left
        anchors.rightMargin: widthbtn
        source: isWideScreen? defineModel.nm_bg_graph_bar_01 : defineModel.nm_bg_graph_bar_01_c
        anchors.fill: parent
    }
}
