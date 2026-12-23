import QtQuick 2.0
import HMIEVENTS 1.0

import "../../component/common"

Q_ThemeImage {
    id: root
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property var icons: ["", "", ""]
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtOpacity: text.opacity
    property alias txtWidth: text.contentWidth
    property bool txtElide: false
    property int eventID: -1
    property bool btnFocus: false
    property bool btnPressed: false
    property bool btnDisable: false
    property bool btnSelected: false
    property bool btnPressAndHold: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    themeSource: (btnPressed)?icons[1]:(btnFocus)?icons[2]:icons[0]
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    property alias mirror: root.mirror

    property alias btnWidth: rect.width
    property alias btnHeight: left_image.height
    property var leftImages:["","","", "", ""]
    property var middleImages:["","","", "", ""]
    property var rightImages:["","","", "", ""]
    property var bgImage:["", "", "", ""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _FOCUSED: 2
    readonly property int _SELECTED: 3
    property int state: btnPressed? _PRESSED : (btnFocus? _FOCUSED : btnSelected ? _SELECTED : _NORMAL)
    property bool isVisibleToggle: false
    property string sourceToggle_n: ""
    property string sourceToggle_p: ""
    property bool isAuto: false
    property bool mountEnable: true

    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        width: btnWidth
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
            id: middle_image
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            width: btnWidth - left_image.width - right_image.width//sourceSize.width
            height: left_image.height
            themeSource: btnDisable ? middleImages[4] : root.middleImages[root.state]
        }

        Q_ThemeImage {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: left_image.height
            themeSource: rightImages[root.state]
        }

        Q_ThemeImage {
            id: bgBtn
            anchors.fill: parent
            themeSource: bgImage[root.state]
        }
    }


    Text {
        id: text
        anchors.centerIn: rect
        font.pixelSize: 20
        visible: (!clipText)
        width: (text.contentWidth > 200) ? 190 : text.contentWidth
        elide: (txtElide) ? Text.ElideRight : Text.ElideNone
        horizontalAlignment:  Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: "HKMC_FONT_R"
    }

    Q_ThemeImage {
        x: 12
        y: 18
        visible: isVisibleToggle
        themeSource: isAuto ? sourceToggle_p : sourceToggle_n
    }

    MouseArea {
        id: mouse
        anchors.fill: rect
        enabled: mountEnable
        onPressed: {
            btnPressed = true;
            buttonPressed()
        }
        onCanceled: {
            btnPressAndHold = false
            btnPressed = false
        }
        onExited: {
            btnPressAndHold = false
            btnPressed = false
        }
        onPressAndHold: {
            if(containsMouse){
                btnPressAndHold = true;
                buttonPressedAndHold()
            }
        }
        onReleased: {
            if(btnPressed){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonClicked()
                buttonRealeased()
            }
            else{
                buttonCanceled()
            }
            btnPressed = false
            btnPressAndHold = false
        }
    }
}
