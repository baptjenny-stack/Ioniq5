import QtQuick 2.0
import HMIEVENTS 1.0

MouseArea {
    id: root
    property real widthLeftMultiple: 1.0
    property real widthRightMultiple: 1.0
    property real heightTopMultiple: 1.0
    property real heightBottomMultiple: 1.0

    property var customParent: parent

    width: (widthLeftMultiple + widthRightMultiple)*(customParent.width/2)
    height: (heightTopMultiple + heightBottomMultiple)*(customParent.height/2)
    anchors {
        left: customParent.left
        leftMargin: (1 - widthLeftMultiple) * customParent.width/2
        top: customParent.top
        topMargin: (1 - heightTopMultiple) * customParent.height/2
    }
}

