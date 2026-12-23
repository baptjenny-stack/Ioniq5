import QtQuick 2.0
import HMIEVENTS 1.0


QItem {
    id: root
    property var    iconsl:          [defineModel.co_btn_title_l_n,  defineModel.co_btn_title_l_f, defineModel.co_btn_title_l_p, defineModel.co_btn_title_l_d]
    property var    iconsm:          [defineModel.co_btn_title_m_n,  defineModel.co_btn_title_m_f, defineModel.co_btn_title_m_p, defineModel.co_btn_title_m_d]
    property var    iconsr:          [defineModel.co_btn_title_r_n,  defineModel.co_btn_title_r_f, defineModel.co_btn_title_r_p, defineModel.co_btn_title_r_d]
    property alias  label:          text.text
    property alias  labelProperty:  text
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
    property bool  enabled: true
    property bool isShowNaviIcon: false

    width: text.width + 40
    height: 90

    Q_ThemeImage {
        id: iconl; x: root.sourceX; y: root.sourceY
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: root.enabled ? (mousePressed || mousePresseLong) ?iconsl[_PRESSED]:(/*AppHomeModel.focusHKThisApp &&*/ (root.focus  && root.parent.focus || forceFocus) )?iconsl[_FOCUSED]:iconsl[_NORMAL]:iconsl[_DISABLE]
    }

    Q_ThemeImage {
        id: iconm
        anchors.left: iconl.right
        width: root.width - iconl.width - iconr.width
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        fillMode: Image.TileHorizontally
        themeSource: root.enabled ? (mousePressed || mousePresseLong) ?iconsm[_PRESSED]:(/*AppHomeModel.focusHKThisApp &&*/ (root.focus  && root.parent.focus || forceFocus) )?iconsm[_FOCUSED]:iconsm[_NORMAL]:iconsm[_DISABLE]
    }

    Q_ThemeImage {
        id: iconr
        anchors.left: iconm.right
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: root.enabled ? (mousePressed || mousePresseLong) ?iconsr[_PRESSED]:(/*AppHomeModel.focusHKThisApp &&*/ (root.focus  && root.parent.focus || forceFocus) )?iconsr[_FOCUSED]:iconsr[_NORMAL]:iconsr[_DISABLE]
    }

    Item {
        id: naviIcon
        anchors.fill: parent
        visible: root.isShowNaviIcon
        Q_ThemeImage {
            anchors.centerIn: parent
            themeSource: root.enabled ? defineModel.ev_ic_default_n : defineModel.ev_ic_default_d
        }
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
        anchors.fill: parent
        enabled: root.enabled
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
}

