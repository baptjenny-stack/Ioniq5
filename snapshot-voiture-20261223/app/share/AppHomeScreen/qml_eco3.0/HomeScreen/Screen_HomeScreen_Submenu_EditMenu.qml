import QtQuick 2.3
import QtQml 2.2
import AppHome_Enum 1.0
import HMIEVENTS   1.0

import "../component"
import "../component/common"
import "../component/MyMenuComponent"

QRootScreen {
    id: root

    property var m_states:  ["normal", "edit"]
    property var m_states2:  ["normal", "edit"]
    property string m_pathImage: defineModel.prefixImg99
    property string m_pathImage72: defineModel.prefixImg72
    property bool dragLeftItem: false
    property int dragItemID: -1
    property int dropItemID: -1
    property int dragPosition: -1
    property int dropPostion: -1
    property var optMenuModelData: AppHomeModel.isAdvancedMode? (AppHomeModel.listWidgetAdvVisibleCount() > 3? [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_WIDGET, label: TranslationsModel.STR_HOME_EDIT_WIDGET, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_MENU,   label: TranslationsModel.STR_HOME_EDIT_MENUS, isItemSelect: false, isEnabled: false},
                                                                                                                 ] : [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                 ])
                                                              : (AppHomeModel.listWidgetAdvVisibleCount() > 2? [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_WIDGET, label: TranslationsModel.STR_HOME_EDIT_WIDGET, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_MENU,   label: TranslationsModel.STR_HOME_EDIT_MENUS, isItemSelect: false, isEnabled: false},
                                                                                                                 ] : [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                 ])


    anchors.leftMargin:     (AppHomeModel.usingRHD) ? (640): (0)
    y:                       0
    width:                  AppHomeModel.isWideScr? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height:                 DEVICE_HEIGHT
    focus:                  isOnTop
    objectName:             "Screen_Edit_Menu"
    isEnable: !AppHomeModel.sysPopupShowing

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

    Item {
        id: top_bar
        anchors.top: parent.top
        anchors.topMargin: 90
        anchors.left: parent.left
        anchors.right: parent.right
        height: bgTopBar.height

        Q_ThemeImage {
            id: bgTopBar
            fillMode: Image.TileHorizontally
            width: top_bar.width
            themeSource: "image://AppHomeScreen/general/co_bg_title_bar.png"
        }

//        Q_ThemeImage {
//            id: iconTopBar
//            themeSource: "image://AppHomeScreen/home/home_ic_settings.png"
//            anchors.verticalCenter: parent.verticalCenter
//            anchors.left: parent.left
//            anchors.leftMargin: 30
//        }

//        QText {
//            id: titleTopBar
//            text: TranslationsModel.STR_HOME_TITLE_EDIT_MENUS
//            anchors.verticalCenter: parent.verticalCenter
//            anchors.left: parent.left
//            anchors.leftMargin: 105
//            font.pixelSize: 42
//            textBold: true
//            color: "#FFFFFF"
//        }
    }

    QMenuBarSubmenu{
        id: headerMenuStatusBar
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_TITLE_EDIT_MENUS
        defaultEnale: true
        fullModeForTopBar: false
        onButtonDefaultClicked: {
            console.log("[3] Default Button Click")
            AppHomeModel.defaultEditHomeicon(AppHome_Enum.E_LIST_EDIT_MENU)
            reloadListMenuSelected()
        }
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: content_bound
        opacityTarget: content_bound
    }

    Item {
        id: content_bound
        anchors.top: top_bar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        Item {
            id: content_right
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: AppHomeModel.isWideScr? 1281 : 800

            Q_ThemeImage {
                id: home_bg_setting
                anchors.top: content_right.top
                anchors.left: parent.left
                themeSource: AppHomeModel.isWideScr? "image://AppHomeScreen/home/home_bg_setting_01.png" : "image://AppHomeScreen/home/home_bg_setting_01_8.png"		//20170822006_Modify
            }

            QText {
                id: guide_edit_menus
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 39 + (guide_edit_menus.lineCount - 1) * 39 / 2
                anchors.left: parent.left
                anchors.leftMargin: AppHomeModel.isWideScr? 72 : 81
                //horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                width: AppHomeModel.isWideScr? 1137 : 665
                height: guide_edit_menus.contentHeight
                wrapMode: Text.Wrap
                color: defineModel.Color888888
                text: AppHomeModel.isWideScr? TranslationsModel.STR_HOME_EDIT_MENU_HELP : TranslationsModel.STR_HOME_EDIT_MENU_HELP_8//"Drag the icons on the left to change the four buttons at the bottom of the Home Screen."
                font.pixelSize: 33
            }

            Q_ThemeImage {
                id: home_edit_row
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.topMargin: 249
                themeSource: "image://AppHomeScreen/home/home_ic_edit_arrow02.png"
            }

            QText {
                text: TranslationsModel.STR_HOME_ALL_MENU
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.left: parent.left
                anchors.leftMargin: 90
                anchors.top: parent.top
                anchors.topMargin: 428 - font.pixelSize/2
                font.pixelSize: 33
                color: "#333333"
                height: 39
                wrapMode: Text.Wrap
                width: 153
                lineHeightMode: Text.FixedHeight
                lineHeight: 33
            }

            Q_ThemeImage {
                id: home_bg_setting_2
                anchors.left: home_edit_row.right
                anchors.top: parent.top
                anchors.topMargin: 270
                themeSource: AppHomeModel.isWideScr? "image://AppHomeScreen/home/home_bg_setting_02.png" : "image://AppHomeScreen/home/home_bg_setting_02_8.png"		//20170822006_Modify
            }

            QListVew {
                id: m_list_view_target
                anchors.top: home_bg_setting_2.top
                anchors.left: home_bg_setting_2.left
                anchors.leftMargin: 14
                orientation: ListView.Horizontal
                interactive: false
                width: AppHomeModel.isWideScr? 1050 : 548
                model: modelListMenuSelected
                state: m_states2[0]

                delegate: Item {
                    id: item_delegate_right
                    property string iconN: m_pathImage + model.iconN
                    property string iconD: m_pathImage + model.iconD
                    property string label: TranslationsModel.getDefineLocalize(model.label) + AppHomeModel.textUpdate
                    property int slotID: model.itemID
                    property var temp2
                    property double mouseTouchX: 0
                    property double mouseTouchY: 0
                    property bool firstPress: true
                    width: edit_menu_item.width
                    height: edit_menu_item.height

                    QEditMenuItemRight {
                        id: edit_menu_item
                        sourceItem: m_pathImage+ model.iconN
                        slotID: model.itemID
                        pos: model.pos
                        property int _currentIndex: index
                        iconLabel: TranslationsModel.getDefineLocalize(model.label) + AppHomeModel.textUpdate
                        state: m_states2[0]
                        isActiveDrag: edit_menu_item.state === m_states2[1]? true : false
                        MouseArea {
                            id: mouseArea2
                            anchors.fill: parent
                            drag.target: edit_menu_item
                            drag.axis: Drag.XAndYAxis
                            drag.minimumX: -16
                            drag.maximumX: root.width - edit_menu_item.width - 16
                            drag.minimumY: -2
                            drag.maximumY: 536 - edit_menu_item.height
                            onPressed: {
                                item_delegate_right.firstPress = true
                                timerID2.start()
                                root.dragLeftItem = false
                            }
                            onReleased: {
                                timerID2.stop()
                                if (edit_menu_item.state === m_states2[1]) {
                                    item_delegate_right.opacity = 1
                                    edit_menu_item.Drag.drop()
                                    edit_menu_item.state = m_states2[0]
                                    root.dragItemID = -1
                                }
                                if(root.dragPosition !== -1 && root.dropPostion !== -1 && root.dragPosition !== root.dropPostion)
                                {
                                    AppHomeModel.updateHomeMenuByPos(root.dragPosition, root.dropPostion)
                                    root.dragPosition = -1
                                    root.dropPostion = -1
                                }
//                                if(item_delegate_right.firstPress)
//                                {
//                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                                }
                                item_delegate_right.firstPress = false
                            }
                            onPositionChanged: {
                                if(!mouseArea2.containsMouse && item_delegate_right.firstPress) {
                                    timerID2.stop()
                                    item_delegate_right.firstPress = false
                                }
                            }

                            onCanceled: {
                                timerID2.stop()
                                if (edit_menu_item.state === m_states2[1]) {
                                    item_delegate_right.opacity = 1
                                    edit_menu_item.Drag.drop()
                                    edit_menu_item.state = m_states2[0]
                                    root.dragItemID = -1
                                }
                                if(root.dragPosition !== -1 && root.dropPostion !== -1 && root.dragPosition !== root.dropPostion)
                                {
                                    AppHomeModel.updateHomeMenuByPos(root.dragPosition, root.dropPostion)
                                    root.dragPosition = -1
                                    root.dropPostion = -1
                                }
                                item_delegate_right.firstPress = false

//                                if(edit_menu_item.state === m_states2[1]){
//                                    timerID2.stop()
//                                    item_delegate_right.opacity = 1
//                                    edit_menu_item.Drag.drop()
//                                    edit_menu_item.state = m_states2[0]
//                                    if(root.dragPosition !== -1 && root.dropPostion !== -1)
//                                    {
//                                        AppHomeModel.updateHomeMenuByPos(root.dragPosition, root.dragPosition)
//                                    }
//                                    root.dragPosition = -1
//                                    root.dropPostion = -1
//                                }else{
//                                    timerID2.stop()
//                                }
//                                item_delegate_right.firstPress = false
                            }
                            function startDrag2(){
                                edit_menu_item.state = m_states2[1]
                                item_delegate_right.opacity = 1
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            }
                            Timer{
                                id: timerID2
                                interval: 500
                                running: false
                                onTriggered: {
                                    if(item_delegate_right.firstPress)
                                    {
                                        mouseArea2.startDrag2()
                                    }
                                    else
                                    {
                                        console.log("[3] CHECK timerID onTriggered BUT itemContent.atPressState == false -> Do nothing.")
                                    }
                                }
                            }
                        }
                        states: [
                            State {
                                name: m_states2[0]

                                PropertyChanges {
                                    target: mouseArea2
                                    drag.target: undefined
                                }
                            },
                            State {
                                name: m_states2[1]

                                PropertyChanges {
                                    target: mouseArea2
                                    drag.target: edit_menu_item
                                }

                                ParentChange {
                                    target: edit_menu_item
                                    parent: content_bound
                                }

                                PropertyChanges {
                                    target: edit_menu_item
                                    isActiveDrag: true
                                }

                                PropertyChanges {
                                    target: edit_menu_item
                                    x: edit_menu_item.x + 10
                                    y: edit_menu_item.y - 10
                                }
                            }
                        ]

                        Drag.active: mouseArea2.drag.active
                        Drag.hotSpot.x: edit_menu_item.width / 2
                        Drag.hotSpot.y: edit_menu_item.height / 2
                    }

                    Item{
                        id: dropRect
                        anchors.fill: parent


                        DropArea {
                            id: m_dropArea
                            anchors.fill: parent

                            onEntered: {
                                if (!root.dragLeftItem && (drag.source._currentIndex !== edit_menu_item._currentIndex)){
                                    root.dragPosition = drag.source.pos
                                    root.dropPostion = edit_menu_item._currentIndex
                                    root.dragItemID = drag.source.slotID
                                    modelListMenuSelected.move(drag.source._currentIndex, edit_menu_item._currentIndex, 1)
                                }
                                else if(root.dragLeftItem){
                                    edit_menu_item.icoFocus = true
                                }
                            }

                            onExited: {
                                if(root.dragLeftItem){
                                    edit_menu_item.icoFocus = false
                                }
                            }

                            onDropped: {
                                if(root.dragLeftItem){
                                    edit_menu_item.icoFocus = false
                                    AppHomeModel.updateSettingEditMenu(drag.source.slotID, edit_menu_item.slotID)
                                    edit_menu_item.slotID     = drag.source.slotID
                                    edit_menu_item.sourceItem = drag.source.sourceItem
                                    edit_menu_item.iconLabel      = drag.source.iconLabel
                                }
                            }
                        }
                    }
                    Connections{
                        target: AppHomeModel
                        onCurrentShowingAppIDChanged: {
                            if(root.dragLeftItem){
                                root.dragLeftItem = false
                                edit_menu_item.icoFocus = false
                                reloadListMenuSelected()
                            }
                        }

                        onNotifySystemPopupStateChanged:{
                            if(root.dragLeftItem){
                                edit_menu_item.icoFocus = false
                                reloadListMenuSelected()
                                root.dragLeftItem = false
                            }
                        }
                    }
                }
                displaced: Transition {
                    NumberAnimation{properties:"x,y"; duration: 200;}
                }
            }
        }

        Item {
            id: content_left
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: AppHomeModel.isWideScr? 639 : 480

            QListVew {
                id: m_list_items
                property bool isListTransition: false
                _stopAtBounds: false
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.topMargin: 2
                clip: true
                height: parent.height
                width: parent.width
                model: AppHomeModel.listEditMenuSetting
                snapMode: ListView.SnapToItem

                delegate: Item {
                    id: item_delegate
                    visible: model.modelData.visible
                    property bool isDisabled:   false
                    property bool isSelected:   AppHomeModel.isSelectedToListMenuHomeItem(model.modelData.itemID)//model.modelData.tonedown
                    property string iconN: m_pathImage72 + model.modelData.iconP //In C, iconP is the normal icon for 72x72 image.
                    property string iconD: m_pathImage72 + model.modelData.iconF //In C, iconF is the disabled icon for 72x72 image.
                    property string label: TranslationsModel.getDefineLocalize(model.modelData.label) + AppHomeModel.textUpdate
                    property int slotID: model.modelData.itemID
                    property var temp
                    property bool firstPress: true
                    property int _currentIndex: index
                    width: model.modelData.visible ? m_list_items.width : 0
                    height: model.modelData.visible ? 108 : 0
                    state: m_states[0]

                    Component.onCompleted: {
                        if(item_delegate.label == TranslationsModel.STR_HOME_PHONE_PROJECTION_S){
                            item_delegate.label = TranslationsModel.STR_HOME_PHONE_PROJECTION
                        }
                    }

                    Q_ThemeImage {
                        id: item_icon
                        anchors.left: parent.left
                        anchors.leftMargin: AppHomeModel.isWideScr? 99 : 30
                        anchors.verticalCenter: parent.verticalCenter
                        width: 72
                        height: 72
                        themeSource: (item_delegate.isSelected || item_delegate.isDisabled)? item_delegate.iconD : item_delegate.iconN
                    }

                    QText {
                        id: item_text
                        anchors.left: item_icon.right
                        anchors.leftMargin: 39
                        anchors.verticalCenter: parent.verticalCenter
                        width: AppHomeModel.isWideScr? 396 : 306
                        font.pixelSize: 39
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        text: label
                        wrapMode: Text.Wrap
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 39
                        color: (item_delegate.isDisabled || item_delegate.isSelected )? "#4E4E4E" : "#FFFFFF"
                    }

                    Item{
                        id: list_line
                        anchors.bottom: parent.bottom
                        height: left_line_image.height
                        width: parent.width
                        Q_ThemeImage{
                            id: left_line_image
                            anchors.left: parent.left
                            width:  sourceSize.width
                            height: sourceSize.height
                            themeSource: defineModel.co_bg_list_line_l
                        }

                        Q_ThemeImage{
                            fillMode: Image.TileHorizontally
                            verticalAlignment: Image.AlignLeft
                            anchors.left: left_line_image.right
                            anchors.right: right_list_image.left
                            themeSource: defineModel.co_bg_list_line_m
                        }

                        Q_ThemeImage {
                            id: right_list_image
                            anchors.right: parent.right
                            width: sourceSize.width
                            height: sourceSize.height
                            themeSource: defineModel.co_bg_list_line_r
                        }
                    }

                    MouseArea {
                        id: mouseArea1
                        anchors.fill: parent
                        drag.target: item_delegate
                        drag.axis: Drag.XAndYAxis
                        drag.minimumX: -35 //33 is the boundary area of home_bg_edit_list_move.png
                        drag.maximumX: root.width - (315 - 33) - 12 // 315 is width of home_bg_edit_list_move.png
                        drag.minimumY: -29
                        drag.maximumY: 540 - (288 - 29)//288 is height of home_bg_edit_list_move.png
                        onPressed: {
                            timerID.start()
                            root.dragLeftItem = true
                            item_delegate.firstPress = true
                        }
                        onReleased: {
//                            if(item_delegate.isSelected == false && item_delegate.firstPress)
//                            {
//                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                            }
                            timerID.stop()
                            if (item_delegate.state === m_states[1]) {
                                item_delegate.temp.Drag.drop()
                                item_delegate.temp.destroy()
                                item_delegate.state = m_states[0]
                                item_delegate.isDisabled = false
                            }
                        }
                        onPositionChanged: {
//                            if (item_delegate.temp !== undefined && item_delegate.temp !== null) {
//                                item_delegate.temp.x = mouse.x - 315 / 2
//                                item_delegate.temp.y = mouse.y - 94 //188 / 2
//                            }
                            if (!containsMouse && item_delegate.firstPress) {
                                timerID.stop()
                                item_delegate.firstPress = false
                            }
                        }
                        onCanceled: {
                            if (item_delegate.state === m_states[1]){
                                timerID.stop()
                                item_delegate.temp.destroy()
                                item_delegate.state = m_states[0]
                                item_delegate.isDisabled = false
                                edit_menu_item.icoFocus = false
                            }else{
                                timerID.stop()
                            }
                            item_delegate.firstPress = false
                        }
                        function startDrag(){
                            if (item_delegate.isSelected == false) {
                                item_delegate.state = m_states[1]
                                var component = Qt.createComponent("../component/QEditMenuItem.qml")
                                item_delegate.temp = component.createObject(item_delegate, {"x": mouseArea1.mouseX - 315 / 2, "y": mouseArea1.mouseY - 144, "isActiveDrag": true, "slotID": item_delegate.slotID, "sourceItem": item_delegate.iconN, "iconLabel": item_delegate.label, "isFromLefttList": true});
                                item_delegate.temp.parent = content_bound
                                item_delegate.isDisabled = true
                                if(item_delegate.temp.x < -35) item_delegate.temp.x = -35 //-35 is drag.minimumX
                                if(item_delegate.temp.y < -29) item_delegate.temp.y = -29 // -29 is drag.minimumY
                                if(item_delegate.temp.y > (540 - (288 - 29))) item_delegate.temp.y = 540 - (288 - 29) // 540 - (288 - 29) is drag.maximumY
                                if(m_list_items.isListTransition)
                                {
                                    console.log("[3] Current item when Drag : " + item_delegate._currentIndex)
                                    m_list_items.returnToBounds()
                                }

                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            }
                        }
                        Timer{
                            id: timerID
                            interval: 500
                            running: false
                            onTriggered: {
                                if(item_delegate.firstPress)
                                {
                                    mouseArea1.startDrag()
                                }
                                else
                                {
                                    console.log("[3] CHECK timerID onTriggered BUT itemContent.atPressState == false -> Do nothing.")
                                }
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
                                drag.target: item_delegate.temp
                            }

                            ParentChange {
                                target: mouseArea1
                                parent: content_bound
                            }
                        }
                    ]
                    Connections {
                        target: AppHomeModel
                        onListMenuHomeItemChanged:
                        {
                            isSelected = AppHomeModel.isSelectedToListMenuHomeItem(model.modelData.itemID)
                        }
                        onMenuListUpdated: {
                            if(AppHome_Enum.E_LIST_MENU_HOME === lstTarget){
                                var _listEditMenuItem = AppHomeModel.listEditMenuSetting
                                for (var i = 0; i < itemCount; i++){
                                    if(item_delegate.state === m_states[1])
                                    {
                                        console.log("[3] Update list at Dragging state")
                                        if(itemIds[i] === item_delegate.temp.slotID) {
                                            for(var j = 0; j < _listEditMenuItem.length; j++)
                                            {
                                                if(itemIds[i] === _listEditMenuItem[j].itemID)
                                                {
                                                    if(_listEditMenuItem[j].visible)
                                                    {
                                                        item_delegate.temp.sourceItem = m_pathImage + _listEditMenuItem[j].iconN
                                                        item_delegate.temp.iconLabel = TranslationsModel.getDefineLocalize(_listEditMenuItem[j].label)
                                                    }
                                                    else
                                                    {
                                                        item_delegate.temp.destroy()
                                                        item_delegate.state = m_states[0]
                                                        item_delegate.isDisabled = false
                                                        reloadListMenuSelected()
                                                        item_delegate.firstPress = false
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                onMovementStarted: m_list_items.isListTransition = true
                onMovementEnded: m_list_items.isListTransition = false
            }

            QHMI_StraightScrollBar{
                id: scroll_id
                anchors.right: parent.right
                anchors.top: parent.top
                listContentY: m_list_items.contentY
                listContentHeight: 108 * AppHomeModel.countVisibleEditMenuList//m_list_items.contentHeight * AppHomeModel.countVisibleEditMenuList() / m_list_items.count
                listHeight: m_list_items.height
                visible: m_list_items.count > 5
                heightSet: m_list_items.height
            }
            Q_ThemeImage {
                id: fix_list_tabline
                anchors.left: scroll_id.right
                themeSource: defineModel.co_bg_list_tabline
            }
        }
    }
    function reloadListMenuSelected(){
        var _listEditMenuItem = AppHomeModel.listMenuHomeItem;
        modelListMenuSelected.clear()

        for(var i = 0; i < _listEditMenuItem.length; i++) {
            //                if (_listEditMenuItem[i].tonedown) {
            modelListMenuSelected.append({ "itemID"      : _listEditMenuItem[i].itemID, "iconN"  : _listEditMenuItem[i].iconN, "label": _listEditMenuItem[i].label, "pos": _listEditMenuItem[i].pos})
            //                }
        }
    }

    ListModel {
        id: modelListMenuSelected

        Component.onCompleted : {
            var _listEditMenuItem = AppHomeModel.listMenuHomeItem;
            modelListMenuSelected.clear()

            for(var i = 0; i < _listEditMenuItem.length; i++) {
                //                if (_listEditMenuItem[i].tonedown) {
                modelListMenuSelected.append({ "itemID"      : _listEditMenuItem[i].itemID, "iconN"  : _listEditMenuItem[i].iconN, "label": _listEditMenuItem[i].label, "pos": _listEditMenuItem[i].pos})
                //                }
            }
        }
    }
    Connections {
        target: AppHomeModel
        onMenuListUpdated: {
            console.log("[3] onMenuListUpdated")
            if(AppHome_Enum.E_LIST_MENU_HOME === lstTarget){
                var _listMenuHomeItem = AppHomeModel.listMenuHomeItem;
                for(var i = 0; i < modelListMenuSelected.count; i++){
                    for (var j = 0; j < itemCount; j++){
                        if(itemIds[j] === modelListMenuSelected.get(i).itemID){
                            if(root.dragItemID === -1)
                            {
                                console.log("[3] notDrag")
                                modelListMenuSelected.setProperty(i, "pos", _listMenuHomeItem[i].pos)
                                modelListMenuSelected.setProperty(i, "label", _listMenuHomeItem[i].label)
                                modelListMenuSelected.setProperty(i, "itemID", _listMenuHomeItem[i].itemID)
                                modelListMenuSelected.setProperty(i, "iconN", _listMenuHomeItem[i].iconN)
                                modelListMenuSelected.setProperty(i, "iconF", _listMenuHomeItem[i].iconF)
                                modelListMenuSelected.setProperty(i, "iconP", _listMenuHomeItem[i].iconP)
                                modelListMenuSelected.setProperty(i, "iconD", _listMenuHomeItem[i].iconD)
                                modelListMenuSelected.setProperty(i, "tonedown", _listMenuHomeItem[i].tonedown)
                            }
                            else
                            {
                                console.log("[3] at Drag")
                                for(var k = 0; k < _listMenuHomeItem.length; k++)
                                {
                                    if(itemIds[j] === _listMenuHomeItem[k].itemID)
                                    {
                                        modelListMenuSelected.setProperty(i, "pos", _listMenuHomeItem[k].pos)
                                        modelListMenuSelected.setProperty(i, "label", _listMenuHomeItem[k].label)
                                        modelListMenuSelected.setProperty(i, "itemID", _listMenuHomeItem[k].itemID)
                                        modelListMenuSelected.setProperty(i, "iconN", _listMenuHomeItem[k].iconN)
                                        modelListMenuSelected.setProperty(i, "iconF", _listMenuHomeItem[k].iconF)
                                        modelListMenuSelected.setProperty(i, "iconP", _listMenuHomeItem[k].iconP)
                                        modelListMenuSelected.setProperty(i, "iconD", _listMenuHomeItem[k].iconD)
                                        modelListMenuSelected.setProperty(i, "tonedown", _listMenuHomeItem[k].tonedown)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Connections{
        target: AppHomeModel
        onListMenuHomePosChanged:
        {
            //Only use this signal when the Position or Visible properties of Item in List are changed.
            console.log("[3] ThanhDV10 Update state of List")
            root.dragPosition = -1
            root.dropPostion = -1
            var _listEditMenuItem = AppHomeModel.listMenuHomeItem;
            modelListMenuSelected.clear()

            for(var i = 0; i < _listEditMenuItem.length; i++) {
                //                if (_listEditMenuItem[i].tonedown) {
                modelListMenuSelected.append({ "itemID"      : _listEditMenuItem[i].itemID, "iconN"  : _listEditMenuItem[i].iconN, "label": _listEditMenuItem[i].label, "pos": _listEditMenuItem[i].pos})
                //                }
            }
        }
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }
        console.log("[3] onCompleted menu")
        AppHomeModel.listOptMenu = Qt.binding(function(){return optMenuModelData})
    }

    Component.onDestruction: {
        console.log("[3] onDestruction menu")
    }
}
