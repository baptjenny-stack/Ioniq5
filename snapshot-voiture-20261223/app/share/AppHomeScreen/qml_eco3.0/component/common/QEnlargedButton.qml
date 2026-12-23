import QtQuick 2.0
import HMIEVENTS 1.0

QItem {
    id: root
    width: icon.width
    height: icon.height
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

    property alias mouseWidthLeftMultiple:      mouse.widthLeftMultiple
    property alias mouseWidthRightMultiple:     mouse.widthRightMultiple
    property alias mouseHeightTopMultiple:     mouse.heightTopMultiple
    property alias mouseHeightBottomMultiple:   mouse.heightBottomMultiple

    Q_ThemeImage {
        id: icon; x: root.sourceX; y: root.sourceY
        width: (iconWidth == 0)?sourceSize.width:root.iconWidth
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: enabled ? (mouse.pressed && mouse.containsMouse) | mousePressed ?icons[_PRESSED]:(AppHomeModel.focusHKThisApp && (root.focus  && root.parent.focus || forceFocus) )?icons[_FOCUSED]:icons[_NORMAL]:icons[_DISABLE]
    }
    QText {
        id: text
        z:3
        anchors.centerIn: parent
        anchors.verticalCenterOffset: labelYOffset
        horizontalAlignment: Text.AlignHCenter
    }
    QEnlargedMouseArea {
        id: mouse
        enabled: root.enabled
        onPressed: {
            mousePressed = false
            itemPressed()
        }
        onPositionChanged: {
            if(!containsMouse) {
//                mousePressed = true
//                mousePresseLong = true
//            } else {
                mousePressed = false
                mousePresseLong = false
            }
        }
        onCanceled: {
            mousePressed = false
            mousePresseLong = false
        }
        onReleased: {
            if(mousePressed || mousePresseLong) {
                if(usingBeepSound){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                itemReleased()
                mousePressed = false
                mousePresseLong = false
            }
        }
        onPressAndHold: {
            if(mousePressed) {
                mousePresseLong = true
                itemPressAndHold()
            }
        }
    }
}

