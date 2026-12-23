import QtQuick 2.0
import "../"

Item{

    property alias name: label.text
    property alias upValue: upValue.text
    property alias upUnit: upUnit.text
    property alias downValue: downValue.text
    property alias downUnit: downUnit.text

    height: 243
    width: 294

    Q_ThemeImage{
        id: bg_img
        anchors.left: parent.left
        anchors.top: parent.top
        width:sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.ev_etc_eu_battery_bg
    }

    QText {
        id: label
        width: 246
        font.pixelSize: 30
        lineHeightMode: Text.FixedHeight
        lineHeight: 36
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        color: HomeThemeHelper.normalTextColor
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.top
            verticalCenterOffset: 33 + 36 * (lineCount -1)/2
        }
    }

    QText{
      id: upValue
      font.pixelSize: 51
      horizontalAlignment: Text.AlignLeft
      verticalAlignment: Text.AlignVCenter
      color: HomeThemeHelper.normalTextColor
      width: contentWidth
      anchors {
          verticalCenter: parent.top
          verticalCenterOffset: 126
          left: parent.left
          leftMargin: 24
      }
    }


    QText{
      id: upUnit
      font.pixelSize: 30
      horizontalAlignment: Text.AlignLeft
      verticalAlignment: Text.AlignVCenter
      color: HomeThemeHelper.normalTextColor
      width: contentWidth
      anchors {
          verticalCenter: parent.top
          verticalCenterOffset: 134
          left: upValue.right
          leftMargin: 2
      }
    }


    QText{
      id: downValue
      font.pixelSize: 51
      horizontalAlignment: Text.AlignLeft
      verticalAlignment: Text.AlignVCenter
      color: HomeThemeHelper.normalTextColor
      width: contentWidth
      anchors {
          verticalCenter: parent.top
          verticalCenterOffset: 203
          left: parent.left
          leftMargin: 24
      }
    }

    QText{
      id: downUnit
      font.pixelSize: 30
      horizontalAlignment: Text.AlignLeft
      verticalAlignment: Text.AlignVCenter
      color: HomeThemeHelper.normalTextColor
      width: contentWidth
      anchors {
          verticalCenter: parent.top
          verticalCenterOffset: 211
          left: downValue.right
          leftMargin: 2
      }
    }
}

