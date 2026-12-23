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
                                   : (this.percent.lineCount === 4 ?
                                          [defineModel.co_btn_bg_list_207_s, defineModel.co_btn_bg_list_207_s, defineModel.co_btn_bg_list_207_p]
                                        : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p]))
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property bool visibleLoadingIcon: false
    property bool isExit: false
    property bool isRelease: false
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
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
        anchors.top: rect.bottom
        height: left_line_image.height
        color: "transparent"
        Q_ThemeImage{
            id: left_line_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_c
        }
    }
    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        height: left_image.sourceSize.height > btnHeight ? left_image.sourceSize.height : btnHeight
        width: btnWidth
        color: "transparent"
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            anchors.top:parent.top
            width: btnWidth
            height: sourceSize.height === 0 ? btnHeight : sourceSize.height
            themeSource: leftImages[root.state]
            visible: root.state!== _NORMAL
        }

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

    Connections{
        target: AppPHEVModel
        onCurrentActionCompleted:{
            console.log("1 onCurrentActionCompleted: ",result)
//            visibleLoadingIcon = false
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

                   if (AppPHEVModel.popupCtrl !== APPENUMS.E_POPUP_UTILITY_MODE)
                   {
                       QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                   } else {
                       if ((AppPHEVModel.utilityMode === 0) || (AppPHEVModel.warnUtilityMode === 2))
                       {
                           AppPHEVModel.popupInfoText = "STR_EV_NOT_CONDITION_UTILTIY_MODE"
                           QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                       } else
                       {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                       }
                   }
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
        anchors.leftMargin: 45
        anchors.top: rect.top
        anchors.topMargin: 12
        width: 722
        font.family: "HKMC_FONT_R"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: HomeThemeHelper.normalTextEVColor
        opacity: root.mouseEnable ? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_39
        onLineCountChanged:
        {
            leftImages = this.lineCount === 2 ?
                        [defineModel.co_btn_bg_list_147_s, defineModel.co_btn_bg_list_147_s, defineModel.co_btn_bg_list_147_p]
                      : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p]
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
        color: HomeThemeHelper.fifthTextPHEVColor
        opacity: root.mouseEnable ? 1 : 0.2
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
        maximumLineCount: 4
        Component.onCompleted:
        {
            percent.width = text.width
        }
        onLineCountChanged:
        {
            leftImages = this.lineCount === 2 ?
                        [defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_s, defineModel.co_btn_bg_list_141_p]
                      : (this.lineCount === 3 ?
                             [defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_s, defineModel.co_btn_bg_list_174_p]
                           : (this.lineCount === 4 ?
                                  [defineModel.co_btn_bg_list_207_s, defineModel.co_btn_bg_list_207_s, defineModel.co_btn_bg_list_207_p]
                                : [defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p]))
            root.height = left_image.sourceSize.height
        }
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors.verticalCenter: rect.verticalCenter
//        anchors.right: rect.right
//        anchors.rightMargin: 33
//        visible: visibleLoadingIcon
//    }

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
