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
    signal itemPressAndHold()
    signal interDrop()
    signal dragStarted(int dragItemId, int dragPageIndex)

    model: pageModel
    delegate:
        Item{
        id: itemContent
        property bool atPressState: false
        width: root.cellWidth
        height: root.cellHeight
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
                upItem: index < k_nbrOfColumns
                states:[
                    State {
                        name: "customize"
                        when: customizeMode
                        PropertyChanges {
                            target: idCusMenuItem
                            fontLineHeight: 33
                            iconTopMargin: 15
                            iconTopMarginShadow: 0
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
                iconTopMargin: 0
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
            opacity: ((!customizeMode)
                      || (isGridMoving)
                      || (itemContent.atPressState)
                      || (pageIndex != currentPageIndex
                          && index < nbrItemsPerPage
                          && (currentDragItemID != itemId || pageIndex != currentDragItemPageIndex))) ? 1: 0
            onXChanged: {
                if(isFullScreen) {
                    if(menuItem.x > 1672 || menuItem.x < -24) {
                        isOverLap = true
                    }
                    else {
                        isOverLap = false
                    }
                }
                else {
                    if(menuItem.x > 1040 || menuItem.x < -15) {
                        isOverLap = true
                        if(menuItem.x < 0) {
                            isXLessThanZero = true
                        }
                        else {
                            isXLessThanZero = false
                        }
                    }
                    else {
                        isOverLap = false
                    }
                }
            }

            anchors.fill: parent
            Drag.active: mouseArea.drag.active
            Drag.hotSpot.x: width/2
            Drag.hotSpot.y: height/2
            property int pageIndex: root.pageIndex
            property int itemIndex: index + pageIndex * nbrItemsPerPage
            property int itemId: itemID
            property bool editBgVisible: false
            property int fontSize: customizeMode ? 33 : 39
            MouseArea {
                id: mouseArea
                anchors.fill: menuItem
//                widthLeftMultiple:      (index % (nbrItemsPerPage/2) == 0)      ? customizeMode ? 1.5 : 1.25 : 1.0
//                widthRightMultiple:     ((index+ 1) % (nbrItemsPerPage/2) == 0) ? customizeMode ? 1.5 : 1.25 : 1.0
//                heightTopMultiple:      index < nbrItemsPerPage/2               ? 1.5 : 1.0
//                heightBottomMultiple:   index >= nbrItemsPerPage/2              ? 1.5 : 1.0

                drag.axis: Drag.XandYAxis
                drag.minimumY: 255 - 180 - 3.3
                drag.maximumY: 255 - 180 + menuItem.height + (menuItem.height + 32 - 190)
                drag.minimumX: currentPageIndex === 0? (isFullScreen? 63 : 90) : -70
                drag.maximumX: getMaxX()
                enabled: model.visible === true || (customizeMode && model.visibleForEdit)
                property bool isDrag: false
                onReleased: {
//                    timerLongPress.stop()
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
                        itemDropped(draggingPage, draggingIndex, lastDropPage, lastDropIndex)
                    }
                    itemContent.atPressState = false
                    isDrag = false
                    fakePosition.running = false
                }

                onPressed: {
//                    timerLongPress.start()
                    itemContent.atPressState = true
                    if(customizeMode)
                    {
                        timerID.start()
                    }
                    delayPressTimer.start()
                }
                onPressAndHold: {
                    console.warn("Enter EDIT ITEM")
                    if(!customizeMode && itemContent.atPressState){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemPressAndHold()
                    }
                }
                function onLongPress(){
                    if(!customizeMode && itemContent.atPressState){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemPressAndHold()
                    }
//                    timerLongPress.stop()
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
//                    timerLongPress.stop()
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
                    console.log("startDrag")
                    if( customizeMode ){
                        menuItem.state = "drag_customize"
                        selectedItemId = menuItem.itemId
                        dragging = true
                        draggingIndex = menuItem.itemIndex
                        lastDropIndex = menuItem.itemIndex
                        isDrag = true
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        fakePosition.running = true
			// Save drag info for later use.
                        console.log("pageIndex: ", pageIndex, " | index: ", index)
                        dragStarted(menuItem.itemId, pageIndex)
//                        currentDragItemID = menuItem.itemId
//                        currentDragItemPageIndex = pageIndex
                        console.log("pageIndex: ", pageIndex, " | index: ", index)
                        rearrangeLoader.item.notifyReleaseDrop()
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
                            firstDragIndex = menuItem.itemIndex
                            currentDropIndex = firstDragIndex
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
            Timer {
                id: idEnableDropAreaTmr
                interval: 100
                onTriggered: {
                    idDropArea.enabled = true
                }
                Component.onCompleted: {
                    start()
                }
            }

            DropArea{
                id: idDropArea
                anchors{ fill: parent}
                enabled: isGridMoving
                visible: isGridMoving
                onEntered:{
                    console.log("Moving DropArea at item : ", dropRect.itemIndex + dropRect.pageIndex * nbrItemsPerPage)

                    if (firstDragIndex == -1)
                    {
                        return;
                    }
                    else if (firstDragIndex == dropRect.itemIndex + dropRect.pageIndex * nbrItemsPerPage)
                    {
                        currentDropIndex = dropRect.itemIndex + dropRect.pageIndex * nbrItemsPerPage
                        return;
                    }
                    currentDropIndex = dropRect.itemIndex + dropRect.pageIndex * nbrItemsPerPage
//                    tmrStartDrop.start()
                }
                onExited: {
//                    tmrStartDrop.stop()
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

        function getMaxX() {
            if(isFullScreen) {
                if((totalPagesDisplay === 2 && currentPageIndex === 1) || ((totalPagesDisplay === 3 && currentPageIndex === 2))) {
                    return 1570 + (75-63)
                }
                else {
                    return 1920
                }

            }
            else {
                if((totalPagesDisplay === 2 && currentPageIndex === 1) || ((totalPagesDisplay === 3 && currentPageIndex === 2))) {
                    return 935
                }
                else {
                    return 1280
                }
            }
        }
    }
    displaced: Transition {
        id: displacedTrans

        NumberAnimation{properties:"x,y"; duration: 200;}
    }
}
