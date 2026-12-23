import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    Q_ThemeImage{
        id: imageItemP
        visible: icoPressed && !isDummy && !isEmptyItem && (!icoDim && !isUnsupported)
        width: parent.width
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.verticalCenter
            verticalCenterOffset: customizeState? (upItem? -2.25 : 2.25) : 0
        }

        height: customizeState? 204 : parent.height
        themeSource: imageP
//        fillMode: Image.TileHorizontally
    }

//    Q_ThemeImage{
//        id: image_bg
//        anchors.fill: imageItemP
//        themeSource: imageIconN
//    }

    Q_ThemeImage {
        id: imageItemN
        anchors.top: parent.top
        anchors.topMargin: iconTopMargin
        anchors.horizontalCenter: parent.horizontalCenter
        visible: (!icoDim && !isUnsupported) && !isDummy && !isEmptyItem
        themeSource: iconSource[0]
        scale: dragging&&(selectedItemId == itemID) ? 1.2 : 1
        Behavior on scale { NumberAnimation {duration: 100}}
    }
    Q_ThemeImage {
        id: imageItemD
        visible: (isUnsupported || icoDim) && !isDummy && !isEmptyItem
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
        visible: !isDummy && !isEmptyItem && labelVisible && !icoPressed && customizeState
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 12//dragging&&(selectedItemId == itemId) ? (parent.width * 1.2) - 10 : parent.width - 10
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: (icoDim || isUnsupported) ? HomeThemeHelper.disableTextColor : textNormalColor
        font.pixelSize: fontSize//dragging&&(selectedItemId == itemID) ? fontSize*1.2 : fontSize
        font.bold: fontBold
        opacity: ((AppHomeModel.dayLightSuffix === "#GUI_DAY") && (icoDim || isUnsupported)) ? 0.2 : ((AppHomeModel.dayLightSuffix === "#GUI_NIGHT") && (icoDim || isUnsupported)) ? 0.35 : 1
        lineHeightMode: Text.FixedHeight
        lineHeight: fontLineHeight
        wrapMode: Text.Wrap
        anchors.verticalCenter: imageItemN.bottom
        anchors.verticalCenterOffset: !customizeMode ? (38+((lineCount-1)*39)/2) : 25+((lineCount-1)*33)/2
        text:TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
        Behavior on font.pixelSize { NumberAnimation {duration: 100}}
        Behavior on width { NumberAnimation {duration: 100}}
    }

    QText{
        id: menuLabel_dummy
        visible: !isDummy && !isEmptyItem && labelVisible && !customizeState
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 12//dragging&&(selectedItemId == itemId) ? (parent.width * 1.2) - 10 : parent.width - 10
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: (icoDim || isUnsupported) ? HomeThemeHelper.disableTextColor : textNormalColor
        font.pixelSize: fontSize//dragging&&(selectedItemId == itemID) ? fontSize*1.2 : fontSize
        font.bold: fontBold
        opacity: ((AppHomeModel.dayLightSuffix === "#GUI_DAY") && (icoDim || isUnsupported)) ? 0.35 : ((AppHomeModel.dayLightSuffix === "#GUI_NIGHT") && (icoDim || isUnsupported)) ? 0.2 : 1
        lineHeightMode: Text.FixedHeight
        lineHeight: fontLineHeight
        wrapMode: Text.Wrap
        anchors.verticalCenter: imageItemN.bottom
        anchors.verticalCenterOffset: !customizeMode ? (38+((lineCount-1)*39)/2) : 25+((lineCount-1)*33)/2
        text:TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
        Behavior on font.pixelSize { NumberAnimation {duration: 100}}
        Behavior on width { NumberAnimation {duration: 100}}
    }
}
