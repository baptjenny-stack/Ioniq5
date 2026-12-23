import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import "../../../component/common"

Item{
    id: root

    property alias  label:          text.text
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelBold:      text.font.bold
    property alias  labelFont:      text.font.family
    property int    labelYOffset :  0

    property alias btnWidth: top_image.width
    property alias btnHeight: rect.height
    property string topImages:""
    property string middleImages:""
    property string botImages:""
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0

    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        width: btnWidth
        color: "transparent"
        Q_ThemeImage{
            id: top_image
            anchors.top: parent.top
            width: sourceSize.width
            height: sourceSize.height
            themeSource: topImages
        }

        Q_ThemeImage{
            fillMode: Image.TileVertically
            verticalAlignment: Image.AlignTop
            anchors.top: top_image.bottom
            width: btnWidth// sourceSize.width
            height: btnHeight - top_image.height - bot_image.height
            themeSource: middleImages
        }

        Q_ThemeImage {
            id: bot_image
            anchors.bottom: parent.bottom
            width: btnWidth//sourceSize.width
            height: sourceSize.height
            themeSource: botImages
        }

    }
    Text {
        id: text
        anchors.centerIn: rect
        anchors.verticalCenterOffset: labelYOffset
        font.family: "HKMC_FONT_B"
    }


    Component.onCompleted: {
        if(width === 0)
            width = rect.width
        if(height === 0)
            height = rect.height
    }

}
