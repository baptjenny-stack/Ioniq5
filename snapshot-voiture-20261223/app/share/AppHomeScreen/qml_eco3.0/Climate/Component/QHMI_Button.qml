import QtQuick 2.0
import HMIEVENTS 1.0

import "../../component/common"

Q_ThemeImage {
    id: root
    width: sourceSize.width
    height: sourceSize.height
    property var icons: ["", "", "", "", ""]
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
    property bool outputBeepOnPressAndHold: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    themeSource: btnDisable ? (icons[_DISABLE] === "undefined" ? "": icons[_DISABLE]) : ((btnPressed)? icons[_PRESSED]: ((btnFocus) ? icons[_FOCUSED]: icons[_NORMAL]))
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    property alias mirror: root.mirror

    property alias btnWidth: rect.width
    property alias btnHeight: left_image.height
    property var leftImages:["", "", "", "", ""]
    property var middleImages:["", "", "", "", ""]
    property var rightImages:["", "", "", "", ""]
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
    readonly property int _DISABLE: 4
    property int state: btnDisable ? _DISABLE : (btnPressed? _PRESSED : (btnFocus? _FOCUSED : btnSelected ? _SELECTED : _NORMAL))
    property bool isVisibleToggle: false
    property string sourceToggle_n: ""
    property string sourceToggle_p: ""
    property bool isAuto: false
    property bool mountEnable: true
    property int offsetValue: 0
    property bool isAutoBtn: false
    property int multiAutoBlower: 0
    property int levelAutoBlower: 0
    property var ledImageType3:[[defineModel.clm_btn_led_02_off, defineModel.clm_btn_led_02_off, defineModel.clm_btn_led_02_off],
                                [defineModel.clm_btn_led_02_off, defineModel.clm_btn_led_02_off, defineModel.clm_btn_led_02_off],
                                [defineModel.clm_btn_led_02_on, defineModel.clm_btn_led_02_on, defineModel.clm_btn_led_02_on],
                                [defineModel.clm_btn_led_02_on, defineModel.clm_btn_led_02_on, defineModel.clm_btn_led_02_off],
                                [defineModel.clm_btn_led_02_on, defineModel.clm_btn_led_02_off, defineModel.clm_btn_led_02_off],
    ]
    property alias mouseAreaScale: mouse.scale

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
            themeSource: btnDisable ? leftImages[_DISABLE] : leftImages[root.state]
        }

        Q_ThemeImage{
            id: middle_image
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            width: btnWidth - left_image.width - right_image.width//sourceSize.width
            height: left_image.height
            themeSource: btnDisable ? middleImages[_DISABLE] : root.middleImages[root.state]
        }

        Q_ThemeImage {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: left_image.height
            themeSource: btnDisable ? rightImages[_DISABLE] : rightImages[root.state]
        }
    }

    Text {
        id: text
        anchors {
            verticalCenter: rect.verticalCenter
            verticalCenterOffset: 0
            left: rect.left
            leftMargin: (isVisibleToggle && isAutoBtn && (multiAutoBlower === 1 || multiAutoBlower === 2)) ? 76 : (rect.width - text.width)/2
        }
        font.pixelSize: 20
        visible: (!clipText)
        width: (text.contentWidth > 200) ? 190 : text.contentWidth
        elide: (txtElide) ? Text.ElideRight : Text.ElideNone
        horizontalAlignment:  Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: "HKMC_FONT_R"
    }

//    Q_ThemeImage {
//        anchors.left: parent.left
//        anchors.leftMargin: 23
//        anchors.verticalCenter: text.verticalCenter
//        visible: isVisibleToggle && !isAutoBtn
//        themeSource: isAuto ? sourceToggle_p : sourceToggle_n
//    }

    Loader{
        id: ldLedImage
        sourceComponent: {
             if(isVisibleToggle && isAutoBtn){
                if(multiAutoBlower === 1 || multiAutoBlower === 2){
                    return three_led_level
                }
//                else{
//                    return one_led
//                }
            }
        }
    }

    Component{
        id: three_led_level
        Item {
            width: top_level.width
            height: 72
            visible:isVisibleToggle && isAutoBtn
            anchors{
                top: parent.top
                topMargin: 18
                left: parent.left
                leftMargin: 23
            }

            Q_ThemeImage {
                id: top_level
                anchors{
                    left: parent.left
                    top: parent.top
                }
                themeSource: ledImageType3[levelAutoBlower][2]
            }
            Q_ThemeImage {
                id: mid_level
                anchors{
                    left: parent.left
                    top: top_level.top
                    topMargin: 21
                }
                themeSource: ledImageType3[levelAutoBlower][1]
            }

            Q_ThemeImage {
                id: bottom_level
                anchors{
                    left: parent.left
                    top: mid_level.top
                    topMargin: 21
                }
                themeSource: ledImageType3[levelAutoBlower][0]
            }

        }
    }

    Component{
        id: one_led
        Q_ThemeImage {
            anchors{
                left: parent.left
                leftMargin: 23
                top: parent.top
                topMargin: 23
            }
            themeSource: isAuto ? sourceToggle_p : sourceToggle_n
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: rect
        enabled: mountEnable
        onPressed: {
            btnPressed = true
            buttonPressed()
        }
        onCanceled: {
            if(btnPressed) {
                btnPressAndHold = false
                btnPressed = false
                buttonCanceled()
            }
        }
        onExited: {
            if(btnPressed) {
                btnPressAndHold = false
                btnPressed = false
                buttonCanceled()
            }
        }
        onPressAndHold: {
            if(containsMouse) {
                btnPressAndHold = true;
                if(outputBeepOnPressAndHold == true){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                buttonPressedAndHold()
            }
        }
        onReleased: {
            if(btnPressed){
                if(!btnPressAndHold || !outputBeepOnPressAndHold){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }

                buttonClicked()
                buttonRealeased()
            }

            btnPressed = false
            btnPressAndHold = false
        }
    }
}
