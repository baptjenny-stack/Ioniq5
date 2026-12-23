import QtQuick 2.0


Item
{
    id: root
    clip: false
    height: originText.height
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property alias text: originText
    property int fontSize : 30
    property int lHeight : 39
    property int fontStyle : Text.Normal
    property color color: isDay? "#000000"  : "#FFFFFF"
    property bool isFocus: false
    property int paintedWidth: 0
    property bool fontBold: false
    property alias fontSpacing: originText.font.wordSpacing
    property alias lineCount: originText.lineCount

    Q_Text {
        id: originText
        anchors.left: parent.left
        font.pixelSize: fontSize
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
