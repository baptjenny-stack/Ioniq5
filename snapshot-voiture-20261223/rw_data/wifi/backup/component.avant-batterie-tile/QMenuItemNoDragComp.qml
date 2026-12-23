import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    property bool fontBold: false
    property int fontLineHeight: 39
    property bool labelVisible: true
    property int iconTopMargin: 51
    property int iconTopMarginShadow: 36
    property var iconSource: [imgPath+iconN,imgPath+iconP, imgPath+iconF, imgPath+iconD]
    property bool icoPressed: mouseArea.pressed && mouseArea.containsMouse && firstPress
    property bool icoFocus: false
    property bool icoDim: tonedown
    property bool isDummy: isdummy
    property string textNormalColor: HomeThemeHelper.normalTextColor

    Q_ThemeImage {
        id: imageIconNormal
        anchors.centerIn: parent
        themeSource: isEmptyItem ? "" : defineModel.home_bg_icon_n
    }

    Loader{
        id: imageItemPLoader
        source: !isDummy && !isEmptyItem && !icoDim ? "QMenuItemNoDragImagePComp.qml" : ""
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        visible: icoPressed
    }

    Loader {
        id: idDisplayIcon
        anchors.top: parent.top
        anchors.topMargin: iconTopMargin
        anchors.horizontalCenter: parent.horizontalCenter
        source: icoDim && !isDummy && !isEmptyItem ? "QMenuItemNoDragImageDComp.qml" : !icoDim && !isDummy && !isEmptyItem ? "QMenuItemNoDragImageNComp.qml" : ""
    }

    Loader {
        id: idDisplayText
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: idDisplayIcon.bottom
        width: parent.width - 10
        sourceComponent: !isDummy && !isEmptyItem && labelVisible ? menuLabel : undefined
    }

    Component {
        id: menuLabel
        QText{
            id: itemText
            visible: !isDummy && !isEmptyItem && labelVisible
            anchors.horizontalCenter: parent.horizontalCenter
//            width: parent.width - 12
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: icoDim ? HomeThemeHelper.disableTextColor : textNormalColor
            opacity: ((AppHomeModel.dayLightSuffix === "#GUI_DAY") && icoDim) ? 0.2 : ((AppHomeModel.dayLightSuffix === "#GUI_NIGHT") && icoDim) ? 0.35 : 1
            font.pixelSize: fontSize
            font.bold: fontBold
            lineHeightMode: Text.FixedHeight
            lineHeight: fontLineHeight
            wrapMode: Text.Wrap
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: (38+((lineCount-1)*39)/2)
            text: TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
            Component.onCompleted: {
                if(itemText.lineCount > 2)
                {
                    itemText.font.pixelSize = 27
                    itemText.anchors.verticalCenterOffset = (38+((lineCount-1)*27)/2)
                }
            }
        }
    }
}
