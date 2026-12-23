import QtQuick 2.3
import QtGraphicalEffects 1.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"

QRootScreen {
    property bool mouseAreaPressed:false
    readonly property int _DURATION_SCALE: 200
    readonly property int _DURATION_DRAG: 200
    readonly property real _SCALE_CUSTOMIZE: 0.75
    property bool hkPressd: false
    property bool isPendingConstructModel: false
    property var optMenuModelData: [
        {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " +TranslationsModel.STR_HOME_SCREEN, isItemSelect: false, isEnabled: true}
    ]
    property bool  isLoadedMenuDone: false
    id: root
    isEnable: !AppHomeModel.sysPopupShowing
    anchors.leftMargin: (AppHomeModel.usingRHD) ? (640): (0)
    width: AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT
    onStateChanged: right_left_animation.startAnimation()

    Rectangle{
        color: "black"
        anchors.fill: parent
        z: -1
        visible: AppHomeModel.dayLightSuffix != "#GUI_DAY"
    }
    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
//        visible: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    }

    MouseArea {
        property bool _isClickOutSide: false
        property real posDownX: 0
        property real posUpX: 0
        property real posDownY: 0
        property real posUpY: 0

        width: parent.width
        height: 630
        y: 90
        onPressed: {
            posDownX = mouse.x
            posDownY = mouse.y
            posUpX = mouse.x
            posUpY = mouse.y
            _isClickOutSide = true
        }
        onPositionChanged: {
            posUpX = mouse.x
            posUpY = mouse.y
        }
        onCanceled: {
            _isClickOutSide = false
        }

        onReleased: {
            var deltaX = Math.abs(posUpX - posDownX)
            var deltaY = Math.abs(posUpY - posDownY)
            if(_isClickOutSide && (deltaX < 20 && deltaY < 20))
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                if(AppHomeModel.isCallFromSetup)
                {
                    AppHomeEngine.backToSetupApp()
                }
                else
                {
                    if(isLoadedMenuDone) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_HOME_ADVANCED_SCREEN);
                    }
                }
            }
        }
    }

    QMenuBarSubmenu{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_TITLE_EDIT_MENUS
        displayOffEnale: false
        defaultEnale: true
        fullModeForTopBar: false
        onButtonDefaultClicked: {
            console.log("[3] Default Button Click")
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_HOME_RESET_MENU)
//            AppHomeModel.defaultEditHomeicon(AppHome_Enum.E_LIST_ALL_MENUS)
//            menuList.isReady = false
//            menuList.requestResetRerrange()
//            menuList.updateHistoryPageReset()
        }
    }

    Connections {
        target: AppHomeModel
        onSetDefaultHomeMenuChanged: {
            menuList.requestResetRerrange()
        }
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }

    Item {
        id: contentArea
        anchors.fill: parent

        property bool isAnimating: false

        onOpacityChanged: {
            console.log("[NTH] onOpacityChanged: ", opacity)
            if (opacity < 1 && contentArea.isAnimating == false)
            {
                if (contentArea.isAnimating == false)
                {
                    console.log("[NTH] isAnimating true")
                    contentArea.isAnimating = true
                }
            }
            else
            {
                if (contentArea.isAnimating)
                {
                    console.log("[NTH] isAnimating false")
                    contentArea.isAnimating = false
                }
            }
        }

        QCustomizedMenuListAllowEmpty{
            id: menuList
            listType: AppHome_Enum.E_LIST_ALL_MENUS
            prefixImg: defineModel.prefixImg99
            customizeMode: true
            isFullMode: true //always is true for Advanced mode
            lstModel: AppHomeModel.listHomePage
            currentPageIndex: (AppHomeModel.currentHomeAdvancedPageIdx - 1)
            listPosY: ConstantModel.SETUP_PAGE_Y
            maxNumPages: (AppHomeModel.isWideScr) ? 2 : 3
            isAllMenuScreen: true
            onPageIndexChanged: {
                AppHomeModel.currentHomeAdvancedPageIdx = (index + 1)
            }

            onSwapMenuItem: {
                AppHomeModel.editAllMenus(1, dragItemIdx, dropItemIdx) // 1 is the enum for All Menu list, refer to AppHome_Enum::E_LIST_ALL_MENUS
            }
            onUpdateMenuItem: {
                AppHomeModel.updateAllMenus(1, dragItemPage, dragItemIndex, dropItemPage, dropItemIndex)
            }

            onClickOutSide: {
                if(AppHomeModel.isCallFromSetup)
                {
                    AppHomeEngine.backToSetupApp()
                }
                else
                {
                    if(isLoadedMenuDone) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_HOME_ADVANCED_SCREEN);
                    }
                }
            }

            onActiveDragAndDrop: {
                root.state = "customize"
            }
        }
        Row{
            id: indicatorGroup
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
//            anchors.topMargin: -20
            width: ((menuList.totalPagesDisplay - 1) * 9) + (menuList.totalPagesDisplay * 39)
            height: 26
            spacing: 9
            visible: menuList.totalPagesDisplay > 1
            Repeater {
                model: menuList.totalPagesDisplay
                Q_ThemeImage {
                    themeSource:{
                        var imgSelected = defineModel.home_ic_indicator_w_s
                        var imgNormal = defineModel.home_ic_indicator_w_n
                        return (index === (AppHomeModel.currentHomeAdvancedPageIdx -1) ? imgSelected : imgNormal)
                    }
                }
            }
        }
        QText{
            id: customizeHeader
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 217
            font.pixelSize: 33
            color: HomeThemeHelper.normalTextColor
            text: TranslationsModel.STR_HOME_EDIT_DRAG_HELP_ADV
        }
    }

    Connections {
        target: AppHomeModel
        onMenuListUpdated: {
            menuList.updateItemTonedown(itemIds, itemCount, lstTarget, itemToneDown)
        }

        onRequestUpdateAllMenu: {
            if (AllMenuPage1.allMenuScreenOwner)
            {
                menuList.constructMenuModel()
            }
            else
            {
                console.log("[3] Not allmenu owner -> ignore.")
            }
        }

        onIsAtOtherAppChanged: {
            if (!AppHomeModel.isAtOtherApp && isPendingConstructModel)
            {
                if (root.visible)
                {
                    console.log("[3] isPendingConstructModel = true. start construct list")
                    isPendingConstructModel = false;
                    if (AllMenuPage1.allMenuScreenOwner)
                    {
                        menuList.constructMenuModel()
                    }
                    else
                    {
                        console.log("[3] Not allmenu owner -> ignore.")
                    }
                }
                else
                {
                    console.log("[3] isPendingConstructModel = true. But visible false ")
                }
            }
        }
    }

    Timer {
        interval: 100
        repeat: false
        running: true
        onTriggered: isLoadedMenuDone = true
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }
        AppHomeModel.listOptMenu = Qt.binding(function(){return optMenuModelData})
    }
}
