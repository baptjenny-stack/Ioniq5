import QtQuick 2.3
import QtGraphicalEffects 1.0
import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"

import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    anchors.leftMargin: (AppHomeModel.usingRHD) ? (640): (0)
    y: 0
    width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT
    property bool mouseAreaPressed:false
    property bool customizeMode: false
    readonly property int _DURATION_SCALE: 200
    readonly property int _DURATION_DRAG: 200
    readonly property real _SCALE_CUSTOMIZE: 0.75
    property bool hkPressd: false
    property bool ignoreBack: false
    isEnable: !AppHomeModel.sysPopupShowing

    Rectangle{
        color: "black"
        anchors.fill: parent
        z: -1
    }

//    QMainScreenAnimation {
//        id: right_left_animation
//        positionTarget: contentArea
//        opacityTarget: contentArea
//    }

//    Item {
//        id: contentArea
//        anchors.fill: parent

        Q_ThemeImage {
            id: homeScreenBackGround
            y: ConstantModel.MEDIA_GATE_BG_X
            anchors.left: parent.left
            anchors.leftMargin: 12
            mirror: false
            themeSource: !customizeMode? (AppHomeModel.isFullMode && AppHomeModel.isWideScr ? defineModel.me_bg_mediagate : defineModel.me_bg_mediagate_c)
                                  : (AppHomeModel.isFullMode && AppHomeModel.isWideScr ? defineModel.me_bg_mediagate_edit : defineModel.me_bg_mediagate_edit_c)
        }
        Item {
            id: titleItem
            x: 12
            y: 102 //90 + 12
            height: 96
            width: AppHomeModel.isFullMode  && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W: ConstantModel.MEDIA_GATE_GRID_1280_W
            QHMI_ToggleButton{
                id: bnt_edit
                x: 12
                y: 9
                anchors.left: parent.left
                anchors.leftMargin: 12
                width: 72 + widthText
                height: 78 //96 - 18
                label: TranslationsModel.getDefineLocalize("STR_HOME_REARRANGE_ICONS") + AppHomeModel.textUpdate
                visible: !customizeMode
                onBtnRelease: {
                    console.debug("onPresesed button edit")
                    customizeMode = true
                    reqPageCustomize(true)
                }
            }
            QText {
                id: textMedia
                x: 200
                width: AppHomeModel.isFullMode  && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W - 400: ConstantModel.MEDIA_GATE_GRID_1280_W - 400
                height: titleItem.height
                text: customizeMode ? TranslationsModel.getDefineLocalize("STR_HOME_EDIT_DRAG_HELP") + AppHomeModel.textUpdate : TranslationsModel.getDefineLocalize("STR_HOME_MEDIA") + AppHomeModel.textUpdate
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 42
                color: defineModel.TextColorNormal;
            }
        }

        QHMI_ToggleButton{
            id: bnt_close
            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y
            anchors.left: parent.left
            anchors.leftMargin: 24 //12 + 12
            visible: !customizeMode
            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W - 24 : ConstantModel.MEDIA_GATE_GRID_1280_W - 24
            height: 78
            label: TranslationsModel.getDefineLocalize("STR_HOME_POPUP_BUTTON_CLOSE") + AppHomeModel.textUpdate
            onBtnRelease: {
                console.debug("onPresesed button close")
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MEDIA_GATE_CLOSE_CLICKED)
                ignoreBack = true
            }
        }
        QHMI_ToggleButton{
            id: bnt_ok
            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y
            label: TranslationsModel.STR_HOME_OK
            visible: customizeMode
            anchors.left: parent.left
            anchors.leftMargin: 24 //12 + 12
            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
            height: 78
            onBtnRelease:{
                if(customizeMode){
//                    AppHomeModel.copyMediaGateList(false)
                    finishCustomization()
                    customizeMode = false
                    menuList.constructMenuModel()
                }
            }
        }
        QHMI_ToggleButton{
            id: bnt_cancel
            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y
            label: TranslationsModel.STR_HOME_CANCEL
            visible: customizeMode
            anchors.right: parent.right
            anchors.rightMargin: 24 //12 + 12
            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
            height: 78
            onBtnRelease:{
                if(customizeMode){
                    AppHomeModel.copyMediaGateList(true)
                    customizeMode = false
                    menuList.constructMenuModel()
                }
            }
        }
        QCustomizedMenuList{
            id: menuList
            listPosY: 198
            prefixImg: ""
            listType: AppHome_Enum.E_LIST_MEDIA_GATE
            customizeMode: root.customizeMode
            lstModel: AppHomeModel.listSubmenuMedia
            k_itemWidth: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W/6: ConstantModel.MEDIA_GATE_GRID_1280_W/4
            k_itemHeight: ConstantModel.MEDIA_GATE_ITEM_W
            k_itemWidth_custo: k_itemWidth
            k_itemWidth_custo_s: k_itemWidth
            k_itemHeight_custo: k_itemHeight
            custoBGVisible: false
            currentPageIndex: AppHomeModel.currentMenuMediaGatePageIdx
            onPageIndexChanged: {
                AppHomeModel.currentMenuMediaGatePageIdx = index
            }
            onMenuItemClicked: {
                console.log("[3] FPT debug: media list itemID click = " + _itemID,", tonedown: " ,_tonedown)
                if( _tonedown === false )
                {
                    AppHomeModel.isFromMediaGate = true
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_SUBMENU_MEDIA_ITEMCLICKED, _itemID)
                }
            }
            onSwapMenuItem: {
                AppHomeModel.editAllMenus(4, dragItemIdx, dropItemIdx) // 4 is the enum for All Menu list, refer to AppHome_Enum::E_LIST_MEDIA_GATE
            }
        }
        Row{
            id: indicatorGroup
            anchors.horizontalCenter: parent.horizontalCenter
            y: 601
            width: (menuList.totalPages - 1) * 85 + 12
            spacing: 10
            Repeater {
                model: menuList.totalPages
                Q_ThemeImage {
                    visible: menuList.totalPages > 1
                    themeSource:{
                        var imgSelected = defineModel.home_ic_indicator_w_s
                        var imgNormal = defineModel.home_ic_indicator_w_n
                        return (index === AppHomeModel.currentMenuMediaGatePageIdx ? imgSelected : imgNormal)
                    }
                }
            }
//        }
    }

    states: [
        State {
            name: "normal"
            PropertyChanges {
                target: root
                customizeMode: false
            }
        },
        State {
            name: "customize"
            PropertyChanges {
                target: root
                customizeMode: true
            }
        }
    ]
    Component.onCompleted: {
//        right_left_animation.startAnimation()
//        AppHomeModel.isOnScrShowing = true // Media Gate is popup, we should dim Status Bar buttoms
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN, label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true, isEnabled: true}]})
    }
//    Component.onDestroyed: {
//        AppHomeModel.isOnScrShowing = false
//    }

    Connections {
        target: AppHomeModel
        onMenuListUpdated: {
            menuList.updateItemTonedown(itemIds, itemCount, lstTarget, itemToneDown)
        }
//        onButtonBackClicked:{
//            if(ignoreBack) {
//            } else {

//                console.log("onBackButtonClicked, customizeMode: ", customizeMode)
//                if(customizeMode){
//                    AppHomeModel.copyMediaGateList(true)
//                    finishCustomization()
//                    menuList.constructMenuModel()
//                }
//                else{
//                    // reset page index to 0 when back
//                    AppHomeModel.currentMenuMediaGatePageIdx = 0
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MEDIA_GATE_CLOSE_CLICKED);
//                    ignoreBack = true
//                }
//            }
//        }
        onIsFullModeChanged:{
            menuList.constructMenuModel()
        }
        onSwitchToOtherApp: {
            if(customizeMode){
                finishCustomization()
            }
        }
    }
    NumberAnimation { id: anim; target: menuList; property: "contentX"; duration: 1000 }
    function finishCustomization(){
        root.state = "normal"
    }
    function reqPageCustomize(_customize){
        if(_customize){
            AppHomeModel.menuCustoState = true
            root.state = "customize"
        }
        else{
            AppHomeModel.menuCustoState = false
            console.log("normal", _customize)
            root.state = "normal"
        }
    }
}
