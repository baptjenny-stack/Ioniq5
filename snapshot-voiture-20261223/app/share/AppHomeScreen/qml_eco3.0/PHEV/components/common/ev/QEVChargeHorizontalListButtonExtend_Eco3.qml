import QtQuick 2.0
import "../"
import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

QItem{
    id: root

    width: 1280
    height: 108
    property alias btnWidth: root.width
    property alias btnHeight: root.height

    property alias  label:          text.text
    property alias  percent:        percent.text
//    property alias iconloading: loadingIcon.visible
    property bool iconloading: false
    property alias boxOpacity: idIco.opacity

    property int state_updown: 0
    property bool long_button: true
    property int textwidth: 1064
    property var arrowSource: [defineModel.ev_ic_arrow_down_n,defineModel.ev_ic_arrow_up_n,defineModel.ev_ic_arrow_down_d,defineModel.ev_ic_arrow_down_d]
    property var leftImages: [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p]

    usingBeepSound: true
    property bool isSelectedRoot: false
    property bool mouseEnable: true
    property bool isRelease: false
    property bool isExit: false
    property bool isbackgroundlist: false
    property alias defogVisible: idAutoStatus.visible

    property bool is3Image:idTonggleBtn.is3Image
    property string imagePattern:idTonggleBtn.imagePattern

    property bool use_button: false
    property bool on_button: true
    property bool usingArrow: false
    property bool mouseArrow: false


    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _DISABLE: 3
    property bool usingline: true

    property int state: mousePressed |mousePresseLong ? _PRESSED :(isSelectedRoot==true ? _SELECTED : _NORMAL);
    signal arrowReleased()
    signal longButtonReleased()

    Q_ThemeImage{
        id: state_image
        anchors.left: parent.left
        width: btnWidth
        height: sourceSize.height === 0 ? btnHeight : sourceSize.height
        themeSource: leftImages[root.state]
        visible: root.state!== _NORMAL
    }
    Q_ThemeImage{
        id: state_3imageleft
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_sublist_162_l
        visible: isbackgroundlist
    }
    Q_ThemeImage{
        id: state_3imagemid
        anchors.left: state_3imageleft.right
        width: btnWidth - state_3imageleft.width - state_3imageright.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_sublist_162_m
        visible: isbackgroundlist
    }
    Q_ThemeImage{
        id: state_3imageright
        anchors.left: state_3imagemid.right
        width: sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_sublist_162_r
        visible: isbackgroundlist
    }

    QText {
        id: text
        anchors.left: parent.left
        anchors.leftMargin: use_button ? 235 : (long_button ? 105 : 33)
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 30
        width: textwidth
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color:(root.mouseEnable && (root.state === _PRESSED)) ? HomeThemeHelper.pressTextEVColor : HomeThemeHelper.normalTextEVColor
        opacity: (root.mouseEnable || on_button) ? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_39
    }

    QText {
        id: percent
        anchors.left: text.left
        anchors.top: text.bottom
        anchors.topMargin: 11
        width: textwidth
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: (root.mouseEnable && (root.state === _PRESSED)) ? HomeThemeHelper.fifthTextPHEVColor: HomeThemeHelper.fifthTextPHEVColor
        opacity: (root.mouseEnable || on_button)? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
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
            mousePresseLong  = false
            console.log("onCanceled")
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


    QEvButtonBoxExtendnew{
        id: idTonggleBtn
        visible: use_button
        anchors.left: parent.left
        anchors.leftMargin: 48
        btnHeight: 78
        btnWidth: 144
        is3Image: true
        anchors.verticalCenter: parent.verticalCenter
        imagePattern: "general/co_btn_bottom"
        enabled: true

        widthLeftMultiple: 1.1
        widthRightMultiple: 1.1
        heightBottomMultiple: 1.4//max
        heightTopMultiple: 1.4//max

        Q_ThemeImage{
            id: idIco
            anchors.left: parent.left
            anchors.leftMargin: 18
            themeSource: on_button ? ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_"+(on_button ?"on":"off")+".png" : ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_off.png"
            anchors.verticalCenter: parent.verticalCenter
        }
        QText{
            anchors.left:idIco.right
            anchors.leftMargin: 30
            anchors.verticalCenter: parent.verticalCenter
            text: on_button ? TranslationsModel.STR_ON : TranslationsModel.STR_OFF
            opacity: on_button ? 1 : 0.2
            font.pixelSize: ConstantModel.FONT_SIZE_39
            horizontalAlignment: Text.AlignLeft
            color: HomeThemeHelper.firstTextPHEVColor
        }
//            QEv_IconAnimationLoading{
//                id: loadingIcon
//                anchors.centerIn: idIco
//                visible: false
//            }

        onReleased: {
            longButtonReleased()
        }
    }

    Q_ThemeImage {
        id: arrow_img2
        visible: !usingArrow
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 54
        anchors.right: parent.right
        anchors.rightMargin: 33
        themeSource: root.mouseEnable ? arrowSource[state_updown] : arrowSource[2]
    }

    QButtonExtend {
        id: arrow
        widthLeftMultiple: 1.5
        widthRightMultiple: 1.6
        heightTopMultiple: 1.4//max
        heightBottomMultiple: 1.4//max
        visible: usingArrow
        isArrowButton:false
        anchors.right: parent.right
        anchors.rightMargin: 30
        anchors.verticalCenter: parent.verticalCenter
        icons: root.arrowSource
        onReleased: arrowReleased()
    }

    Q_ThemeImage{
        id: idAutoStatus
        visible: false
        anchors
        {
            left: percent.right
            leftMargin: 20
            top: parent.top
            topMargin: 57
        }
        themeSource: root.mouseEnable ? defineModel.ev_ic_climate_s_n : defineModel.ev_ic_climate_s_d
        onVisibleChanged:
        {
            return  idAutoStatus.visible ? percent.width = Qt.binding(function() { return percent.contentWidth })
                                                                                    : percent.width = Qt.binding(function() { return text.width })
        }
    }

    Q_ThemeImage{
        id: co_bg_list_s_line
        anchors.left: parent.left
        anchors.top: parent.bottom
        width: root.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_list_s_line
        visible: usingline
    }

    Component.onCompleted: {
         console.log("QEVChargeHorizontalListButtonExtend_Eco3.qml")
    }
}
