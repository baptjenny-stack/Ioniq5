import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0
import "../../component"
import "../../component/common"

QItem{
    id: root
    property alias  label:          text.text
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelBold:      text.font.bold
    property alias  labelFont:      text.font.family
    property int    labelYOffset :  0
    property bool   lineVisible:    true
    property alias  btnWidth:       rect.width
    property alias  btnHeight:      left_image.height
    property var    leftImages:     ["","","",""]
    property var    middleImages:   ["","","",""]
    property var    rightImages:    ["","","",""]
    property bool   isSelectedRoot: false
    property int    sourceY:        0
    property int    sourceX:        0
    property bool   mouseEnable:    true
    property bool   allowNormal:    false
    readonly property int _NORMAL:  0
    readonly property int _SELECTED:1
    readonly property int _PRESSED: 2
    readonly property int _FOCUSED: 3
    readonly property int _DISABLE: 4

    property int state: (mouse.pressed && mouse.containsMouse) | mousePressed |mousePresseLong ? _PRESSED :(isSelectedRoot==true ? _SELECTED : (root.focus?_FOCUSED:_NORMAL));
    Item{
        visible: lineVisible
        id: rect2
        anchors.top: rect.bottom
        height: left_line_image.height
        Q_ThemeImage{
            id: left_line_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_l
        }
        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_line_image.right
            width: btnWidth - left_line_image.width - right_list_image.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_m
        }
        Q_ThemeImage {
            id: right_list_image
            anchors.right: parent.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_r
        }
    }
    Item{
        x: sourceX
        y: sourceY
        id: rect
        height: btnHeight
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: leftImages[root.state]
            visible: allowNormal ? true : root.state!== _NORMAL
        }
        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            visible: allowNormal ? true : root.state!==_NORMAL
            anchors.left: left_image.right
            width: btnWidth - left_image.width - right_image.width
            height: sourceSize.height
            themeSource: root.middleImages[root.state]
        }
        Q_ThemeImage {
            visible: allowNormal ? true : root.state!==_NORMAL
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: rightImages[root.state]
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable
        onPressed: {
            itemPressed()
        }
        onPositionChanged: {
            if(containsMouse)
                mousePressed = true
            else
                mousePressed = false
        }
        onCanceled: {
            mousePressed = false
            mousePresseLong  = false
        }
        onReleased: {
            if(usingBeepSound){
               // QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
            if(mousePressed || mousePresseLong){
                itemReleased()
            }
        }
        onPressAndHold: {
            itemPressAndHold()
        }
    }
    QText {
        id: text
        anchors.centerIn: rect
        anchors.verticalCenterOffset: labelYOffset
        textBold: true
    }
    Component.onCompleted: {
        if(width === 0)
            width = rect.width
        if(height === 0)
            height = rect.height
    }

}

