import QtQuick 2.0
import HMIEVENTS 1.0

QItem {
    id: root
    width: text.width + 40
    height: 90
    property var    iconsl:          [defineModel.co_btn_title_l_n,  defineModel.co_btn_title_l_f, defineModel.co_btn_title_l_p, ""]
    property var    iconsm:          [defineModel.co_btn_title_m_n,  defineModel.co_btn_title_m_f, defineModel.co_btn_title_m_p, ""]
    property var    iconsr:          [defineModel.co_btn_title_r_n,  defineModel.co_btn_title_r_f, defineModel.co_btn_title_r_p, ""]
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

    // for magnifying touch areas
    property real widthLeftMultiple: 1.0
    property real widthRightMultiple: 1.0
    property real heightTopMultiple: 1.0
    property real heightBottomMultiple: 1.0

    Q_ThemeImage {
        id: iconl; x: root.sourceX; y: root.sourceY
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: (mousePressed || mousePresseLong) ?iconsl[_PRESSED]:(AppHomeModel.focusHKThisApp && (root.focus  && root.parent.focus || forceFocus) )?iconsl[_FOCUSED]:iconsl[_NORMAL]
    }
    Q_ThemeImage {
        id: iconm
        anchors.left: iconl.right
        width: root.width - iconl.width - iconr.width
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        fillMode: Image.TileHorizontally
        themeSource: (mousePressed || mousePresseLong) ?iconsm[_PRESSED]:(AppHomeModel.focusHKThisApp && (root.focus  && root.parent.focus || forceFocus) )?iconsm[_FOCUSED]:iconsm[_NORMAL]
    }
    Q_ThemeImage {
        id: iconr
        anchors.left: iconm.right
        height: (iconHeight == 0)?sourceSize.height:root.iconHeight
        themeSource: (mousePressed || mousePresseLong) ?iconsr[_PRESSED]:(AppHomeModel.focusHKThisApp && (root.focus  && root.parent.focus || forceFocus) )?iconsr[_FOCUSED]:iconsr[_NORMAL]
    }
    QText {
        id: text
        z:3
        anchors.centerIn: parent
        anchors.verticalCenterOffset: labelYOffset
        horizontalAlignment: Text.AlignHCenter
        color: HomeThemeHelper.normalTextColor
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
        enabled: root.enabled
        onPressed: {
            mousePressed = true
            itemPressed()
        }
        onPositionChanged: {
            if(!containsMouse) {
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

