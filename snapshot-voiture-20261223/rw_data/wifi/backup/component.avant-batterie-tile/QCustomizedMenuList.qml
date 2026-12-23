import QtQuick 2.3
import QtGraphicalEffects 1.0

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"

import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item{
    id: root
    readonly property int k_nbrOfRows: 2
    property string prefixImg: defineModel.prefixImg99
    property bool isFullMode: AppHomeModel.isFullMode
    property int k_itemWidth: (isFullMode && AppHomeModel.isWideScr) ? 379 : 251//306  // item width
    property int k_itemHeight: 237//249 // item height
    property int k_itemWidth_custo: 272
    property int k_itemWidth_custo_s: 248
    property int k_itemHeight_custo: 207
    property int k_menuPageWidth : (isFullMode && AppHomeModel.isWideScr) ? k_itemWidth * 5: k_itemWidth * 5
    property int k_menuPageHeight : k_itemHeight*2
    property int k_nbrOfColumns: 5//(isFullMode && AppHomeModel.isWideScr) ? 6 : 4
    property int nbrItemsPerPage: k_nbrOfRows*k_nbrOfColumns
    property var lstModel                            // model for menu list
    property bool  customizeMode: false          // TRUE is the list is being re-arranged
    property alias listPosY: menuList.y           // position Y of the list
    property int totalPages: 0    // total menu pages
    property int listType         // list type: allmenus, setup main, media,...
    property bool custoBGVisible: true
    property int currentPageIndex: 0
    property int draggingIndex
    property int draggingPage
    property int menuDummyItemIdx: -1
    property int srcPageIndex: 0
    property int dstPageIndex: 0
    property bool isImagePSingleImg: true
    property string imageEditBG:{ // image background for Customize state
        if( listType === AppHome_Enum.E_LIST_ALL_MENUS ||
                listType === AppHome_Enum.E_LIST_SETUP_MAIN){
            return isFullMode ? defineModel.home_bg_icon_edit_p : defineModel.home_bg_icon_edit_s_p
        }
        else if( listType === AppHome_Enum.E_LIST_MEDIA_GATE ){
            return defineModel.home_bg_icon_main_p
        }
    }
    property string imageP:{
        //return defineModel.home_bg_icon_p// : isFullMode ? defineModel.home_bg_icon_edit_p : defineModel.home_bg_icon_edit_s_p
        if( listType === AppHome_Enum.E_LIST_ALL_MENUS ||
                listType === AppHome_Enum.E_LIST_SETUP_MAIN){
            return !customizeMode? defineModel.home_bg_icon_p : isFullMode ? defineModel.home_bg_icon_edit_p : defineModel.home_bg_icon_edit_s_p
        }
        else if( listType === AppHome_Enum.E_LIST_MEDIA_GATE ){
            if(isFullMode){
                return defineModel.me_bg_m_p
            }else{
                return defineModel.me_bg_m_p_s
            }
        }
    }

    property string imageIconN:{ // image background for NORMAL state
        if( listType === AppHome_Enum.E_LIST_ALL_MENUS ||
                listType === AppHome_Enum.E_LIST_SETUP_MAIN){
            return !customizeMode? defineModel.home_bg_icon_n : isFullMode ? defineModel.home_bg_icon_edit_n : defineModel.home_bg_icon_edit_s_n
        }
        else if( listType === AppHome_Enum.E_LIST_MEDIA_GATE ){
            if(isFullMode){
                return defineModel.me_bg_m_n
            }else{
                return defineModel.me_bg_m_n_s
            }
        }
    }

    property string imageS: isFullMode ? "image://AppHomeScreen/media/me_bg_m_selected.png" : "image://AppHomeScreen/media/me_bg_m_selected_s.png"
    signal menuItemClicked(int _itemID, var _tonedown, var _isAVSelected)
    signal pageIndexChanged(int index)
    signal swapMenuItem(int dragItemIdx, int dropItemIdx)
    signal clickOutSide();
    signal activeDragAndDrop();

    MouseArea {
        anchors.fill: parent
        onClicked: {
            console.log("[3] Click on Media Gate area")
        }
    }

    ListModel{
        id: listModel
        Component.onCompleted: {
            constructMenuModel()
            menuList.isAready = true
            menuList.positionViewAtIndex(currentPageIndex, ListView.Beginning)
        }
    }

    ListModel{
        id: listModelDisplay
        Component.onCompleted: {
            constructMenuModelDisplay()
            menuList.isAready = true
            menuList.positionViewAtIndex(currentPageIndex, ListView.Beginning)
        }
    }

    ListView {
        id: menuList
        property bool isArrowVisible: true
        y: ConstantModel.MENU_BAR_Y
//        x: !customizeMode? 0 : (AppHomeModel.isFullMode && AppHomeModel.isWideScr? 51 : 50)
//        spacing: !customizeMode? 0 : -91
        width: /*!customizeMode? */(isFullMode && AppHomeModel.isWideScr  ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)/* : (AppHomeModel.isFullMode && AppHomeModel.isWideScr) ? DEVICE_WIDTH - 102 : ConstantModel.SCREEN_WIDTH - 100*/
        height: /*!customizeMode? */k_menuPageHeight /*: 417*/
        orientation: ListView.Horizontal
        flickDeceleration: 2000
        boundsBehavior: Flickable.StopAtBounds
        snapMode: ListView.SnapOneItem
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: 0
        cacheBuffer : menuList.width*(totalPages + 1) + 1
        displayMarginBeginning: menuList.width*(totalPages+1)
//        spacing: (customizeMode && !isFullMode && totalPages > 1) ? (-4) : 0 // Adjust spacing between grids to map background rectangle
        model: customizeMode? listModel : listModelDisplay
        interactive: totalPages > 1
        delegate:
            Item {
            id: gridDelegate
            visible: visible
            width: /*!customizeMode?*/ (isFullMode && AppHomeModel.isWideScr  ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH) /*: ((AppHomeModel.isFullMode && AppHomeModel.isWideScr) ? DEVICE_WIDTH - 102: ConstantModel.SCREEN_WIDTH - 100)*/
            height: k_menuPageHeight
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (root.customizeMode)
                    {
                        clickOutSide()
                    }
                }
            }

            Q_ThemeImage {
                id: custoBg
                themeSource: isFullMode && AppHomeModel.isWideScr ? defineModel.home_bg_horizontal : defineModel.home_bg_horizontal_c
                visible: custoBGVisible && /*index === 0 &&*/ customizeMode
                anchors.left: parent.left
                anchors.leftMargin: 91
                MouseArea {
                    anchors.fill: parent
                }
            }

            Q_ThemeImage {
                id: arrow_left
                anchors {
                    verticalCenter: custoBg.verticalCenter
                    left: parent.left
                    leftMargin: 26
                }
                themeSource: defineModel.home_bg_horizontal_arrow_l
                visible: customizeMode && ((currentPageIndex === 1 && index !== 2 && index !== 0) || currentPageIndex === 2) && menuList.isArrowVisible
            }
            Q_ThemeImage {
                id: arrow_right
                anchors {
                    verticalCenter: custoBg.verticalCenter
                    right: parent.right
                    rightMargin: 26
                }
                themeSource: defineModel.home_bg_horizontal_arrow_r
                visible: customizeMode && ((totalPages === 2 && currentPageIndex === 0) || (totalPages === 3 && ((currentPageIndex === 1 && index !== 0) || currentPageIndex == 0))) && menuList.isArrowVisible
            }

            QMenuPage{
                id: menuPage
                imgPath: prefixImg
                pageIndex: index
                pageModel: pageData
                width: k_menuPageWidth
                height: k_menuPageHeight
                parentView: menuList
                rootView: root
                cellWidth: k_itemWidth
                cellHeight: k_itemHeight
                customizeMode: root.customizeMode
                anchors.horizontalCenter: parent.horizontalCenter
                interactive: false
                onItemDropped: {
//                    console.log("dragItemID: " + dragItemIndex + "  drop  " + dropItemIndex)
                    if(dragItemIndex != dropItemIndex)
                    {
                        swapMenuItem(dragItemIndex, dropItemIndex)
                    }

                    if( menuDummyItemIdx != -1 ){
                        // copy the dragging item to the dummy item
                        listModel.get(root.dstPageIndex).pageData.get(menuDummyItemIdx).isdummy = false
                        listModel.get(root.dstPageIndex).pageData.set(menuDummyItemIdx, listModel.get(dropItemPage).pageData.get(dropItemIndex))
                        // remove drag item from source page
                        listModel.get(dropItemPage).pageData.remove(dropItemIndex)
                        menuDummyItemIdx = -1
                    }
                }
                onItemClicked: {
                    if( !customizeMode ){
                        root.menuItemClicked(_itemID, _tonedown, _isAVSelected)
                    }
                }
//                onItemPressAndHold: {
//                    activeDragAndDrop();
//                }

                onDraggingChanged: {
                    // prevent list interaction while dragging
                    menuList.interactive = !dragging
                }
                states: [
                    State {
                        name: "customize"
                        when: customizeMode
                        PropertyChanges {
                            target: menuPage
                            width: isFullMode && AppHomeModel.isWideScr ? k_itemWidth_custo*5 : k_itemWidth_custo_s*5
//                            height: 418 //209 * 2
                            cellWidth: isFullMode && AppHomeModel.isWideScr ? k_itemWidth_custo : k_itemWidth_custo_s
//                            cellHeight: 209
                        }
                    }
                ]
            }
            Timer{
                id: backPageTimer
                interval: 500
                running: false
                repeat: false
                onTriggered: nextPageRequested(menuPage.pageIndex, menuPage.pageIndex-1, draggingIndex)
            }
            DropArea{
                id: idBack
                anchors.right: custoBg.left
                width: 142
                height: menuPage.height
                visible: customizeMode && ((currentPageIndex === 1 && index !== 2 && index !== 0) || currentPageIndex === 2)

                onEntered: {
                    backPageTimer.restart()
                }
                onExited: {
                    backPageTimer.running = false
                }
            }
            Timer{
                id: nextPageTimer
                interval: 500
                running: false
                repeat: false
                onTriggered: nextPageRequested(menuPage.pageIndex, menuPage.pageIndex+1, draggingIndex)
            }
            DropArea{
                id: idNext
                anchors.left: custoBg.right
                width: 142
                height: menuPage.height
                visible: customizeMode && ((totalPages === 2 && currentPageIndex === 0) || (totalPages === 3 && ((currentPageIndex === 1 && index !== 0) || currentPageIndex == 0)))

                onEntered: {
                    nextPageTimer.restart()
                }
                onExited: {
                    nextPageTimer.running = false
                }
            }
        }

        property bool isAready : false

        onMovementStarted: menuList.isArrowVisible = false
        onMovementEnded: menuList.isArrowVisible = true

        Component.onCompleted: {
//            console.log("Listview Component.onCompleted")
        }
        onCurrentIndexChanged: {
//            console.log("onCurrentIndexChanged currentIndex: ",currentIndex, ", isAready: ", isAready)
            if(isAready == true){
                root.pageIndexChanged(currentIndex)
            }
        }
    }
    NumberAnimation { id: anim; target: menuList; property: "contentX"; duration: 500 }
    function nextPageRequested(srcPage,dstPage,itemIndex){
        var curPageIdx = menuList.currentIndex
        console.log("nextPageRequested, curPageIdx: ",curPageIdx, ", srcPage: ", srcPage, " - dstPage: ", dstPage)
        var nextPage =  curPageIdx + (dstPage-srcPage)
        if( nextPage < 0 || nextPage >= totalPages )
        {
            return
        }
        if( nextPage != curPageIdx ){
            if( menuDummyItemIdx != -1 ){
                listModel.get(srcPage).pageData.remove(menuDummyItemIdx)
                menuDummyItemIdx = -1
            }
            var pos = menuList.contentX;
            var destPos;
            menuList.positionViewAtIndex(nextPage, ListView.Beginning)
            destPos = menuList.contentX;
            anim.from = pos;
            anim.to = destPos;
            anim.running = true;
            if( nextPage < curPageIdx ){
                var lastDstPageIndex = listModel.get(dstPage).pageData.count-1
                listModel.get(srcPage).pageData.insert(0, listModel.get(dstPage).pageData.get(lastDstPageIndex))
                if( nextPage == draggingPage ){
//                    console.log("back to the source page, do not keep the dummy item")
                    listModel.get(dstPage).pageData.remove(lastDstPageIndex)
                    menuDummyItemIdx = -1
                }
                else{
                    listModel.get(dstPage).pageData.get(lastDstPageIndex).isdummy = true
                    menuDummyItemIdx = lastDstPageIndex
                }
            }
            else{
                listModel.get(srcPage).pageData.append(listModel.get(dstPage).pageData.get(0))
                if( nextPage == draggingPage ){
//                    console.log("back to the source page, do not keep the dummy item")
                    listModel.get(dstPage).pageData.remove(0)
                    menuDummyItemIdx = -1
                }
                else{
                    listModel.get(dstPage).pageData.get(0).isdummy = true
                    menuDummyItemIdx = 0
                }
            }
            root.srcPageIndex = srcPage
            root.dstPageIndex = dstPage
        }
    }
    function constructMenuModel(){
//        console.log("[3] call constructMenuModel")
        totalPages = 0
        listModel.clear()
        var listMenus = lstModel
        var i=0
        while( i < listMenus.length)
        {
            var list = [], itemIdx = 0
            while( itemIdx < nbrItemsPerPage && i < listMenus.length)
            {
                var item = listMenus[i]
                item["pos"] = i
                item["isdummy"] = false
//                if( item.visible ){
                    list.push(item)
                    itemIdx++
//                }
                i++
            }
            if( list.length > 0 ){
                listModel.append({"pageData" : list})
                totalPages++
            }
            console.log("nbrItemsPerPage: ",nbrItemsPerPage,", totalPage: ", totalPages)
        }
    }
    function constructMenuModelDisplay(){
//        console.log("[3] call constructMenuModel")
//        totalPages = 0
        listModelDisplay.clear()
        var listMenus = lstModel
        var i=0
        while( i < listMenus.length)
        {
            var list = [], itemIdx = 0
            while( itemIdx < nbrItemsPerPage && i < listMenus.length)
            {
                var item = listMenus[i]
                item["pos"] = i
                item["isdummy"] = false
                if( item.visible ){
                    list.push(item)
                    itemIdx++
                }
                i++
            }
            if( list.length > 0 ){
                listModelDisplay.append({"pageData" : list})
//                totalPages++
            }
//            console.log("nbrItemsPerPage: ",nbrItemsPerPage,", totalPage: ", totalPages)
        }
    }
    function updateItemTonedown(itemIds, itemCount, lstTarget, itemTonedown){
        if( lstTarget !== listType ){
            return;
        }
        for( var i=0;i<totalPages;i++ ){
            var page = listModelDisplay.get(i).pageData
            for(var j=0;j<page.count;j++){
                for(var k=0;k<itemCount;k++){
                    if( page.get(j).itemID === itemIds[k]  ){
                        page.get(j).tonedown = itemTonedown
                        break
                    }
                }
            }
        }
    }
    function updateSlectedState(itemIds, isSelected) {
        for( var i = 0; i < totalPages; i++ ){
            var page = listModelDisplay.get(i).pageData
            for(var j = 0; j < page.count; j++){
                if( page.get(j).itemID === itemIds  ){
                    page.get(j).isAVSelected = isSelected
                    break
                }
            }
        }
    }
}

