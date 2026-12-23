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
    property alias notSetTempareture: err
    property alias  percentProperty: percent
//    property alias iconloading: loadingIcon.visible
    property bool iconloading: false
    property alias boxOpacity: idIco.opacity

    property int textwidth: 1064
    property var arrowSource: [defineModel.ev_ic_arrow_down_n,defineModel.ev_ic_arrow_up_n,defineModel.ev_ic_arrow_down_d,defineModel.ev_ic_arrow_down_d]

    usingBeepSound: true
    property bool mouseEnable: true
    property alias defogVisible: idAutoStatus.visible

    property bool is3Image:idTonggleBtn.is3Image
    property string imagePattern:idTonggleBtn.imagePattern

    property bool on_button: true
    property bool usingline: true
    property bool useButton: true
    property bool isExit: false
    property bool isRelease: false

    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _DISABLE: 3
    property int state_list: mousePressed |mousePresseLong ? _PRESSED : _NORMAL;
    property var listImages:this.percent.lineCount === 2 ?
                                [defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_p]
                              : (this.percent.lineCount === 3 ?
                                     [defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_p]
                                   : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p])

    signal arrowReleased()
    signal longButtonReleased()

    Q_ThemeImage{
        id: _image
        anchors.left: parent.left
        width: btnWidth
        height: sourceSize.height === 0 ? btnHeight : sourceSize.height
        themeSource: listImages[root.state_list]
        visible: root.state_list!== _NORMAL
    }
    QText {
        id: text
        anchors.left: parent.left
        anchors.leftMargin: useButton ? 235 : 39
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 30
        width: textwidth
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: HomeThemeHelper.normalTextEVColor
        opacity: root.mouseEnable ? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_39
    }

    QText {
        id: percent
        anchors.left: text.left
        anchors.top: text.bottom
        anchors.topMargin: 12
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: HomeThemeHelper.fifthTextPHEVColor
        opacity: root.mouseEnable? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
    }

    QText {
        id: err
        visible: !percent.visible   
        anchors.left: text.left
        anchors.top: text.bottom
        anchors.topMargin: 12
        width: 862
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: HomeThemeHelper.fifthTextPHEVColor
        opacity: root.mouseEnable? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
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
                longButtonReleased()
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
        visible: useButton
        anchors.left: parent.left
        anchors.leftMargin: 48
        btnHeight: 78
        btnWidth: 144
        is3Image: true
        anchors.verticalCenter: parent.verticalCenter
        imagePattern: "general/co_btn_bottom"
        enabled: root.mouseEnable

        widthLeftMultiple: 1.1
        widthRightMultiple: 1.1
        heightBottomMultiple: 1.4//max
        heightTopMultiple: 1.4//max

        Q_ThemeImage{
            id: idIco
            anchors.left: parent.left
            anchors.leftMargin: 18
            themeSource: ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_"+(on_button ?"on":"off")+".png"
            anchors.verticalCenter: parent.verticalCenter
        }
        QText{
            id: status
            anchors.left:idIco.right
            anchors.leftMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            text: on_button ? TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON : TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF
            opacity: mouseEnable ? 1 : 0.2
            font.pixelSize: ConstantModel.FONT_SIZE_39
            horizontalAlignment: Text.AlignLeft
            color: HomeThemeHelper.firstTextPHEVColor
            onTextChanged: function() {
                if (status.width > 69){
                    return 33
                }else{
                    return 39
                }}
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

    QButtonExtend {
        id: arrow
        widthLeftMultiple: 1.5
        widthRightMultiple: 1.6
        heightTopMultiple: 1.4//max
        heightBottomMultiple: 1.4//max
        mouseEnable: root.mouseEnable
        enabled: root.mouseEnable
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
    }

    Q_ThemeImage{
        id: co_bg_list_line
        anchors.left: parent.left
        anchors.top: parent.bottom
        width: root.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_list_line
        visible: usingline
    }

    Component.onCompleted: {
         console.log("QEVChargeHorizontalListButtonExtend_Eco3.qml")
        status.fontSize = Qt.binding(function() {
            if (status.width > 69){
                return 33
            }else{
                return 39
            }
        })
    }
}
