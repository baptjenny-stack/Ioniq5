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
    property string imgPath: defineModel.prefixImg99
    signal itemClicked(int _itemID, var _tonedown)
    signal itemDropped(int dragItemPage, int dragItemIndex, int dropItemPage,int dropItemIndex)
    property bool dragging: false
    property bool  customizeMode: false
    property bool isFullMode: AppHomeModel.isFullMode
    property bool isWideScreen: AppHomeModel.isWideScr
    property bool isFullScreen: isFullMode && isWideScreen
    property bool _isAdvancedMode: AppHomeModel.isAdvancedMode
    property int currentPageIdx: 0
    property int itemCountPerPage: 12
    signal itemPressAndHold()
    signal interDrop()
    signal drop()
    signal notifyReleaseDrop()
    signal notifyDisplaced()
    signal enableAllDropArea()
    signal triggerDragEvent()

    model: pageModel
    delegate:
        Item{
        id: itemContent
        property bool atPressState: true
        property bool isDisplacing: false
        property bool isOutOfList: false
        property bool isOutOfListFirstItem: false
        property bool disableDropArea: false
        width: root.cellWidth
        height: root.cellHeight
        property int itemIdx: index
        property int prevIndex: -1
        property int isDraggingItem: itemID == lastDragItemID
        opacity: firstDragIndex != index && (!isGridMoving && (itemIdx >= currentPageIdx * nbrItemsPerPage && itemIdx < (currentPageIdx + 1) * nbrItemsPerPage) || isOutOfList || isOutOfListFirstItem) && opacityAni == 1
        property int opacityAni: 1

        Connections {
            target: root
            onNotifyDisplaced: {
                if (isDisplacing == true)
                    console.log("reset isDisplacing")
                isDisplacing = false;
                isOutOfList = false
                isOutOfListFirstItem = false
                if (itemContent.isDraggingItem)
                {
                    prevIndex = index
                }

            }
            onEnableAllDropArea : {
                if (disableDropArea)
                {
                    console.log("[3] Enable DropArea for ", label)
                    disableDropArea = false
                }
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

        Component.onCompleted: {
            prevIndex = index
        }

        Component{
            id: idItemAllmenus
            QMenuItemAllowEmpty{
                id: idCusMenuItem
                fontLineHeight: 39
                iconTopMargin: 51
                iconTopMarginShadow: 36
                customizeState: root.customizeMode
                firstPress: itemContent.atPressState
                isEmptyItem: !(model.visible === true || (customizeMode && model.visibleForEdit))
                isUnsupported: model.visibleForEdit && !model.visible
                states:[
                    State {
                        name: "customize"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusMenuItem
                            fontLineHeight: 33
                            iconTopMargin: 15
                            iconTopMarginShadow:0
                        }
                    },
                    State {
                        name: "customize_drag"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusMenuItem
                            icoPressed: false
                            labelVisible: false
                        }
                    }
                ]
            }
        }
        Component{
            id: idItemMedia
            QMenuItem{
                fontLineHeight: 33
                firstPress: itemContent.atPressState
                labelVerticalCenterOffset: (24+((labelLineCount-1)*33)/2)
                iconTopMargin: 21
            }
        }

        Timer {
            id: delayPressTimer
            interval: 100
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
            property int fontSize: 33
            property int dragItemID: 0
            MouseArea{
                id: mouseArea
                anchors.fill: menuItem
                drag.axis: Drag.XandYAxis
                drag.minimumY: 255 - 180
                drag.maximumY: 255 - 180 + menuItem.height
                drag.minimumX: 0
                drag.maximumX: isFullScreen ? 1920 - cellWidth: 1280 - cellWidth
                enabled: (typeof model.visibleForEdit === 'undefined') ? false : ((model.visible === true || (customizeMode && model.visibleForEdit)) && itemContent.opacity == 1)
                property bool isDrag: false
                onReleased: {
                    timerLongPress.stop()
                    timerID.stop()
                    if(!isDrag && customizeMode && itemContent.atPressState){
                        if (delayPressTimer.running)
                        {
                            delayPressTimer.stop()
                        }
                    }
                    if(!customizeMode && itemContent.atPressState && !tonedown){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.itemClicked(itemID, tonedown)
                    }
                    else if(customizeMode && itemContent.atPressState){
//                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        menuItem.state = "normal"
                    }

                    if( dragging ){
                        dragging = false;
                        if (draggingPage == lastDropPage && draggingIndex == lastDropIndex)
                        {
                            console.log("same drag&drop -> Ignore.")
                        }
                        else
                        {
                            itemDropped(draggingPage, draggingIndex, lastDropPage, lastDropIndex)
                        }
                    }
                    itemContent.atPressState = false
                    isDrag = false
                    fakePosition.running = false
                }

                onPressed: {
                    timerLongPress.start()
                    itemContent.atPressState = true
                    if(customizeMode)
                    {
                        menuItem.dragItemID = menuItem.itemIndex
                        firstDragIndex = menuItem.itemIndex + currentPageIdx*itemCountPerPage
                        currentDropIndex = firstDragIndex
                        timerID.start()
                    }
                    delayPressTimer.start()
                }
//                onPressAndHold: {
//                    if(!customizeMode && itemContent.atPressState){
//                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                        itemPressAndHold()
//                    }
//                }
                function onLongPress(){
                    if(!customizeMode && itemContent.atPressState){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemPressAndHold()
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
                    if(customizeMode){
                        timerID.stop()
                        menuItem.state = "normal"
                        if( dragging ){
                            dragging = false;
                            itemDropped(draggingPage, draggingIndex, draggingPage, draggingIndex)
                        }
                        itemContent.atPressState = false
                    }else{
                        timerID.stop()
                        itemContent.atPressState = false
                    }
                    isDrag = false
                    fakePosition.running = false
                }
                function startDrag() {
                    if( customizeMode ){
                        menuItem.state = "drag_customize"
                        selectedItemId = menuItem.itemId
                        dragging = true
                        draggingIndex = menuItem.itemIndex
                        draggingPage = menuItem.pageIndex
                        lastDropIndex = menuItem.itemIndex
                        isDrag = true
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        fakePosition.running = true
                    }
                }
                Timer{
                    id: timerID
                    interval: 500
                    running: false
                    onTriggered: {
                        if (itemContent.atPressState == false)
                        {
                            console.log("[3] CHECK timerID onTriggered BUT itemContent.atPressState == false -> Do nothing.")
                        }
                        else
                        {
                            console.log("[3] CHECK timerID onTriggered")
                            mouseArea.startDrag()
                        }
                    }
                }
            }
            Timer {
                id: fakePosition
                interval: 5
                repeat: true
                running: false
                onTriggered: {
                    if(mouseArea.isDrag)
                    {
                        menuItem.Drag.hotSpot.x -= 1
                        menuItem.Drag.hotSpot.x += 1
                        menuItem.Drag.hotSpot.y -= 1
                        menuItem.Drag.hotSpot.y += 1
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
                        //20170515002
                        parent: parentView
                    }
                    PropertyChanges {
                        target: menuItem
                        anchors.fill: undefined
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
            visible: !AppHomeModel.isOnScrShowing

            Loader {
                id: loaderDropArea
                anchors.fill: parent
                sourceComponent: compDropArea
                Connections {
                    target: root
                    onNotifyReleaseDrop: {
                        if (loaderDropArea.item.containsDrag)
                        {
                            console.log("RELEASE DROP for DropArea ", dropRect.itemIndex)
                            if (loaderDropArea.item != undefined)
                            {
                                loaderDropArea.item.visible = false
                            }
                            loaderDropArea.sourceComponent = undefined
                            loaderDropArea.sourceComponent = compDropArea
                        }
                    }
                }
            }

            Component {
                id: compDropArea
                DropArea{
                    id: idDropArea
                    anchors{ fill: parent}
                    property bool delayEnabled: false
                    enabled: !disableDropArea && delayEnabled
                    onEntered:{
                        console.log("DropArea at item : ", dropRect.itemIndex)

                        if (firstDragIndex == -1)
                        {
                            return;
                        }
                        else if (firstDragIndex == dropRect.itemIndex)
                        {
                            currentDropIndex = dropRect.itemIndex
                            return;
                        }
                        currentDropIndex = dropRect.itemIndex
                        tmrStartDrop.start()
                    }
                    onExited: {
                        tmrStartDrop.stop()
                    }
                    onContainsDragChanged: {
                        console.log("DropArea ", dropRect.itemIndex, " containsDrag:", containsDrag)
                    }

                    Timer {
                        id: idEnableDropAreaTmr
                        interval: 100
                        onTriggered: {
                            delayEnabled = true
                        }
                        Component.onCompleted: {
                            start()
                        }
                    }
                }
            }



            Timer {
                id: tmrStartDrop
                interval: 200
                property int dragIndex: 0
                onTriggered: {
                    interDrop();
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

    remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; to: 0.5; duration: 1000 }
                NumberAnimation { properties: "x,y"; to: 100; duration: 1000 }
            }
        }

    displaced: Transition {
        id: displacedTrans
        property bool isDragItem: false

        SequentialAnimation {
            id: seqAni

            function isOutOfListItem()
            {
                var item = displacedTrans.ViewTransition.item;
                return item === null ? false : (item.itemIdx == (root.currentPageIdx+1) * nbrItemsPerPage && item.y < displacedTrans.ViewTransition.destination.y)
            }
            function isOutOfListFirstItemCheck()
            {
                var item = displacedTrans.ViewTransition.item;
                return item === null ? false : (item.itemIdx == (root.currentPageIdx) * nbrItemsPerPage - 1 && item.y > displacedTrans.ViewTransition.destination.y)
            }

            NumberAnimation {
                property: "opacityAni";
                to: 1
                duration: 0
            }

            ParallelAnimation {
                NumberAnimation {
                    property: "x";
                    to: {
                        var item = displacedTrans.ViewTransition.item;
                        var isDisplacing = (item === null ? false : (item.itemIdx + 1 == (root.currentPageIdx+1) * nbrItemsPerPage  && item.y > displacedTrans.ViewTransition.destination.y))
                        return item === null ? 0 : (isDisplacing ? displacedTrans.ViewTransition.destination.x + 250 :displacedTrans.ViewTransition.item.x)
                    }
                    duration: 0
                }
                NumberAnimation {
                    property: "y";
                    to: {
                        var item = displacedTrans.ViewTransition.item;
                        var isDisplacing = (item === null ? false : (item.itemIdx + 1 == (root.currentPageIdx+1) * nbrItemsPerPage  && item.y > displacedTrans.ViewTransition.destination.y))
                        return item === null ? 0 : (isDisplacing? displacedTrans.ViewTransition.destination.y - 200 :displacedTrans.ViewTransition.item.y)
                    }
                    duration: 0
                }
            }

            ParallelAnimation {
                id: customAnimation

                NumberAnimation {
                    property: "x";
                    to: seqAni.isOutOfListItem() ? displacedTrans.ViewTransition.item.x + 250 : seqAni.isOutOfListFirstItemCheck() ? displacedTrans.ViewTransition.item.x - 250 : displacedTrans.ViewTransition.destination.x
                    duration: displacedTrans.ViewTransition.item === null ? 0 : (displacedTrans.ViewTransition.item.isDraggingItem ? 0 : 200)
                }
                NumberAnimation {
                    property: "y";
                    to: seqAni.isOutOfListItem() ? displacedTrans.ViewTransition.item.y - 200 : seqAni.isOutOfListFirstItemCheck() ? displacedTrans.ViewTransition.item.y + 200 : displacedTrans.ViewTransition.destination.y
                    duration: displacedTrans.ViewTransition.item === null ? 0 : (displacedTrans.ViewTransition.item.isDraggingItem ? 0 : 200)
                }

            }
            NumberAnimation {
                property: "opacityAni";
                to: seqAni.isOutOfListItem()? 0 : 1
                duration: 0
            }

//            NumberAnimation{properties:"x,y"; duration: (displacedTrans.ViewTransition.item.isDraggingItem) ? 0 :200;}

            NumberAnimation {
                property: "opacityAni";
                to: 1
                duration: 0
            }
        }


        ViewTransition.onItemChanged: {
            if (running)
            {
                var item = displacedTrans.ViewTransition.item;

                if ((item.itemIdx + 1 == (root.currentPageIdx+1) * nbrItemsPerPage  && item.y > displacedTrans.ViewTransition.destination.y))
                {
                    console.log("set isDisplacing true for ", item.itemIdx)
                    item.isDisplacing = true
                }
                else if (item.itemIdx == (root.currentPageIdx+1) * nbrItemsPerPage && item.y < displacedTrans.ViewTransition.destination.y) //Wipe out
                {
                    console.log("set isOutOfList true for ", item.index)
                    item.isOutOfList = true
                }
                else if (item.itemIdx == (root.currentPageIdx) * nbrItemsPerPage - 1 && item.y > displacedTrans.ViewTransition.destination.y) //Wipe out first item
                {
                    console.log("set isOutOfListFirstItem true for ", item.itemIdx)
                    item.isOutOfListFirstItem = true
                }

                console.log("disable DropArea for ", item.itemIdx)
                item.disableDropArea = true
                item.prevIndex = item.itemIdx
            }
        }
        onRunningChanged: {
            console.log("[NTH] displaced running:", running)
            if (running)
            {
                var item = displacedTrans.ViewTransition.item;
                console.log("item idx: ", item.itemIdx, "|",item.y,"|", displacedTrans.ViewTransition.destination.y)
                if ((item.itemIdx + 1 == (root.currentPageIdx+1) * nbrItemsPerPage  && item.y > displacedTrans.ViewTransition.destination.y))
                {
                    console.log("set isDisplacing true for ", item.itemIdx)
                    item.isDisplacing = true
                }
                else if (item.itemIdx == (root.currentPageIdx+1) * nbrItemsPerPage && item.y < displacedTrans.ViewTransition.destination.y) //Wipe out
                {
                    console.log("set isOutOfList true for ", item.itemIdx)
                    item.isOutOfList = true
                }
                else if (item.itemIdx == (root.currentPageIdx) * nbrItemsPerPage - 1 && item.y > displacedTrans.ViewTransition.destination.y) //Wipe out first item
                {
                    console.log("set isOutOfListFirstItem true for ", item.itemIdx)
                    item.isOutOfListFirstItem = true
                }
                console.log("disable DropArea for ", item.itemIdx)
                item.disableDropArea = true
                item.prevIndex = item.itemIdx

            }
            else
            {
                console.log("enableAllDropArea")
                root.enableAllDropArea();
                root.triggerDragEvent();
                root.notifyDisplaced()
                isDragItem = false
            }
        }

    }
}
