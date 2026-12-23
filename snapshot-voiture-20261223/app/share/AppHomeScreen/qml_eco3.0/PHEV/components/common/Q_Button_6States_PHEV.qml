import QtQuick 2.0
import HMIEVENTS 1.0

Q_Item {
    id: root
    usingBeepSound: true
    property var leftImages:["","","","","",""]
    property var middleImages:["","","","","",""]
    property var rightImages:["","","","","",""]

    property var themeHelperImages: ["", "", "", "", "",""]

    property alias  label:          text.text
    property alias  labelOpacity:   text.opacity
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelBold:      text.font.bold
    property alias  labelFont:      text.font.family
    property int    labelYOffset :  0
    property alias  labelX:         text.x
    property alias  labelY:         text.y
    property alias  labelWidth:     text.width
    property alias  labelHeight:    text.height
    property alias  lableLineHeight: text.lineHeight
    property alias  labelWrapMode: text.wrapMode
    property bool   isSelectedRoot: false
    property bool   itemIsFocused: false
    property bool   isReleased: false
    property bool   isDisable: false
    property int    sourceX: 0
    property int    sourceY: 0
    readonly property int _NORMAL:  0
    readonly property int _SELECTED:1
    readonly property int _PRESSED: 2
    readonly property int _DISABLED:3
    readonly property int _FOCUSED: 4
    readonly property int _SELECTED_FOCUSED: 5
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property bool allowSelect: true
    property int state: isDisable ? _DISABLED : (mousePressed |mousePressedLong ? _PRESSED :(itemIsFocused ? (isSelectedRoot && allowSelect ? _SELECTED_FOCUSED : _FOCUSED) : (isSelectedRoot && allowSelect ? _SELECTED :_NORMAL)))
    property int heightBox: 0
    property bool hideLine: false
    property int wLine: 0
    property bool isItemBottom: false

    Item{
        id: rectBackground
        x: sourceX
        y: sourceY
        height: heightBox == 0 ? iconHeight : heightBox
        width: iconWidth

        Q_LineImage{
            id: lineList
            width: wLine
            anchors{
                bottom: parent.bottom
            }
        }

        Q_ThemeImage{
            id: leftImage
            anchors.left: parent.left
            width: sourceSize.width
            height: heightBox == 0 ? sourceSize.height : heightBox
            themeSource: leftImages[root.state]
            visible: leftImages[root.state] === "" ? false : true
        }

        Q_ThemeImage{
            id: middleImage
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: leftImage.right
            width: iconWidth - leftImage.width - rightImage.width
            height: heightBox == 0 ? sourceSize.height : heightBox
            themeSource: root.middleImages[root.state]
            visible: middleImages[root.state] === "" ? false : true
        }

        Q_ThemeImage {
            id: rightImage
            anchors.right: parent.right
            width: sourceSize.width
            height: heightBox ==0 ? sourceSize.height : heightBox
            themeSource: rightImages[root.state]
            visible: rightImages[root.state] === "" ? false : true
        }

        Q_ThemeImage{
            id: theme_helper_image
            verticalAlignment: Image.AlignLeft
            visible: root.themeHelperImages[root.state] === "" ? false : true
            anchors.left: parent.left
            width: parent.width
            height: heightBox == 0 ? sourceSize.height : heightBox
            themeSource: root.themeHelperImages[root.state]
        }
    }

    QText {
        id: text
        width: parent.width
        height: parent.height
        horizontalAlignment: Text.AlignHCenter;
        verticalAlignment: Text.AlignVCenter
        anchors.centerIn: parent
        anchors.verticalCenterOffset: labelYOffset
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable
        onPressed: {
            mousePressed = true
            isReleased = false
            itemPressed()
        }
        onCanceled: {
            mousePressed = false
            mousePressedLong  = false
            itemCanceled()
        }
        onReleased: {
            if(mousePressed || mousePressedLong){
                if(usingBeepSound) QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                isReleased = true
                itemReleased()
            }
        }
        onPressAndHold: {
            itemPressAndHold()
            isReleased = false
        }
        onExited: {
            mousePressed = false
            mousePressedLong  = false
            itemExited()
        }
    }
}

