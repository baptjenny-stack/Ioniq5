import QtQuick                      2.0
import HMIEVENTS                    1.0
import AppHome_Enum                 1.0
import "../component/common"
import "../component/MyMenuComponent"

QRootScreen {
    id: awMenuListID
    focus: true
    width: DEVICE_WIDTH; height: DEVICE_HEIGHT
    property bool isHKUpLongPress: false
    property bool isHKDownLongPress: false
    property int wIndex: AppHomeModel.widgetIndex
    property var listAWWidget: AppHomeModel.listAWWidget
    readonly property int animDuration: 300
    readonly property int delegateHeight: 104
    readonly property int _GROUP_AW_ENABLE: 1
    readonly property int _GROUP_LIST_WIDGET_NAME: 2
    property bool splitScreenCheckBoxVisible: false
    property int radioListOffset: splitScreenCheckBoxVisible ? 1 :0

    Item {
        id: group
        width:  !AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH
        height: 720
        clip:   true
        focus:  true
        MouseArea {
            id: outside
            anchors.fill: parent
            propagateComposedEvents: false
            onPressed: turnOffTimer.stop()
            onCanceled: turnOffTimer.restart()
            onClicked: {
                var closeState = checkCloseState(mouseX, mouseY)
                if (closeState === 1) {
                    quitAWMenu()
                } else if (closeState === 2) {
                    quitAWMenu()
                    AppHomeModel.closeAllOptMenu()
                }
            }
            function isContain(x, y) {
                return Math.pow(x - optMenuArea.x + 1000, 2) + Math.pow(y - optMenuArea.y - optMenuArea.height / 2, 2) < Math.pow(1068, 2)
            }
            function checkCloseState(x, y){
                if(isContain(x,y)){
                    if(Math.pow(x - optMenuArea.x + 1000, 2) + Math.pow(y - optMenuArea.y - optMenuArea.height / 2, 2) > Math.pow(1028, 2)){
                        return 1 // close option menu 2
                    }else{
                        return 2 // close both option menu
                    }
                }
                return -1 // do not close
            }
        }
        Behavior on width {
            SequentialAnimation{
                NumberAnimation {duration: animDuration}
            }
        }
        Q_ThemeImage {
            id: optMenuArea
            width: 550; height: 627; y: 93; x: 730 //hide this first
            clip: true; state: "hide"
            themeSource: defineModel.bg_optionmenu
            Behavior on x {
                SequentialAnimation{
                    NumberAnimation {duration: animDuration}
                    onRunningChanged: {
                        if(!running  && optMenuArea.state == "hide"){
                            var OSD_ID = 12; //this is popup onscr ID, refer to  AppHome_ScreenDefs.h
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP,OSD_ID);
                        }else if (!running  && optMenuArea.state == "show")
                            turnOffTimer.restart()
                    }
                }
            }
            states: [
                State { name: "show"; PropertyChanges { target: optMenuArea; x: (!AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH) - optMenuArea.width + 30 }},
                State { name: "hide"; PropertyChanges { target: optMenuArea; x: (!AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH)} }
            ]

            onStateChanged: {
                if(state === "show") {
                    AppHomeModel.awMenuShow = true
                }else{
                    AppHomeModel.awMenuShow = false
                }
            }
        }
        QItem {
            id: itemList
            groupID: _GROUP_LIST_WIDGET_NAME
            enabled: AppHomeModel.awEnable
            x: optMenuArea.x + 84;
            y: 90

            ListView{
                id: listAWName
                width:  550;height: 522
                clip: true;
                interactive: false
                snapMode: ListView.SnapToItem
                model: AppHomeModel.listAWWidget
                property int numberItemInView: Math.round(height * 1.0 / delegateHeight)

                delegate: QButton{
                    id: dlg
                    parent: itemList
                    usingBeepSound : true
                    forceFocus: listAWName.currentIndex == index && itemList.focus
                    width: 435; height: delegateHeight
                    icons: ["", defineModel.bg_optionmenu_list_f, defineModel.bg_optionmenu_list_p, ""]
                    enabled: AppHomeModel.isFullMode ? (modelData === qsTr("STR_HOME_SPLIT_SCREEN")) : true
                    Q_ThemeImage {
                        x:0 ; y: delegateHeight; height: 2; width: 443
                        themeSource: defineModel.line_optionmenu
                    }
                    Q_ThemeImage {
                        id: checkBox
                        anchors.verticalCenter: parent.verticalCenter
                        themeSource: !AppHomeModel.isFullMode ? defineModel.ico_check_s : defineModel.ico_check_n
                        visible: (modelData === qsTr("STR_HOME_SPLIT_SCREEN"))
                    }
                    QText{
                        x: 72; y: parent.height - 74
                        width: 342; clip: true
                        height: 107
                        text: TranslationsModel.getDefineLocalize(modelData) + AppHomeModel.textUpdate
                        color: dlg.enabled ? defineModel.ColorBrightGrey : defineModel.TextColorDisable
                        font.pixelSize: 40
                    }
                    Q_ThemeImage {
                        id: radioBtn
                        x:0; y: parent.height - 83; width: 64; height: 64
                        opacity: (itemList.enabled)? 1 : 0.3
                        themeSource: ((AppHomeModel.widgetIndex+radioListOffset)  === index) ?
                                    defineModel.ico_radio_s:defineModel.ico_radio_n
                        visible: modelData !== qsTr("STR_HOME_SPLIT_SCREEN")
                    }
                    onPressed: {
                        itemList.focus = true
                        turnOffTimer.stop()
                    }
                    onCanceled: {
                        turnOffTimer.restart()
                    }
                    onReleased:{
                        turnOffTimer.restart()
                        if(index == 0 && splitScreenCheckBoxVisible){
                            AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                        }
                        else {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_SET_AW_WIDGET, Math.max(0, index - radioListOffset) )
                            AppHomeModel.widgetIndex = Math.max(0, index - radioListOffset)
                            quitAWMenu()
                            AppHomeModel.closeAllOptMenu()
                        }
                    }
                    Component.onCompleted: {
                        dlg.parent = itemList
                    }
                }
                function setViewUpPos(){
                    var tmp_index_top =  parseInt((contentY+10)/delegateHeight)
                    if(listAWName.currentIndex - tmp_index_top >=numberItemInView ||listAWName.currentIndex - tmp_index_top<0)
                        listAWName.currentIndex = tmp_index_top
                    listAWName.positionViewAtIndex(tmp_index_top, ListView.Beginning);
                }
                function setViewDownPos(){
                    var tmp_index_end =  parseInt((contentY+delegateHeight*numberItemInView - 10)/delegateHeight)
                    if(tmp_index_end - listAWName.currentIndex > numberItemInView-1 || listAWName.currentIndex >tmp_index_end)
                        listAWName.currentIndex = tmp_index_end
                    listAWName.positionViewAtIndex(tmp_index_end, ListView.End);
                }
                onCurrentIndexChanged: {
                    if(isHKUpLongPress){
                        currentIndex = Math.max(currentIndex-1,0)
                        var tmp_index_top =  indexAt(50, contentY+10)
                        if(listAWName.currentIndex < tmp_index_top)
                            listAWName.positionViewAtIndex(listAWName.currentIndex, ListView.Beginning);

                    }else if(isHKDownLongPress){
                        currentIndex = Math.min(currentIndex+1,listAWName.count-1)
                        var tmp_index_end =  indexAt(50, contentY+delegateHeight*numberItemInView - 10)
                        if(currentIndex>tmp_index_end)
                            listAWName.positionViewAtIndex(listAWName.currentIndex, ListView.End);
                    }
                }
                Behavior on currentIndex {
                    NumberAnimation{ duration: (isHKDownLongPress || isHKUpLongPress)? 250 : 0 }
                }
                onMovementEnded: {
                    var isScroolUp = (verticalVelocity > 0 || atYEnd) && !atYBeginning
                    turnOffTimer.restart()
                    _LOG("numberItemInView", numberItemInView)
                    if(listAWName.count > numberItemInView){
                        if(isScroolUp)
                            setViewUpPos()
                        else
                            setViewDownPos()
                    }
                }
            }
        }
        QHMI_StraightScrollBar{
            x: optMenuArea.x + 528
            heightSet:listAWName.numberItemInView*delegateHeight - 25
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            listContentY:listAWName.contentY
            listContentHeight:listAWName.contentHeight
            listHeight:listAWName.height
            visible:    listAWName.count > listAWName.numberItemInView
        }
        Timer {
            id: turnOffTimer
            interval: 10000
            repeat: false
            onTriggered: {
                quitAWMenu()
            }
            onRunningChanged: {
                if(running){
                    _LOG("AW MENU TIMER HIDE START")
                }else{
                    _LOG("AW MENU TIMER HIDE STOP")
                }
            }
        }
        Connections {
            target: AppHomeModel
            onIsDisplayOffChanged: {
                if (AppHomeModel.awMenuShow) {
                    if (AppHomeModel.isDisplayOff) {
                        if (turnOffTimer.running)
                            turnOffTimer.stop()
                    }
                    else {
                        turnOffTimer.start()
                    }
                }
            }
        }
        Component.onCompleted: {
            optMenuArea.state = "show"
            itemList.focus = true
            AppHomeModel.awMenuShow = true
            listAWName.currentIndex = 0
        }
        Component.onDestruction: {
            AppHomeModel.awMenuShow = false
        }
    }
    function quitOptMenu(){
        if(!AppHomeModel.awMenuShow && AppHomeModel.optMenuShow || optMenuArea.state == "show"){
           if(optMenuArea.state !== "hide")
                optMenuArea.state = "hide"
        }
    }
    function _LOG(){
        var dataLog = ""
        for(var cnt = 0; cnt < arguments.length; cnt++){
            dataLog += " -> "+arguments[cnt]
        }
        dataLog = "[3]" + "OptionMenuWidgets: ---> " + dataLog
        console.log(dataLog)
    }
    function creatModel(modelData){
        var isSplitView = false;
        var indexSplitView = -1;
        for(var cnt = 0; cnt < modelData.length; cnt++){
            lmd.append(modelData[cnt])
            if( modelData[cnt].label === TranslationsModel.STR_HOME_SPLIT_SCREEN ||
                    modelData[cnt].label === TranslationsModel.STR_HOME_SPLIT_SCREEN){
                isSplitView = true;
                indexSplitView = cnt;
            }
        }
        if(!AppHomeModel.isWideScr && isSplitView){
            console.debug("Remove split in 1280, index = " + indexSplitView)
            lmd.remove(indexSplitView, 1);
        }
    }
    function quitAWMenu(){
        AppHomeModel.awMenuShow = false
        //        awEnableButton.enabled = false
        itemList.enabled = false
        if(optMenuArea.state !== "hide")
            optMenuArea.state = "hide"
    }
    function _LOG(){
        var dataLog = ""
        for(var cnt = 0; cnt < arguments.length; cnt++){
            dataLog += " -> "+arguments[cnt]
        }
        dataLog = "[3]" + "OptionMenuWidgets: ---> " + dataLog
        console.log(dataLog)
    }
}
