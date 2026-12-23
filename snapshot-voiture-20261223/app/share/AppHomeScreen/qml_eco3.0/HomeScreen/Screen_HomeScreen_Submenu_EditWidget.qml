import QtQuick 2.3
import QtQml 2.2
import HMIEVENTS   1.0
import AppHome_Enum 1.0

import "../component"
import "../component/common"
import "../component/MyMenuComponent"

QRootScreen {
    id: root

    property var listWidgetModel: AppHomeModel.listWidgetSetting
    property var m_states: ["normal", "edit"]
    property bool isFromWidget1: false
    property bool enterDropArea: false
    property int initialIndex: 0
    property bool disableDropArea: false
    property var optMenuModelData: [
        {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
        {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_WIDGET, label: TranslationsModel.STR_HOME_EDIT_WIDGET, isItemSelect: false, isEnabled: false},
        {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_MENU,   label: TranslationsModel.STR_HOME_EDIT_MENUS, isItemSelect: false, isEnabled: true},
    ]

    isEnable: !AppHomeModel.sysPopupShowing

    y:              0
    width: AppHomeModel.isWideScr? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT
    focus: isOnTop
    objectName: "Screen_Edit_Widgets"

    Rectangle{
        color: "black"
        anchors.fill: parent
        z: -1
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            console.log("[3] Click out area")
        }
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: rectBg
        opacityTarget: rectBg
    }

    Item {
        id: rectBg
        anchors.top: topBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        QListVew {
            id: listWidget1
            property int _dragItemIndex: -1
            property bool isListTransition: false
            _stopAtBounds: false
            width: 561
            height: 519
            orientation: ListView.Vertical
            spacing: 18
            //            clip: true
            focus: true
            snapMode: ListView.SnapToItem
            anchors.left: parent.left
            anchors.leftMargin: 30
            anchors.top: parent.top
            anchors.topMargin: 21

            model: widgetModel1
            delegate: Item {
                id: itemDelegate1
                width: delegateItem1.width
                height: index === (widgetModel1.count - 1)? delegateItem1.height + 21 : delegateItem1.height

                WidgetItem {
                    id: delegateItem1
                    property int _currentIndex: index
                    property bool firstPress: false
                    lableTitle: _widgetName
                    textSize: (AppHomeModel.language === AppHome_Enum.E_LANGUAGE_RU && _widgetName === "STR_HOME_DRV_SPEED_DISTRIBUTION")? 43 : 45
                    slotID: _slotID
                    icoPressed: mouseArea1.pressed && mouseArea1.containsMouse && delegateItem1.firstPress
                    state: m_states[0]
                    icoMove: delegateItem1.state === m_states[1]? true : false
                    anchors.horizontalCenter: parent.horizontalCenter
                    property var temp
                    property point startPosition: Qt.point(0, 0)

                    MouseArea {
                        id: mouseArea1
                        anchors.fill: parent
//                        drag.target: delegateItem1
                        drag.axis: Drag.XAndYAxis
                        drag.minimumX: 0
                        drag.maximumX: rectBg.width - delegateItem1.width
                        drag.minimumY: 0
                        drag.maximumY: 540 - delegateItem1.height
                        property bool isDrag: false
                        onPressed: {
                            delegateItem1.firstPress = true
                            delegateItem1.startPosition = Qt.point(listWidget1.x, (itemDelegate1.y - listWidget1.contentY))
                            timerID.start()
                            root.isFromWidget1 = true
                        }
                        onReleased: {
                            timerID.stop()
                            if(!isDrag && delegateItem1.firstPress){
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            }
//                            if(delegateItem1.firstPress)
//                            {
//                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                            }
                            if (delegateItem1.state === m_states[1]) {
                                delegateItem1.Drag.drop()

                                if (listWidget2._dropItemIndex > -1) {
                                    swapSourceBetweenTwoList(delegateItem1._currentIndex, listWidget2._dropItemIndex)
                                }

                                delegateItem1.temp.destroy()
                                delegateItem1.state = m_states[0]
                            }
                            root.isFromWidget1 = false
                            delegateItem1.firstPress = false
                            isDrag = false
                        }
                        onPositionChanged:
                        {
                            if(!mouseArea1.containsMouse && delegateItem1.firstPress) {
                                timerID.stop()
                                delegateItem1.firstPress = false
                            }
                        }

                        onCanceled:
                        {
                            if (delegateItem1.state === m_states[1]){
                                timerID.stop()
                                delegateItem1.Drag.drop()
                                delegateItem1.temp.destroy()
                                delegateItem1.state = m_states[0]
                            }else{
                                timerID.stop()
                            }
                            delegateItem1.firstPress = false
                            root.isFromWidget1 = false
                            isDrag = false
                        }
                        function startDrag()
                        {
                            delegateItem1.state = m_states[1]
                            var component = Qt.createComponent("../component/WidgetItem.qml")
                            delegateItem1.temp = component.createObject(itemDelegate1, {"slotID": delegateItem1.slotID, "lableTitle": delegateItem1.lableTitle, "z": -1});
                            listWidget1._dragItemIndex = delegateItem1._currentIndex;
                            if(listWidget1.isListTransition) {
                                console.log("[3] Current item when Drag : " + delegateItem1._currentIndex)
                                listWidget1.returnToBounds()
                            }
                            isDrag = true
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        }
                    }
                    Timer{
                        id: timerID
                        interval: 500
                        running: false
                        onTriggered: {
                            if(delegateItem1.firstPress)
                            {
                                mouseArea1.startDrag()
                            }
                            else
                            {
                                console.log("[3] CHECK timerID onTriggered BUT itemContent.atPressState == false -> Do nothing.")
                            }
                        }
                    }

                    states: [
                        State {
                            name: m_states[0]

                            PropertyChanges {
                                target: mouseArea1
                                drag.target: undefined
                            }
                        },
                        State {
                            name: m_states[1]

                            PropertyChanges {
                                target: mouseArea1
                                drag.target: delegateItem1
                            }

                            ParentChange {
                                target: delegateItem1
                                parent: rectBg
                            }

                            AnchorChanges {
                                target: delegateItem1
                                anchors.horizontalCenter: undefined
                                anchors.verticalCenter: undefined
                            }

                            PropertyChanges {
                                target: delegateItem1
                                x: delegateItem1.startPosition.x + 20
                                y: (delegateItem1.startPosition.y - 20) < (listWidget1.y - 20)? (listWidget1.y - 21)
                                                                                              : ((delegateItem1.startPosition.y - 20) > (listWidget1.y + 540 - delegateItem1.height - 21)? (listWidget1.y + 540 - delegateItem1.height - 21) : (delegateItem1.startPosition.y - 20 + (itemDelegate1.height - delegateItem1.height)))
                            }
                        }
                    ]

                    Drag.active: mouseArea1.drag.active
                    Drag.hotSpot.x: delegateItem1.width / 2
                    Drag.hotSpot.y: delegateItem1.height / 2
                }
            }
            onMovementStarted: listWidget1.isListTransition = true
            onMovementEnded: listWidget1.isListTransition = false
        }

        QHMI_StraightScrollBar{
            id:scrollID
            anchors.left: listWidget1.right
            anchors.leftMargin: 31
            anchors.top: parent.top
            listContentY: listWidget1.contentY
            listContentHeight: listWidget1.contentHeight - 21 //21 is the y coordinate of list.
            listHeight: listWidget1.height
            visible: listWidget1.count > 1
            heightSet: 540//listWidget1.height
        }

        Q_ThemeImage {
            id: co_bg_list_tabline
            //            y: 18
            anchors.left: scrollID.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_tabline
        }

        QListVew {
            id: listWidget2
            property int _dropItemIndex: -1
            property int _dragItemIndex: -1
            width: AppHomeModel.isWideScr? 1152 : 561
            height: 363
            orientation: ListView.Horizontal
            spacing: 30
            anchors.top: parent.top
            anchors.topMargin: 21
            anchors.left: parent.left
            anchors.leftMargin: AppHomeModel.isWideScr? 704 : 689
            interactive: false
            state: m_states[0]
            model: widgetModel2

            delegate: Item {
                id: itemDelegate2
                width: delegateItem2.width
                height: delegateItem2.height

                WidgetItem {
                    id: delegateItem2
                    property int _currentIndex: index
                    property bool firstPress: false
                    lableTitle: _widgetName
                    textSize: (AppHomeModel.language === AppHome_Enum.E_LANGUAGE_RU && _widgetName === "STR_HOME_DRV_SPEED_DISTRIBUTION")? 43 : 45
                    slotID: _slotID
                    icoPressed: mouseArea2.pressed && mouseArea2.containsMouse && delegateItem2.firstPress
                    state: m_states[0]
                    icoMove: delegateItem2.state === m_states[1]? true : false
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    property var temp

                    MouseArea {
                        id: mouseArea2
                        anchors.fill: parent
                        drag.target: delegateItem2
                        drag.minimumX: - 20
                        drag.maximumX: root.width - delegateItem2.width - 20
                        drag.minimumY: listWidget2.y - 1
                        drag.maximumY: listWidget2.y + 540 - delegateItem2.height - 1
                        property bool isDrag: false
                        onPressed: {
                            delegateItem2.firstPress = true
                            initialIndex = delegateItem2._currentIndex;
                            timerID2.start()
                        }

                        onPositionChanged: {
                            if(!containsMouse && delegateItem2.firstPress) {
                                delegateItem2.firstPress = false
                                timerID2.stop()
                            }
                        }

                        onReleased: {
                            if(!isDrag && delegateItem2.firstPress){
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            }
//                            if(delegateItem2.firstPress)
//                            {
//                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                            }
                            timerID2.stop()
                            if (delegateItem2.state === m_states[1]) {
                                delegateItem2.Drag.drop()
                                if (initialIndex !== listWidget2._dropItemIndex) {
                                    swapSourceList2(initialIndex, listWidget2._dropItemIndex)
                                }

                                delegateItem2.temp.destroy()
                                delegateItem2.state = m_states[0]
                                listWidget2._dropItemIndex = -1
                                listWidget2._dragItemIndex = -1
                            }
                            itemDelegate2.opacity = 1.0
                            delegateItem2.firstPress = false
                            isDrag = false
                        }
                        onCanceled: {
                            if(!isDrag && delegateItem2.firstPress){
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            }
                            timerID2.stop()
                            if (delegateItem2.state === m_states[1]) {
                                delegateItem2.Drag.drop()
                                if (initialIndex !== listWidget2._dropItemIndex) {
                                    swapSourceList2(initialIndex, listWidget2._dropItemIndex)
                                }

                                delegateItem2.temp.destroy()
                                delegateItem2.state = m_states[0]
                                listWidget2._dropItemIndex = -1
                                listWidget2._dragItemIndex = -1
                            }
                            itemDelegate2.opacity = 1.0
                            delegateItem2.firstPress = false
                            isDrag = false
//                            if (delegateItem2.state === m_states[1]){
//                                timerID2.stop()
//                                delegateItem2.Drag.drop()
//                                if (initialIndex !== listWidget2._dropItemIndex) {
//                                    widgetModel2.move(initialIndex, listWidget2._dropItemIndex, 1)
//                                }
//                                delegateItem2.temp.destroy()
//                                delegateItem2.state = m_states[0]
//                                listWidget2._dropItemIndex = -1
//                                listWidget2._dragItemIndex = -1
//                                itemDelegate2.opacity = 1.0
//                                delegateItem2.firstPress = false
//                            }
//                            isDrag = false
                        }

                        function startDrag2()
                        {
                            delegateItem2.state = m_states[1]
                            var component = Qt.createComponent("../component/WidgetItem.qml")
                            delegateItem2.temp = component.createObject(itemDelegate2, {"slotID": delegateItem2.slotID, "lableTitle": delegateItem2.lableTitle, "z": -1})
                            itemDelegate2.opacity = 0;
                            listWidget2._dropItemIndex = initialIndex
                            isDrag = true
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        }
                    }


                    Timer{
                        id: timerID2
                        interval: 500
                        running: false
                        onTriggered: {
                            if(delegateItem2.firstPress)
                            {
                                mouseArea2.startDrag2()
                            }
                            else
                            {
                                console.log("[3] CHECK timerID onTriggered BUT itemContent.atPressState == false -> Do nothing.")
                            }
                        }
                    }

                    states: [
                        State {
                            name: m_states[0]

                            PropertyChanges {
                                target: mouseArea2
                                drag.target: undefined
                            }
                        },
                        State {
                            name: m_states[1]

                            PropertyChanges {
                                target: mouseArea2
                                drag.target: delegateItem2
                            }

                            ParentChange {
                                target: delegateItem2
                                parent: rectBg
                            }

                            AnchorChanges {
                                target: delegateItem2
                                anchors.horizontalCenter: undefined
                                anchors.verticalCenter: undefined
                            }

                            PropertyChanges {
                                target: delegateItem2
                                x: delegateItem2.x + 20
                                y: delegateItem2.y - 20
                            }
                        }
                    ]

                    Drag.active: mouseArea2.drag.active
                    Drag.hotSpot.x: delegateItem2.width / 2
                    Drag.hotSpot.y: delegateItem2.height / 2
                }

                Item{
                    id: dropRect
                    anchors.fill: parent

                    DropArea {
                        id: m_dropArea
                        anchors.fill: parent
                        enabled: !root.disableDropArea

                        onEntered: {
                            if (!root.isFromWidget1){
                                //                            root.enterDropArea = true
                                listWidget2._dropItemIndex = delegateItem2._currentIndex
                                listWidget2._dragItemIndex = drag.source._currentIndex
                                console.log("dragIndex: " + listWidget2._dragItemIndex)
                                console.log("dropIndex: " + listWidget2._dropItemIndex)
                                widgetModel2.move(drag.source._currentIndex, delegateItem2._currentIndex, 1)
                            }
                            else if(root.isFromWidget1){
                                delegateItem2.icoFocus = true
                            }
                        }

                        onExited: {
                            if(root.isFromWidget1){
                                delegateItem2.icoFocus = false
                            }
                        }

                        onDropped: {
                            delegateItem2.icoFocus = false
                            if (isFromWidget1)
                            {
                                //                            if(root.enterDropArea){
                                listWidget2._dragItemIndex = drag.source._currentIndex
                                listWidget2._dropItemIndex = delegateItem2._currentIndex
                                console.log("dragIndex: " + listWidget2._dragItemIndex)
                                console.log("dropIndex: " + listWidget2._dropItemIndex)
                                //                                root.enterDropArea = false
                            }
                        }
                    }
                }
            }
            displaced: Transition {
                onRunningChanged: {
                    if(running)
                    {
                        root.disableDropArea = true
                    }
                    else
                    {
                        root.disableDropArea = false
                    }
                }
                NumberAnimation{
                    properties:"x,y"
                    duration: 200
                }
            }
        }

        Item {
            width: AppHomeModel.isWideScr? 1152 : 561
            height: 138
            anchors.top: listWidget2.bottom
            anchors.topMargin: 18
            anchors.left: parent.left
            anchors.leftMargin: AppHomeModel.isWideScr? 704 : 689

            QText {
                width: AppHomeModel.isWideScr? 1152 : 561
                font.pixelSize: 33
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                color: defineModel.Color888888
                wrapMode: Text.Wrap
                text: AppHomeModel.isWideScr ? TranslationsModel.STR_HOME_EDIT_WIDGET_HELP : TranslationsModel.STR_HOME_EDIT_WIDGET_HELP_8
            }
        }

        Q_ThemeImage {
            id: img_edit_arrow
            anchors
            {
                top: parent.top
                topMargin: 339 - 180
                left: parent.left
                leftMargin: 639
            }
            themeSource: defineModel.home_ic_ad_edit_arrow
        }
    }

    MouseArea {
        id: coverTopArea
        width: root.width
        height: 180
    }

    QMenuBarSubmenu{
        id: topBar
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_TITLE_EDIT_WIDGET
        defaultEnale: true
        fullModeForTopBar: false
        onButtonDefaultClicked: {
            console.log("[3] Default Button Click")
            AppHomeModel.defaultEditHomeicon(AppHome_Enum.E_LIST_EDIT_WIDGET)
            console.log("[3] Re-construct Model")
            listWidget1.returnToBounds()
            constructMenuModelLeft()
            constructMenuModelRight()
        }
    }

    ListModel {
        id: widgetModel1

        Component.onCompleted : {
            constructMenuModelLeft()
        }
    }

    function constructMenuModelLeft() {
        var _listWidget = listWidgetModel;
        widgetModel1.clear()

        for(var i = 0; i < _listWidget.length; i++) {
            if (!_listWidget[i].isChecked && _listWidget[i].isVisible) {
                widgetModel1.append({ "_slotID"      : _listWidget[i].slotID, "_widgetName"  : _listWidget[i].label})
                console.log("slotID-list1: " + _listWidget[i].slotID)
            }
        }
    }

    ListModel {
        id: widgetModel2

        Component.onCompleted : {
            constructMenuModelRight()
        }
    }

    function constructMenuModelRight() {
        var _listWidget = listWidgetModel;
        widgetModel2.clear()

        for(var i = 0; i < _listWidget.length; i++) {
            if (_listWidget[i].isChecked) {
                widgetModel2.append({ "_slotID"      : _listWidget[i].slotID, "_widgetName"  : _listWidget[i].label})
                console.log("slotID-list2: " + _listWidget[i].slotID)
            }
        }
    }

    onListWidgetModelChanged:
    {
        console.log("[3] Update list")
        constructMenuModelLeft()
        constructMenuModelRight()
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
        console.log("[3] onCompleted widget")
        AppHomeModel.listOptMenu = Qt.binding(function(){return optMenuModelData})
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }
    }
    Component.onDestruction: {
        console.log("[3] onCompleted widget")
    }
    function swapSourceBetweenTwoList(from, to) {
        AppHomeModel.editSettingWidget(widgetModel1.get(from)._slotID, widgetModel2.get(to)._slotID, AppHome_Enum.E_HOME_BASIC)

        var tempSlotID = widgetModel1.get(from)._slotID;
        var tempWidgetName = widgetModel1.get(from)._widgetName;

        widgetModel1.get(from)._slotID = widgetModel2.get(to)._slotID
        widgetModel1.get(from)._widgetName = widgetModel2.get(to)._widgetName

        widgetModel2.get(to)._slotID = tempSlotID
        widgetModel2.get(to)._widgetName = tempWidgetName

        listWidget2._dropItemIndex = -1
        listWidget2._dragItemIndex = -1
    }

    function swapSourceList2(from, to) {
        AppHomeModel.editSettingWidget(widgetModel2.get(from)._slotID, widgetModel2.get(to)._slotID, AppHome_Enum.E_HOME_BASIC)
        if(isFromWidget1)
        {
            var tempSlotID = widgetModel2.get(from)._slotID;
            var tempWidgetName = widgetModel2.get(from)._widgetName;

            widgetModel2.get(from)._slotID = widgetModel2.get(to)._slotID
            widgetModel2.get(from)._widgetName = widgetModel2.get(to)._widgetName

            widgetModel2.get(to)._slotID = tempSlotID
            widgetModel2.get(to)._widgetName = tempWidgetName
        }
        else
        {
            //do nothing
        }

        listWidget2._dropItemIndex = -1
        listWidget2._dragItemIndex = -1
    }
}
