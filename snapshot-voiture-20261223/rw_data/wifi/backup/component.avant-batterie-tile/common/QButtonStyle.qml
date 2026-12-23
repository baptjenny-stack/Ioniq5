import QtQuick 2.3
import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Q_ThemeImage {
    id: root
    width: 100
    height: 95
    property var icons: ["", "", ""]
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property string labelFont: "HKMC_FONT_R"
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtWidth: text.contentWidth
    property bool txtElide: false
    property int eventID: -1
    property bool btnFocus: false
    property bool btnPressed: false
    property bool btnDisable: false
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
    property var leftImages: [defineModel.re_btn_bg_h486_l_n, defineModel.re_btn_bg_h486_l_p, defineModel.re_btn_bg_h486_l_f]
    property var middleImages: [defineModel.re_btn_bg_h486_m_n, defineModel.re_btn_bg_h486_m_p, defineModel.re_btn_bg_h486_m_f]
    property var rightImages: [defineModel.re_btn_bg_h486_r_n, defineModel.re_btn_bg_h486_r_p, defineModel.re_btn_bg_h486_r_f]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _FOCUSED: 2

    property int state: btnPressed? _PRESSED : (btnFocus? _FOCUSED : _NORMAL)
    property bool isvisbleQuietMode: false
    property string titlecomp: ""
    Item {
        id: rect
        anchors.fill: parent
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: parent.height
            themeSource: leftImages[root.state]
        }

        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            anchors.right: right_image.left
            themeSource: root.middleImages[root.state]
            height: parent.height
        }

        Q_ThemeImage {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: parent.height
            themeSource: rightImages[root.state]
        }

    }

//    Q_ThemeImage { //Button
//        id: buttonLed
//        x: 23
//        y: 17
//        themeSource: AppRearSeatModel.isQuietMode ? defineModel.re_led_on : defineModel.re_led_off
//        visible: isvisbleQuietMode
//    }

    QText {
        id: text
        anchors.centerIn: parent
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: ConstantModel.GENERAL_COLOR_WHITE
        opacity: btnDisable ? 0.1 : 1
        text: titlecomp
        wrapMode: Text.Wrap
        width: buttonLed.visible ? (parent.width - 128) : (parent.width - 46)
        height: lineCount === 1 ? 39 : 80
        horizontalAlignment: Text.AlignHCenter
        x: buttonLed.visible ? 64: 23
        elide: Text.ElideRight
        lineHeight: 39
        lineHeightMode: Text.FixedHeight
        verticalAlignment: Text.AlignVCenter
        visible: false
    }

    MouseArea {
        id: mouse
        anchors.fill: rect
        onPressed: {
            btnPressed = true;
            buttonPressed()
        }
        onCanceled: btnPressed = false
        onExited: btnPressed = false
        onPressAndHold: {
            if(containsMouse){
                buttonPressedAndHold()
            }
        }
        onReleased: {
            if(btnPressed){
                if(eventID != -1){
                    QML_Handler.qmlSendEvtKey(eventID);
                }
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonClicked()
                buttonRealeased()
            }else{
                buttonCanceled()
            }
            btnPressed = false
        }
    }
}
