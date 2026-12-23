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
    y: 90
    width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT - 90
    property bool mouseAreaPressed:false
    property bool customizeMode: false
    readonly property int _DURATION_SCALE: 200
    readonly property int _DURATION_DRAG: 200
    readonly property real _SCALE_CUSTOMIZE: 0.75
    property bool hkPressd: false
    property bool ignoreBack: false
    property bool isPendingUpdate: false
    property bool _disableMeTouch: false
    Rectangle{
        color: "black"
        anchors.fill: parent
        z: -1
    }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            console.log("[3] Click out area of Media Gate")
        }
    }

    Item {
        id: animationParent
        anchors.fill: parent
        Q_ThemeImage {
            id: homeScreenBackGround
            y: 12//ConstantModel.MEDIA_GATE_BG_X
            anchors.left: parent.left
            anchors.leftMargin: 12
            mirror: false
            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 1896 : 1256
            height: 606
            themeSource: defineModel.home_main_bg_01/*!customizeMode? (AppHomeModel.isFullMode && AppHomeModel.isWideScr ? defineModel.me_bg_mediagate : defineModel.me_bg_mediagate_c)
                                  : (AppHomeModel.isFullMode && AppHomeModel.isWideScr ? defineModel.me_bg_mediagate_edit : defineModel.me_bg_mediagate_edit_c)*/
        }
//        Item {
//            id: titleItem
//            x: 12
//            y: 12 //90 + 12
//            height: 96
//            width: AppHomeModel.isFullMode  && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W: ConstantModel.MEDIA_GATE_GRID_1280_W
//            z: 200

//            QEnlargedHorizontalButton {
//                id: bnt_edit
//                x: 12
//                y: 9
//                anchors.left: parent.left
//                anchors.leftMargin: 12
//                width: 72 + txtWidth
//                btnWidth: 72 + txtWidth
//                btnHeight: 78
//                visible: !customizeMode
//                labelFont: "HKMC_FONT_R"
//                icons: ["", "", ""]
//                leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, defineModel.co_btn_bottom_l_n]
//                middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, defineModel.co_btn_bottom_m_n]
//                rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, defineModel.co_btn_bottom_r_n]

//                label: TranslationsModel.getDefineLocalize("STR_HOME_EDIT_MEDIA_GATE")
//                txtColor: AppHomeModel.dayLightSuffix == "#GUI_DAY" ? "#000000" : "#ffffff"
//                labelSize: ConstantModel.FONT_SIZE_39

//                mouseWidthLeftMultiple:      1.0
//                mouseWidthRightMultiple:     1.5
//                mouseHeightTopMultiple:     1.0
//                mouseHeightBottomMultiple:   1.0

//                onButtonRealeased: {
//                    console.debug("onPresesed button edit")
//                    customizeMode = true
//                    reqPageCustomize(true)
//                }
//            }

//            QText {
//                id: textMedia
//                x: 200
//                width: AppHomeModel.isFullMode  && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W - 400: ConstantModel.MEDIA_GATE_GRID_1280_W - 400
//                height: titleItem.height
//                text: customizeMode ? TranslationsModel.getDefineLocalize("STR_HOME_EDIT_DRAG_HELP") : TranslationsModel.getDefineLocalize("STR_HOME_MEDIA")
//                verticalAlignment: Text.AlignVCenter
//                horizontalAlignment: Text.AlignHCenter
//                font.pixelSize: 42
//                color: AppHomeModel.dayLightSuffix == "#GUI_DAY" ? "#000000" : "#ffffff"
//            }
//        }

        QHorizontalButton {
            id: bnt_close
            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y - 90
            anchors.left: parent.left
            anchors.leftMargin: 24 //12 + 12

            btnWidth: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W - 24 : ConstantModel.MEDIA_GATE_GRID_1280_W - 24
            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W - 24 : ConstantModel.MEDIA_GATE_GRID_1280_W - 24
            btnHeight: 78
            visible: !customizeMode
            labelFont: "HKMC_FONT_R"
            icons: ["", "", ""]
            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, defineModel.co_btn_bottom_l_n]
            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, defineModel.co_btn_bottom_m_n]
            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, defineModel.co_btn_bottom_r_n]

            label: TranslationsModel.getDefineLocalize("STR_HOME_POPUP_BUTTON_CLOSE") + AppHomeModel.textUpdate
            txtColor: HomeThemeHelper.normalTextColor
            labelSize: ConstantModel.FONT_SIZE_39
            onButtonRealeased: {
                _disableMeTouch = true
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MEDIA_GATE_CLOSE_CLICKED)
                ignoreBack = true
            }
        }

//        QHorizontalButton {
//            id: bnt_ok
//            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y - 90
//            anchors.left: parent.left
//            anchors.leftMargin: 24 //12 + 12
//            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
//            btnWidth: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
//            btnHeight: 78
//            visible: customizeMode
//            labelFont: "HKMC_FONT_R"
//            icons: ["", "", ""]
//            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, defineModel.co_btn_bottom_l_n]
//            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, defineModel.co_btn_bottom_m_n]
//            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, defineModel.co_btn_bottom_r_n]

//            label: TranslationsModel.STR_HOME_OK
//            txtColor: AppHomeModel.dayLightSuffix == "#GUI_DAY" ? "#000000" : "#ffffff"
//            labelSize: ConstantModel.FONT_SIZE_39
//            onButtonRealeased: {
//                if(customizeMode){
//                    AppHomeModel.copyMediaGateList(false)
//                    finishCustomization()
//                    customizeMode = false
//                    menuList.constructMenuModel()
//                    menuList.constructMenuModelDisplay()
//                }

//            }
//        }

//        QHorizontalButton {
//            id: bnt_cancel
//            y: ConstantModel.MEDIA_GATE_BNT_CLOSE_Y - 90
//            anchors.right: parent.right
//            anchors.rightMargin: 24 //12 + 12
//            width: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
//            btnWidth: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? 930 : 610
//            btnHeight: 78
//            enabled: true
//            visible: customizeMode
//            labelFont: "HKMC_FONT_R"
//            icons: ["", "", ""]
//            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, defineModel.co_btn_bottom_l_n]
//            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, defineModel.co_btn_bottom_m_n]
//            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, defineModel.co_btn_bottom_r_n]

//            label: TranslationsModel.STR_HOME_CANCEL
//            txtColor: AppHomeModel.dayLightSuffix == "#GUI_DAY" ? "#000000" : "#ffffff"
//            labelSize: ConstantModel.FONT_SIZE_39
//            onButtonRealeased: {
//                if(customizeMode){
//                    AppHomeModel.copyMediaGateList(true)
//                    menuList.constructMenuModel()
//                    reqPageCustomize(false)
//                }
//            }
//        }

        QCustomizedMenuList{
            id: menuList
            listPosY: 12//110
            prefixImg: defineModel.prefixImg99
            listType: AppHome_Enum.E_LIST_MEDIA_GATE
            customizeMode: root.customizeMode
            lstModel: AppHomeModel.listSubmenuMedia
            k_itemWidth: AppHomeModel.isFullMode && AppHomeModel.isWideScr ? ConstantModel.MEDIA_GATE_GRID_1920_W/5: ConstantModel.MEDIA_GATE_GRID_1280_W/5
            k_itemHeight: 237//ConstantModel.MEDIA_GATE_ITEM_W
            k_itemWidth_custo: k_itemWidth
            k_itemWidth_custo_s: k_itemWidth
            k_itemHeight_custo: k_itemHeight
            custoBGVisible: false
            z: 50
            currentPageIndex: AppHomeModel.currentMenuMediaGatePageIdx
            onPageIndexChanged: {
                AppHomeModel.currentMenuMediaGatePageIdx = index
            }
            onMenuItemClicked: {
                console.log("[3] FPT debug: media list itemID click = " + _itemID,", tonedown: " ,_tonedown)
                if(_tonedown === false)
                {
                    isPendingUpdate = true
                    _disableMeTouch = true
                    AppHomeModel.isFromMediaGate = true
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_SUBMENU_MEDIA_ITEMCLICKED, _itemID)
                }
            }
            onSwapMenuItem: {
                AppHomeModel.editAllMenus(4, dragItemIdx, dropItemIdx) // 4 is the enum for All Menu list, refer to AppHome_Enum::E_LIST_MEDIA_GATE
            }
//            onActiveDragAndDrop: {
//                reqPageCustomize(true)
//            }
        }

        MouseArea {
            anchors.fill: parent
            visible: _disableMeTouch
            onClicked: {
                console.log("[3] disable Touch when Media Gate is closing")
            }
        }
    }
//    Row{
//        id: indicatorGroup
//        anchors.horizontalCenter: parent.horizontalCenter
//        y: 601
//        width: menuList.totalPages <= 2 ? 150 : 226
//        spacing: 2
//        Repeater {
//            model: menuList.totalPages
//            Q_ThemeImage {
//                visible: menuList.totalPages > 1
//                themeSource:{
//                    var imgSelected = defineModel.home_ic_indicator_s
//                    var imgNormal = defineModel.home_ic_indicator_n
//                    return (index === AppHomeModel.currentMenuMediaGatePageIdx ? imgSelected : imgNormal)
//                }
//            }
//        }
//    }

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

    Connections {
        target: AppHomeModel
        onMenuListUpdated: {
            menuList.updateItemTonedown(itemIds, itemCount, lstTarget, itemToneDown)
        }
        onMenuMGSelectedItemChanged: {
            if(!isPendingUpdate)
            {
                menuList.updateSlectedState(itemIds, isSelected)
            }
            else
            {
                console.log("[3] Pending update selected state")
            }
        }
        onIsFullModeChanged:{
            menuList.constructMenuModel()
            menuList.constructMenuModelDisplay()
        }
        onSwitchToOtherApp: {
            _disableMeTouch = false
        }

        onEnableMouseMG: {
            _disableMeTouch = false
            if (isPendingUpdate)
            {
                console.log("No transition made. reset isPendingUpdate.")
                isPendingUpdate = false
            }

        }

        onRequestUpdateMediaGate: {
            menuList.constructMenuModel()
            menuList.constructMenuModelDisplay()
        }
        onRequestCancelMediaGateChanged:{
            console.log("[3] onRequestCancelMediaGateChanged ")
            if(customizeMode){
                console.log("[3]MediaGet is cancel")
//                AppHomeModel.copyMediaGateList(true)
                menuList.constructMenuModel()
                menuList.constructMenuModelDisplay()
                reqPageCustomize(false)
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

    Component.onCompleted: {
        console.log("[3] Media Gate complete")
        _disableMeTouch = false
        AppHomeModel.screenNotSupportSS = false
        AppHomeModel.isCustomizeModeMediaGet = false
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TOUCH_CANCEL)
    }

    Component.onDestruction: {
        if(customizeMode){
            console.log("[3]MediaGetSync Sync")
//            AppHomeModel.copyMediaGateList(true)
        }
    }
}
