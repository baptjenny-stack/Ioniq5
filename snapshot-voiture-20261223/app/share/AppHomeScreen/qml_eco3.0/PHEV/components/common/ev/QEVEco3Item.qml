import QtQuick 2.0
import "../"

Item{

    property alias name: name.text
    property alias nameProperties: name
    property alias percent: percent.text
    property string iconImg: "ev/ev_ic_driving_distance.png"
    property string colortext: "#ccb249"
    property int widthtext: 270
    height: 60
    width: widthtext +63

    Q_ThemeImage{
        id: icon
        anchors.left: parent.left
        anchors.top: parent.top
        width:sourceSize.width
        height: sourceSize.height
        themeSource: iconImg
    }

    QText{
      id: name
      color: colortext
      width: widthtext
      font.family: "HKMC_FONT_B"
      font.pixelSize: 30
      horizontalAlignment: Text.AlignLeft
      verticalAlignment: Text.AlignVCenter
      lineHeight: 30
      lineHeightMode: Text.FixedHeight
      anchors.left: icon.right
      anchors.leftMargin: 3
      anchors.verticalCenter: icon.top
      anchors.verticalCenterOffset: 15
    }

    QText{
        id: percent
        color: colortext
        width: widthtext
        font.family: "HKMC_FONT_R"
        font.pixelSize: 27
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        lineHeight: 27
        lineHeightMode: Text.FixedHeight
        anchors.left: icon.right
        anchors.leftMargin: 3
        anchors.verticalCenter: icon.top
        anchors.verticalCenterOffset: 48
    }

}

