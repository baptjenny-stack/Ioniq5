import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: item1
    width: 254
    height: 183
    property int pageIndex: 0 // index of page that the item belong to
    property int itemIndex: 0 // index of item in the menu list
    property int itemId: 0
    property alias itemName: text.text
    property alias itemKiaName: textKia.text
    property alias fontSize: text.font.pixelSize
    property alias fontColor: text.color
    property alias fontKiaColor: textKia.color
    property alias fontBold: text.font.bold
    property alias  lineLVisible:   lineL.visible
    property alias  lineRVisible:   lineR.visible
    property alias  maskEditVisible:   imgEdit.visible
    property var iconSource: []
    property int iconVisible: 0
    readonly property int visibleIcoN: 0
    readonly property int visibleIcoP: 1
    readonly property int visibleIcoF: 2
    readonly property int visibleIcoD: 3
    property bool icoPressed: false
    property bool icoFocus: false
    property bool icoDim: false
    property bool isDummy: false
    property int x_icon: 78
    property int y_icon: 12
    property int  y_recText: 99

    Rectangle{
        anchors.fill: parent
        opacity: 0
        visible: isDummy
    }
    Q_ThemeImage {
        id: lineL
        x: 0
        y: 0
    }
    Q_ThemeImage {
        id: lineR
        x: parent.width - 1
        y: 12
//        themeSource: "image://AppHomeScreen/home/home_bg_divider_main_menu.png"
    }

    Q_ThemeImage {
        id: image_bg
        anchors.centerIn: parent
        themeSource: defineModel.home_bg_icon_n
    }

    Q_ThemeImage {
        id: imageItemF; x: x_icon; visible: icoFocus && (!icoPressed ) && !isDummy
        y: 0; themeSource: iconSource[2]
    }
    Q_ThemeImage {
        id: imageItemP
        width: parent.width
        height: parent.height
        x: 0; visible: icoPressed  && !isDummy
        y: 0; themeSource: iconSource[1]
    }

    Q_ThemeImage {
        id: imageItemN;
        x: x_icon;  visible: !(icoDim) && !isDummy
        y: y_icon; themeSource: iconSource[0]
    }
    Q_ThemeImage {
        id: imageItemD;
        x: x_icon; visible: icoDim && !isDummy
        y: y_icon; themeSource: iconSource[3]
    }
    Item {
        id: rec_text
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        width: parent.width
        height: 60
        visible: !isDummy
        QText {
            id: text
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: text.lineCount === 1? 35 : (18 + (text.lineCount - 1) * 33 / 2)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
            width: parent.width - 16
            font.pixelSize: 33
            lineHeightMode: Text.FixedHeight
            lineHeight: 33
        }
    }

    Item {
        id: rec_textKia
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 61
        width: parent.width
        height: 39
        visible: !isDummy
        QText {
            id: textKia
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            width: parent.width - 12
            lineHeightMode: Text.FixedHeight
            lineHeight: 39
        }
    }

    Q_ThemeImage {
        id: imgEdit
    }
}

