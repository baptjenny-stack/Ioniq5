import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0
GridView {
    id: root
    property var rootView
    property var parentView
    property int pageIndex
    property int selectedItemId
    property var pageModel
    property string imgPath
    signal itemClicked(int _itemID, var _tonedown, var _isAVSelected)
    signal itemDropped(int dropItemPage,int dropItemIndex, int dragItemIndex)
    signal itemPressAndHold()
    signal enableAllDropArea();
    signal triggerDragEvent();
    property bool dragging: false
    property bool  customizeMode: false
    property bool isFullScreen: AppHomeModel.isFullMode && AppHomeModel.isWideScr

    model: pageModel
    delegate:
        Item{
        id: itemContent
        property bool atPressState: true
        width: root.cellWidth
        height: root.cellHeight

        property string itemLabelDisplay: TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
        property bool disableDropArea: false
        Connections {
            target: root
            onEnableAllDropArea : {
                disableDropArea = false
            }
            onTriggerDragEvent: {
                if (mouseArea.isDrag)
                {
                    console.log("[NTH] onTriggerDragEvent mouseArea.isDrag:", mouseArea.isDrag)
                    menuItem.Drag.hotSpot.x += 1;
                    menuItem.Drag.hotSpot.x -= 1;
                }
            }
        }

        Component{
            id: idItemAllmenus
            QMenuItem{
                id: idCusMenuItem
                fontLineHeight: 39
                labelVerticalCenterOffset: (38+((labelLineCount-1)*39)/2)
                iconTopMargin: 51
                customizeState: root.customizeMode
                firstPress: itemContent.atPressState
                states:[
                    State {
                        name: "customize"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusMenuItem
                            fontLineHeight: 33
                            labelVerticalCenterOffset: 23+((labelLineCount-1)*33)/2
                            iconTopMargin: 18
                            editBgIcoSource: imageEditBG
                        }
                    }
                ]
            }
        }
        Component{
            id: idItemMedia
            QMenuItem{
                //                fontLineHeight: 33
                id:idCusItemMedia
                labelVerticalCenterOffset: (30+((labelLineCount-1)*33)/2)
                iconTopMargin: 30
                customizeState: root.customizeMode
                listType: AppHome_Enum.E_LIST_MEDIA_GATE
                firstPress: itemContent.atPressState
                states:[
                    State {
                        name: "customize"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusItemMedia
                            editBgIcoSource: imageEditBG
                            labelIcon.visible: true
                        }
                    },
                    State {
                        name: "customize_drag"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusItemMedia
                            icoPressed: false
                            labelIcon.visible: false
                        }
                    }
                ]
            }
        }
        Loader{
            id: menuItem
            sourceComponent: getSourceItem()
            state: "normal"
            anchors.fill: parent
            Drag.active: mouseArea.drag.active
            Drag.hotSpot.x: width/2
            Drag.hotSpot.y: height/2
            property int pageIndex: root.pageIndex
            property int itemIndex: index
            property int itemId: itemID
            property bool editBgVisible: false
            property int fontSize: /*customizeMode ? 33 :*/ 39
            property int dragItemID: 0
            QEnlargedMouseArea {
                id: mouseArea

                widthLeftMultiple:      1.0
                widthRightMultiple:     1.0
                heightTopMultiple:      index < nbrItemsPerPage/2               ? 1.5 : 1.0
                heightBottomMultiple:   1.0

                drag.axis: Drag.XandYAxis
                drag.minimumY: 0
                drag.maximumY: menuItem.height
                drag.minimumX: 0
                drag.maximumX: isFullScreen ? 1920 - cellWidth : 1280 - cellWidth
                property bool isDrag: false
                onReleased: {
                    timerLongPress.stop()
                    timerID.stop()
                    if(!isDrag && customizeMode && itemContent.atPressState){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    }
                    if(!customizeMode && itemContent.atPressState && !tonedown){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemContent.atPressState = false
                        root.itemClicked(itemID, tonedown, isAVSelected)
                    }
                    else if(customizeMode && itemContent.atPressState)
                    {
//                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        menuItem.state = "normal"
                    }
                    if( dragging ){
                        dragging = false;
                        root.itemDropped(menuItem.pageIndex, menuItem.itemIndex, menuItem.dragItemID)
                    }
                    itemContent.atPressState = false
                    isDrag = false
                }
                onPressed: {
//                    timerLongPress.start()
                    itemContent.atPressState = true
                    if(customizeMode)
                    {
                        timerID.start()
                        menuItem.dragItemID = menuItem.itemIndex
                    }
                }
//                onPressAndHold: {
//                    if(!customizeMode && itemContent.atPressState){
//                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                        itemPressAndHold()
//                        itemContent.atPressState = false
//                    }
//                }

                onExited: {
                    timerLongPress.stop()
                }

                function onLongPress(){
                    if(!customizeMode && itemContent.atPressState){
                        isDrag = true
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemPressAndHold()
                        itemContent.atPressState = false
                    }
                    timerLongPress.stop()
                }

                Timer {
                    id: timerLongPress
                    interval: 650
                    running: false
                    repeat: false
                    onTriggered: {
                        mouseArea.onLongPress()
                    }
                }

                onPositionChanged: {
                    if(!mouseArea.containsMouse && itemContent.atPressState && menuItem.state == "normal") {
                        timerID.stop()
                        itemContent.atPressState = false
                    }
                }

                onCanceled: {
                    timerLongPress.stop()
                    if(customizeMode && dragging){
                        timerID.stop()
                        menuItem.state = "normal"
                        dragging = false;
                        root.itemDropped(menuItem.pageIndex, menuItem.itemIndex, menuItem.dragItemID)
                        itemContent.atPressState = false
                    }else{
                        timerID.stop()
                        itemContent.atPressState = false
                    }
                    isDrag = false

                }
                function startDrag() {
                    if( customizeMode ){
                        menuItem.state = "drag_customize"
                        selectedItemId = menuItem.itemId
                        dragging = true
                        rootView.draggingIndex = menuItem.itemIndex
                        rootView.draggingPage = menuItem.pageIndex
                        isDrag = true
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    }
                }
                Timer{
                    id: timerID
                    interval: 500
                    running: false
                    onTriggered: {
                        mouseArea.startDrag()
                    }
                }
            }
            // define state during dragging
            states:[
                State{
                    name: "normal"
                    PropertyChanges {
                        target: mouseArea
                        drag.target: undefined
                    }
                    PropertyChanges {
                        target: menuItem.item
                        state: "customize"
                    }
                },
                State{
                    name: "drag_customize"
                    PropertyChanges {
                        target: mouseArea
                        drag.target: menuItem
                    }
                    PropertyChanges {
                        target: menuItem.item
                        state: "customize_drag"
                    }
                    ParentChange{
                        target: menuItem
                        parent: parentView
                    }
                    PropertyChanges {
                        target: menuItem
                        anchors.fill: undefined
                        editBgVisible: true
                        opacity: (selectedItemId === itemID) ? 0.7 : 1
                    }
                }
            ]
        }
        // Drop area for exchanging position when other item's dragging over this item
        Item{
            id: dropRect
            property int itemIndex: index
            property int pageIndex: root.pageIndex
            anchors.fill: parent
            DropArea{
                anchors.fill: parent
                enabled: !disableDropArea
                onEntered:{
                    if( drag.source.pageIndex !== dropRect.pageIndex ){
                        // move between pages, move the dummy item
                        if( rootView.menuDummyItemIdx !== dropRect.itemIndex ){
                            var tmp = dropRect.itemIndex
                            pageModel.move(rootView.menuDummyItemIdx , dropRect.itemIndex, 1)
                            rootView.menuDummyItemIdx = tmp
                        }
                    }
                    else{
                        //move inside the same page
                        if(drag.source.itemIndex !== dropRect.itemIndex ){
                            pageModel.move(drag.source.itemIndex, dropRect.itemIndex, 1)
                        }
                    }
                }
            }
        }
        function getSourceItem(){
            switch( listType ){
            case AppHome_Enum.E_LIST_ALL_MENUS:
            case AppHome_Enum.E_LIST_SETUP_MAIN:
                return idItemAllmenus
            case AppHome_Enum.E_LIST_MEDIA_GATE:
                return idItemMedia
            default:
                return ""
            }
        }
    }
    displaced: Transition {
        id: displacedItem

        ViewTransition.onItemChanged: {
            if (running)
            {
                console.log("disableDropArea for ", displacedItem.ViewTransition.item.itemLabelDisplay)
                displacedItem.ViewTransition.item.disableDropArea = true
            }
        }
        onRunningChanged: {
            console.log("[NTH] displaced running:", running)
            if (running)
            {
                console.log("disableDropArea for ", displacedItem.ViewTransition.item.itemLabelDisplay)
                displacedItem.ViewTransition.item.disableDropArea = true
            }
            else
            {
                console.log("enableAllDropArea")
                root.enableAllDropArea();
                root.triggerDragEvent();
            }
        }
        NumberAnimation{properties:"x,y"; duration: 200;}
    }
}
