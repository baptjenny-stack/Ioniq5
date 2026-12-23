import QtQuick 2.0

Item
{
    id: root
    clip: false
    height: originText.height

    property alias text: originText
    property int fontSize : 30
    property int lHeight : 39
    property int fontStyle : Text.Normal
    property color color: "#ffffff"
    property bool isFocus: false
    property int paintedWidth: 0
    property bool fontBold: false
    property alias fontSpacing: originText.font.wordSpacing
    property alias lineCount: originText.lineCount

    QText {
        id: originText
        anchors.left: parent.left
        fontSize: root.fontSize
        font.bold: fontBold
        color: root.color
        text: parent.text
        wrapMode: Text.Wrap
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        style: fontStyle
        lineHeight: lHeight
        lineHeightMode: Text.FixedHeight
    }
}

