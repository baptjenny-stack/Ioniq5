import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QItem {
    id: root
    anchors.fill: parent
    property bool firstPress: true
    property bool isEmptyItem: false

    Loader {
        id: loaderContent
        anchors.fill: parent
        source: isEmptyItem ? "" : "QMenuItemNoDragComp.qml"
    }


}
