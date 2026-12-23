import QtQuick 2.0
import "./"
import HMIEVENTS 1.0
import "../../../component/common"

QItem{
    id: root

    property alias  label:          text.text
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelBold:      text.font.bold
    property alias  labelFont:      text.font.family
    property int    labelYOffset :  0
    property bool   lineVisible: true

    property alias btnWidth: rect.width
    property int btnHeight: 96
    property var leftImages:["","",""]
    property var middleImages:["","",""]
    property var rightImages:["","",""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property bool isExit: false
    property bool isRelease: false

    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _DISABLE: 3

    property int state: mousePressed |mousePresseLong ? _PRESSED :(isSelectedRoot==true ? _SELECTED : _NORMAL);

    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        height: btnHeight
        color: "transparent"
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: leftImages[root.state]
        }

        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            width: btnWidth - left_image.width - right_image.width//sourceSize.width
            height: sourceSize.height
            themeSource: root.middleImages[root.state]
        }

        Q_ThemeImage {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: rightImages[root.state]
        }
    }

    Q_ThemeImage{
        id: rect2
        visible: root.state == _NORMAL
        fillMode: Image.TileHorizontally
        verticalAlignment: Image.AlignLeft
        anchors.left: parent.left
        anchors.bottom: rect.bottom
        width: btnWidth
        height: sourceSize.height
        themeSource: defineModel.co_bg_bottom_tabline
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable
        onPressed: {
            console.log("onPressedButton")
            if(!isExit){
                itemPressed()
                isRelease = false
            }
        }

        onExited: {
            console.log("onExited")
            mousePressed = false
            mousePresseLong  = false
            if(isRelease){
                isRelease = false
                return
            }
            isExit = true
        }

        onCanceled: {
            mousePressed = false
            mousePresseLong = false
        }
        onReleased: {
            isRelease = true
            if((mousePressed || mousePresseLong) && !isExit){
                console.log("onReleasedButton")
                if(usingBeepSound){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                }
                itemReleased()
            }else
            {
                mousePressed = false
                mousePresseLong = false
            }
            isExit = false
        }
        onPressAndHold: {
            console.log("onPressAndHoldButton")
            if(!isExit){
                mousePresseLong = true
                itemPressAndHold()
            }
        }
    }
    QText {
        id: text
//        y: root.sourceY
        anchors.centerIn: rect
        anchors.verticalCenterOffset: labelYOffset
        font.family: "HKMC_FONT_R"
    }


    Component.onCompleted: {
        if(width === 0)
            width = rect.width
        if(height === 0)
            height = rect.height
    }

}
