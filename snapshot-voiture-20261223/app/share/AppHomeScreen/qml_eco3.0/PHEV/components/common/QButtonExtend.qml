import QtQuick 2.0
import HMIEVENTS 1.0

QItem {
    id: root
    property var    icons:          ["","","",""]
    property alias  label:          text.text
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelFont :     text.font.family
    property alias  txtBold :       text.font.bold
    property int    labelYOffset :  0

    property int sourceX: 0
    property int sourceY: 0
    readonly property int _NORMAL: 0
    readonly property int _FOCUSED: 1
    readonly property int _PRESSED: 2
    readonly property int _DISABLE: 3

    property int iconWidth: 0
    property int iconHeight: 0

    property bool usingMirror: false
    property bool isExit: false
    property bool isRelease: false
    property bool mouseEnable: true
    property bool isArrowButton: false

    property real widthLeftMultiple: 1.0
    property real widthRightMultiple: 1.0
    property real heightTopMultiple: 1.0
    property real heightBottomMultiple: 1.0
    property bool enabled: true

    width: icon.width
    height: icon.height

    Q_ThemeImage {
        id: icon; x: root.sourceX; y: root.sourceY
        width: (iconWidth == 0)?sourceSize.width:root.iconWidth
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: root.enabled ? (mousePressed | mousePresseLong) ? icons[_PRESSED]
                                                                     :(root.focus  && root.parent.focus || forceFocus) ? icons[_FOCUSED]
                                                                                                                       : icons[_NORMAL]
        :icons[_DISABLE]
    }

    QText {
        id: text
        z:3
        anchors.centerIn: parent
        anchors.verticalCenterOffset: labelYOffset
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        id: mouse
        width: (widthLeftMultiple + widthRightMultiple)*(parent.width/2)
        height: (heightTopMultiple + heightBottomMultiple)*(parent.height/2)
        anchors {
            left: parent.left
            leftMargin: (1 - widthLeftMultiple) * parent.width/2
            top: parent.top
            topMargin: (1 - heightTopMultiple) * parent.height/2
        }
        enabled: root.mouseEnable
        propagateComposedEvents: isArrowButton
        onPressed: {
            console.log("onPressedButton")
            if (isArrowButton)
            {
                mouse.accepted = false
            }
            else
            {
                if(!isExit){
                    itemPressed()
                    isRelease = false
                }
            }
        }

        onExited: {
            console.log("onExited")
            mousePressed = false
            mousePresseLong  = false
            itemCanceled()
            if(isRelease){
                isRelease = false
                return
            }
            isExit = true
        }

        onCanceled: {
            mousePressed = false
            mousePresseLong = false
            itemCanceled()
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
}

