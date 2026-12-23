import QtQuick 2.0


Text {
    property alias fontSize: txt.font.pixelSize

    id: txt
    color: HomeThemeHelper.normalTextEVColor
    font.pixelSize: 39
    font.family: "HKMC_FONT_R"
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignLeft
    wrapMode: Text.WordWrap
    lineHeightMode: Text.FixedHeight
    lineHeight: this.font.pixelSize

    property bool  textBold: false
}

