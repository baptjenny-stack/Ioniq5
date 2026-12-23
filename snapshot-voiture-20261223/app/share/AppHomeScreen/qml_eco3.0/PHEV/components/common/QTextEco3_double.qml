import QtQuick 2.0


Item {
    property string value: ""
    property alias colorValue: value_.color
    property alias fontSizeValue: value_.font.pixelSize
    property alias widthValue: value_.width
    property alias valueProperty: value_

    property string unit: ""
    property alias colorUnit: unit_.color
    property alias fontSizeUnit: unit_.font.pixelSize
     property alias widthUnit: unit_.width
     property alias unitProperty: unit_

    property int spacing: 10
    property int offset : 3
    height: value_.font.pixelSize
    width: value_.width + unit_.width + spacing

    QText {
        id: value_
        text: value
        color: "#c5d4dc"
        font.pixelSize: 28
        font.family: "HKMC_FONT_B"
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignRight
        lineHeightMode: Text.FixedHeight
        lineHeight: this.font.pixelSize
    }

    QText {
        id: unit_
        text: unit
        anchors.left: value_.right
        anchors.leftMargin: spacing
        anchors.verticalCenter:  value_.verticalCenter
        anchors.verticalCenterOffset: offset
        color: "#ffffff"
        font.pixelSize: 24
        font.family: "HKMC_FONT_R"
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        lineHeightMode: Text.FixedHeight
        lineHeight: this.font.pixelSize
    }

}



