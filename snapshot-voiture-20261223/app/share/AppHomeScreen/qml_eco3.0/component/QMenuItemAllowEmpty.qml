import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QItem {
    id: root
    anchors.fill: parent
    property bool fontBold: false
    property int fontLineHeight: 39
    property bool labelVisible: true
    property int iconTopMargin: 0
    property int iconTopMarginShadow: 0
    property var iconSource: [imgPath+iconN,imgPath+iconP, imgPath+iconF, imgPath+iconD]
    property bool firstPress: true
    property bool icoPressed: mouseArea.pressed && mouseArea.containsMouse && firstPress
    property bool icoFocus: false
    property bool icoDim: customizeMode ? false : tonedown
    property bool isDummy: isdummy
    property bool customizeState: false
    property bool isEmptyItem: false
    property bool isUnsupported: false
    property bool upItem: false
    property string textNormalColor: HomeThemeHelper.normalTextColor

    Q_ThemeImage{
        id: image_bg
        width: sourceSize.width
        height: sourceSize.height
        anchors.top: parent.top
        anchors.topMargin: dragging&&(selectedItemId == itemID) ? 46 : 2
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: isEmptyItem ? "" : imageIconN
        scale: dragging&&(selectedItemId == itemID) ? 1.2 : 1
        Behavior on scale { NumberAnimation {duration: 100}}
    }
    Loader {
        id: loaderContent
        anchors.fill: parent
        source: isEmptyItem ? "" : "QMenuItemAllowEmptyComp.qml"
    }


}
