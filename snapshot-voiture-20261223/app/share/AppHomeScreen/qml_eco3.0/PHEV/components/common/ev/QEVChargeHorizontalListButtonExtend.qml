import QtQuick 2.0
import "../"
import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

QItem{
    id: root

    property alias  label:          text.text
    property alias  fontSize:       text.font.pixelSize
    property alias  percent:        percent.text
    property alias  percent_wrapMode: percent.wrapMode
    property alias  percent_elide: percent.elide
    property int    labelYOffset :  0
    property bool   lineVisible: true

    property alias btnWidth: rect.width
    property alias txtWidth: text.width
    property int btnHeight: 108
    property var leftImages:this.percent.lineCount === 2 ?
                                [defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_p]
                              : (this.percent.lineCount === 3 ?
                                     [defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_p]
                                   : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p])
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property alias cbVisible: ckBox.visible
    property alias opacityCkbox: ckBox.opacity
    property bool visibleLoadingIcon: false
    property var cbSource: ["","","",""]
    property alias defogVisible: idAutoStatus.visible
    property var arrowSource: [defineModel.co_ic_my_arrow_n,defineModel.co_ic_my_arrow_n,defineModel.co_ic_my_arrow_n,defineModel.co_ic_my_arrow_d]
    property bool usingArrow: false
    property bool isExit: false
    property bool isRelease: false
    usingBeepSound: true

    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _DISABLE: 3

    property int state: mousePressed |mousePresseLong ? _PRESSED :(isSelectedRoot==true ? _SELECTED : _NORMAL);
    signal arrowReleased()
    Rectangle{
        visible: lineVisible
        id: rect2
//        anchors.top: rect.bottom
        anchors.top: rect.bottom
        height: left_line_image.height
        color: "transparent"
        Q_ThemeImage{
            id: left_line_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_l
        }

        Q_ThemeImage{
            id: middle_line_image
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_line_image.right
            width: btnWidth - left_line_image.width - right_list_image.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_m
        }

        Q_ThemeImage {
            id: right_list_image
            anchors.left: left_line_image.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_r
        }
    }
    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        height: left_image.sourceSize.height > btnHeight ? left_image.sourceSize.height : btnHeight
//        width: 905 //AppHomeModel.isFullMode ? 1545 : 905
        color: "transparent"
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height === 0 ? btnHeight : sourceSize.height
            themeSource: leftImages[root.state]
            visible: root.state!== _NORMAL
        }

    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable && root.label !== TranslationsModel.STR_EV_NEXT_DEPARTURE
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

    Connections{
        target: AppPHEVModel
        onCurrentActionCompleted:{
            console.log("1 onCurrentActionCompleted: ",result)
//            visibleLoadingIcon = false
            opacityCkbox = 1
            root.finishCurrentAction()
        }
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
           case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
               if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                    if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET ){
                        //20170617001_Add Begin: hide status bar when popup is showing
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SAVED)
                    }
               }
               else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                   QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
               }
               break
           case APPENUMS.E_USER_ACTION_RESET_DRIVING_HISTORY:
               if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                   QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_DELETED)
               }
               break;

           default:
               break
        }
    }

    QText {
        id: text
        anchors.left: rect.left
        anchors.leftMargin: cbVisible ? 105 : 33
        anchors.top: root.label === TranslationsModel.STR_EV_USE_LOCATION_BASED_CHARGING ? undefined : rect.top
        anchors.topMargin: root.label === TranslationsModel.STR_EV_USE_LOCATION_BASED_CHARGING ? undefined : 12
        anchors.verticalCenter: root.label === TranslationsModel.STR_EV_USE_LOCATION_BASED_CHARGING ? rect.verticalCenter : undefined
        width: cbVisible ? 650 : 722
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: (root.mouseEnable || root.label === TranslationsModel.STR_EV_USE_LOCATION_BASED_CHARGING) ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_DISABLE
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_39
        onLineCountChanged:
        {
            leftImages = this.lineCount === 2 ?
                        [defineModel.co_btn_bg_list_147_l_s, defineModel.co_btn_bg_list_147_l_s, defineModel.co_btn_bg_list_147_l_p]
                      : [defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_p]
            root.height = left_image.sourceSize.height
        }
    }

    QText {
        id: percent
        anchors.left: text.left
        anchors.top: text.bottom
        anchors.topMargin: 11
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: root.mouseEnable ? (root.state === _PRESSED && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY) : ConstantModel.GENERAL_COLOR_DISABLE
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
        maximumLineCount: 3
        Component.onCompleted:
        {
            idAutoStatus.visible ? percent.width = percent.contentWidth : percent.width = text.width
        }
        onLineCountChanged:
        {
            leftImages = this.lineCount === 2 ?
                        [defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_p]
                      : (this.lineCount === 3 ?
                             [defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_p]
                           : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p])
            root.height = left_image.sourceSize.height
        }
        onContentWidthChanged:
        {
            return  idAutoStatus.visible ? percent.width = Qt.binding(function() { return percent.contentWidth })
                                                                                    : percent.width = Qt.binding(function() { return text.width })
        }
    }

    Q_ThemeImage{
        id: ckBox
        visible: false
        anchors.left: rect.left
        anchors.leftMargin: 33
        anchors.verticalCenter: text.verticalCenter
        themeSource: root.mouseEnable ? cbSource[root.state] : cbSource[_DISABLE]
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors{
//            centerIn: ckBox
//        }
//        visible: visibleLoadingIcon
//    }

    Q_ThemeImage{
        id: idAutoStatus
        visible: false
        anchors
        {
            left: percent.right
            leftMargin: 11
            top: rect.top
            topMargin: 57
        }
        themeSource: root.mouseEnable ? defineModel.ico_ev_climate_n : defineModel.ico_ev_climate_d
        onVisibleChanged:
        {
            return  idAutoStatus.visible ? percent.width = Qt.binding(function() { return percent.contentWidth })
                                                                                    : percent.width = Qt.binding(function() { return text.width })
        }
    }

    QButtonExtend {
        id: arrow
        widthLeftMultiple: 1.5
        widthRightMultiple: 1.6
        heightTopMultiple: 1.4//max
        heightBottomMultiple: 1.4//max
        visible: true
        isArrowButton:usingArrow
        anchors.right: parent.right
        anchors.rightMargin: usingArrow ? 33 : 35
        anchors.verticalCenter: parent.verticalCenter
        icons: root.arrowSource
        enabled: root.mouseEnable
        onReleased: arrowReleased()
        onPressed: arrow_img.source = arrowSource[1]
        onCanceled: arrow_img.source = arrowSource[0]
        Q_ThemeImage {
            id: arrow_img
            themeSource: root.mouseEnable ? arrowSource[0] : arrowSource[3]

        }
    }

    MouseArea{
        id: mouseAreaPopup
        enabled: false
        anchors.fill: parent
    }

    Component.onCompleted: {
        if(width === 0)
            width = rect.width
        if(height === 0)
            height = rect.height
    }

}
