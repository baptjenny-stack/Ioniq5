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
    property bool   lineVisible: false
    property bool   lineTopVisible: false

    property alias btnWidth: rect.width
    property alias lineSource: line.themeSource
    property int btnHeight: 108
    property var leftImages:["","",""]
    property bool isSelectedRoot: false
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



    Item{
        visible: lineVisible
        id: rect2
        anchors.top: rect.bottom
        anchors.topMargin: -2
        height: line.height
        Q_ThemeImage{
            id: line
            anchors.left: parent.left
            themeSource: defineModel.co_bg_list_line_t1
            height: sourceSize.height
            width: sourceSize.width
        }
    }

    Item{
        visible: lineTopVisible
        id: rect3
        anchors.top: rect.top
        height: line.height
        Q_ThemeImage{
            id: linetop
            anchors.left: parent.left
            themeSource: defineModel.co_bg_list_line_t1
            height: sourceSize.height
            width: sourceSize.width
        }
    }

    Item{
        anchors.top: parent.top
        anchors.left: parent.left
        id: rect
        height: btnHeight
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: btnWidth
            height: (root.state === _PRESSED )? (root.height -2) : root.height
            themeSource: leftImages[root.state]
            visible: root.state!== _NORMAL
        }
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
