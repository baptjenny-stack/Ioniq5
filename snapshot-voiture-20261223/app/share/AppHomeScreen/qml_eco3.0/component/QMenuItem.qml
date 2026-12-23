import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QItem {
    id: root
//    anchors.fill: parent
    width: parent.width
    height: parent.height
    property alias fontBold: menuLabel.font.bold
    property alias fontLineHeight: menuLabel.lineHeight
    property alias labelLineCount: menuLabel.lineCount
    property alias labelIcon: menuLabel
    property int labelVerticalCenterOffset: 0
    property int iconTopMargin: 0
    property int iconTopMarginShadow: 0
    property alias editBgIcoSource: imgEdit.themeSource
    property var iconSource: [imgPath+iconN,imgPath+iconP, imgPath+iconF, imgPath+iconD]
    property bool firstPress: true
    property bool icoPressed: mouseArea.pressed && mouseArea.containsMouse && firstPress
    property bool icoSelected: isAVSelected
    property int  listType: 0
    property bool icoFocus: false
    property bool icoDim: customizeMode ? !model.visible : tonedown //model.visible is using for Media Gate
    property bool isDummy: isdummy
    property bool customizeState: false
    property string textNormalColor: HomeThemeHelper.normalTextColor

    Rectangle{
        anchors.fill: parent
        opacity: 0
        visible: isDummy
    }

    Q_ThemeImage{
        id: image_bg
        width: sourceSize.width
        height: sourceSize.height
        anchors.centerIn: imageItemP
        themeSource: imageIconN
    }

    Q_ThemeImage{
        id: imageItemP
        visible: icoPressed && !isDummy && !imgEdit.visible && !icoDim
//        width: parent.width - 4
        width: sourceSize.width
        height: sourceSize.height
        anchors.centerIn: parent
//        height: customizeState? 203 : parent.height
        themeSource: imageP
    }

    Q_ThemeImage{
        id: imageItemS
        visible: icoSelected && !imageItemP.visible && !customizeState && (listType === AppHome_Enum.E_LIST_MEDIA_GATE) && !icoDim
        width: parent.width - 4
        anchors.centerIn: parent
        height: customizeState? 203 : parent.height
        themeSource: imageS
    }

    Q_ThemeImage {
        id: imageItemN
        anchors.top: parent.top
        anchors.topMargin: iconTopMargin
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !icoDim && !isDummy
        themeSource: iconSource[0]
        scale: dragging&&(selectedItemId == itemID) ? 1.2 : 1
        Behavior on scale { NumberAnimation {duration: 100}}
    }

    Q_ThemeImage {
        id: imageItemD
        visible: icoDim && !isDummy
        anchors.fill: imageItemN
        themeSource: iconSource[3]
        scale: dragging&&(selectedItemId == itemID) ? 1.2 : 1
        Behavior on scale { NumberAnimation {duration: 100}}
    }
//    Q_ThemeImage{
//        id: shadow
//        anchors.top: parent.top
//        anchors.topMargin: iconTopMarginShadow
//        anchors.horizontalCenter: parent.horizontalCenter
//        source: defineModel.home_99_shadow
//    }

    QText{
        id: menuLabel
        visible: !isDummy && !isEmptyItem
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 12//dragging&&(selectedItemId == itemId) ? (parent.width * 1.2) - 10 : parent.width - 10
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: icoDim ? HomeThemeHelper.disableTextColor : (icoSelected && !customizeState && !icoPressed) ? HomeThemeHelper.selectedTextColor : HomeThemeHelper.normalTextColor
        opacity: icoDim ? 0.2 : 1
        font.pixelSize: ConstantModel.FONT_SIZE_33//dragging&&(selectedItemId == itemID) ? fontSize*1.2 : fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
        wrapMode: Text.Wrap
        anchors.verticalCenter: imageItemN.bottom
        anchors.verticalCenterOffset: labelVerticalCenterOffset
        text:TranslationsModel.getDefineLocalize(label) === "Bluetooth Audio" ? "Bluetooth \n Audio" : TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
        Behavior on font.pixelSize { NumberAnimation {duration: 100}}
        Behavior on width { NumberAnimation {duration: 100}}
    }
    Q_ThemeImage {
        id: imgEdit
        anchors.centerIn: parent
        width: parent.width
        height: customizeState? 203 : parent.height
        visible: editBgVisible && !isDummy
//        fillMode: Image.TileHorizontally
        z: -1
    }
}
