import QtQuick                          2.0
import QtQuick                          2.4
import HMIEVENTS                        1.0
import AppHome_Enum                     1.0
import APPENUMS                         1.0
import "../component/MyMenuComponent"
import "../component/common"

QRootScreen {
    id: optionMenuListID
    height: ConstantModel.SCREEN_HEIGHT
    x: 0
    y: 0
    property bool isHKUpLongPress: false
    property bool isHKDownLongPress: false
    property bool awMenuShowView: AppHomeModel.awMenuShow
    property bool popupSXM: AppHomeModel.popupSXM
    property int  optMenuListViewHeight: AppHomeModel.entryDataSubmenu ? optMenuListView.height : 0
    property int _GROUP_FOCUSING: 0
    readonly property int animDuration: 10
    readonly property int _GROUP_OPEN_AW_MENU: 1
    readonly property int _GROUP_OPEN_DS_MENU: 2
    readonly property int delegateHeight: 104
    property bool state: true
    property bool _isAdvancedMode: AppHomeModel.isAdvancedMode
    property bool _isSSShowing: AppHomeModel.isWideScr && !AppHomeModel.screenNotSupportSS && !AppHomeModel.isFullMode && (AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_SETUP
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_INFOMATION
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_HOME_SCREEN
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVER_TALK
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVING_INFO)

    function animationUp(){
        if(animator.running){
            AppHomeEngine.notifyMenuBtnSelected(false)
            return
        }
        animatorOptMenu.from = 1
        animatorScrbar.from = 1
        animatorOptMenu.to = 0
        animatorScrbar.to = 0
        animator.running = true
        AppHomeEngine.notifyMenuBtnSelected(false)
    }

    Item {
        id: group
//        width:  AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDE_WIDTH :
//                                           ((AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_MAIN_HOME_SCREEN
//                                            || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS
//                                            || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH)
        width: _isSSShowing? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH
        height: ConstantModel.SCREEN_HEIGHT

        clip:   true
        focus:  true
        MouseArea {
            id: outside
            width: parent.width//AppHomeModel.isWideScr && AppHomeModel.isFullMode? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
            height: ConstantModel.SCREEN_HEIGHT - 90
            anchors{
                left: parent.left
                top: parent.top
                topMargin: 90
            }
            propagateComposedEvents: true
            onPressed: {
                AppHomeModel.optMenuAnimation = false
                mouse.accepted = false
//                turnOffTimer.stop()
            }
            onCanceled: turnOffTimer.restart()
            onClicked: {
                AppHomeModel.optMenuAnimation = false //quitOptMenu()
                mouse.accepted = false
            }
            z: 0
        }
        Q_ThemeImage {
            id: optMenuArea
            width: AppHomeModel.isWideScr? ConstantModel.MENU_LIST_WIDTH : ConstantModel.MENU_LIST_WIDTH_8
            height: optMenuListView.height
            y: ConstantModel.MENU_LIST_Y; //hide this first
            clip: true
            state: "hide"
            Behavior on x {
                SequentialAnimation{
                    NumberAnimation {duration: animDuration}
                    onRunningChanged: {
                        if(!running  && optMenuArea.state == "hide"){
                            var OSD_ID = 13; //this is popup onscr ID, refer to  AppHome_ScreenDefs.h
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP,OSD_ID);
                        } else if (!running  && optMenuArea.state == "show")
                            turnOffTimer.restart()
                    }
                }
            }
            states: [
                State { name: "show";
                    PropertyChanges { target: optionMenuListID; width: (!AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH)}
                },
                State { name: "hide"; PropertyChanges { target: optMenuArea; x: (!AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDTH : ConstantModel.SCREEN_WIDE_WIDTH)} }
            ]
            onStateChanged: {
                if(state ==="hide"){
                    AppHomeModel.optMenuShow = false
                }else if(state === "show"){
                    AppHomeModel.optMenuShow  = true
                }
            }
        }
        ListModel{
            id: lmd
            Component.onCompleted: {
                creatModel(AppHomeModel.listOptMenu)
            }
        }
        Item {
            id: listItem
            x: ConstantModel.MENU_LIST_X
            y: 90
            width: AppHomeModel.isWideScr? ConstantModel.MENU_LIST_WIDTH : ConstantModel.MENU_LIST_WIDTH_8
            height: optMenuListView.contentHeight <= 630 ? (optMenuListView.count*ConstantModel.MENU_LIST_HEIGHT + 4) : 630
            clip: true
            ListView {
                id: optMenuListView
                boundsBehavior: ListView.StopAtBounds
                width: AppHomeModel.isWideScr? ConstantModel.MENU_LIST_WIDTH : ConstantModel.MENU_LIST_WIDTH_8
                height: parent.height
//                height: 630 < optMenuListView.count*ConstantModel.MENU_LIST_HEIGHT ? 630 : optMenuListView.count*ConstantModel.MENU_LIST_HEIGHT
                model: lmd
                opacity: 0
                property int groupID: _GROUP_OPEN_AW_MENU
                delegate:
                    QItemMenu{
                    id: txt
                    width: optMenuListView.width
                    height:  visible ? (isOneElement ? 112 : (isTopElement || isBotElement) ? 110 : ConstantModel.MENU_LIST_HEIGHT) : 0
                    labelItem: label
                    enable: isEnabled
                    itemSelect: isItemSelect
                    visible: typeof(isVisible) == 'undefined'? true : isVisible
                    otherCheckBox: typeof(isOtherCheckbox) == 'undefined'? false : (isItemSelect && isOtherCheckbox)
                    isChecked: typeof(_data) == 'undefined'? false: _data
                    isTopElement: (index === 0) ? true : false
                    isBotElement: (index === (lmd.count - 1)) ? true : false
                    isOneElement: lmd.count == 1
                    //                isFocused: index == optMenuListView.currentIndex
                    onPressed: {
                            turnOffTimer.stop()
                    }
                    onCancel: {
                        if(!turnOffTimer.running) return turnOffTimer.start()
                    }

                    onReleasedTimer: {
                        turnOffTimer.start()
                    }

                    onReleased: {
                        if(AppHomeModel.optMenuShow){
                            turnOffTimer.restart()
                        }
                        optMenuListView.focus = false
                        console.log("onReleased")
                        console.log(AppHomeModel.currentScreen)

                        switch(indexOptItem){
                        case AppHome_Enum.E_OPT_DISPLAY_OFF:
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_CLICK_DISP_OFF)
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            AppHomeModel.optMenuAnimation = false
                            return
                        case AppHome_Enum.E_OPT_MANUAL:
                            if(AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED){
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_SCREEN_MANUAL)
                                return
                            }else{
                                break
                            }
                        default:
                            break
                        }

                        switch(AppHomeModel.currentScreen){
                        case HMIEVENTS.EVT_GOTO_MAIN_HOME_SCREEN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED:
                            AppHomeModel.editHomeWidgetPos = 0
                            if(AppHomeModel.currentHomeAdvancedPageIdx === 0)
                            {
                                AppHomeModel.fromPage0 = true
                            }
                            else
                            {
                                AppHomeModel.fromPage0 = false
                            }

//                            AppHomeModel.isCallFromSetup = false
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_EDIT_HOME_WIDGET:
                                console.log("[3] Edit Widgets")
                                AppHomeModel.isAdvancedMode ? QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED)
                                                            :QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_EDIT_HOME_MENU:
                                console.log("[3] Edit Menu")
                                if(_isAdvancedMode) {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED)
//                                    quitOptMenu()
                                }
                                else{
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS)
                                }
                                break
                            case AppHome_Enum.E_OPT_EDIT_HOME_LAYOUT:
                                console.log("[3] Home Type")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            //Anhnx2
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_SCREEN_MANUAL)
                                break;
                            default:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            }
                            break;

                        case HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_REARRANGE_ICON:
                                console.log("[3] Rearrange Icons")
//                                AppHomeModel.currentMenuPageIdx = 0;
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeModel.RearrangeIcon()
                                quitOptMenu()
                                break
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_ALL_MENU_MANUAL)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break
                            }
                            break;

                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_SETUP:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_SEARCH_FOR_SETTINGS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.request_searchForSettings()
                                break;
                            case AppHome_Enum.E_OPT_REARRANGE_ICON:
                                console.log("[3] Rearrange Icons")
//                                AppHomeModel.currentMenuPageIdx = 0;
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeModel.RearrangeIcon()
                                quitOptMenu()
                                break
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_SETUP_MANUAL)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_DRIVING_INFO:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_REARRANGE_ICON:
                                console.log("[3] Rearrange Icons")
//                                AppHomeModel.currentMenuPageIdx = 0;
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeModel.RearrangeIcon()
                                quitOptMenu()
                                break
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_DRIVING_INFO_MANUAL)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break
                            }
                            break;

                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS:
                        case HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED:
                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT:
                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS:
                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_EDIT_HOME_WIDGET:
                                console.log("[3] Edit Widgets")
                                _isAdvancedMode ? QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED)
                                                : QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_EDIT_HOME_MENU:
                                console.log("[3] Edit Menu")
                                if(_isAdvancedMode) {
                                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED)
                                }
                                else {
                                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS)
                                }
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_EDIT_HOME_LAYOUT:
                                console.log("[3] Home Type")
                                QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            default:
                                break
                            }
                            break;

                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_MEDIA:
                        case HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_INFOMATION:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_INFORMATION_MANUAL)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }
                            break
                        case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_SCHEDULING_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYINFO_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_HEV_FUEL_ECONOMY_MAIN:
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_CLICK_DISP_OFF)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_HOME_SETTING_WIDGET:
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_OPEN_AW_OPION_MENU)
                            break;
                        case HMIEVENTS.EVT_GOTO_SCREEN_DATA_SERVICE:
                            if(index == 0){
                                console.log("[3] QML Option Menu: handle HMIEVENTS.EVT_OPEN_SXM_SUBCRIPTION")
                                AppHomeModel.updateSXMSubscriptionInfor()
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_OPEN_SXM_SUBCRIPTION)
                            } else {
                                console.log("[3] QML Option Menu: handle HMIEVENTS.EVT_OPEN_AW_OPION_MENU")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_OPEN_AW_OPION_MENU)
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_HOME_CUSTOMIZE_WIDE:
                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_N_MODE_EDIT_TYPE:
                                console.log("[3] Edit Menu")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_EDIT_TYPE)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_EDIT_WIDGETS:
                                console.log("[3] Home Type")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_PERFORMANCE:
                                console.log("[3] Home Type")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_TUTORIAL:
                                console.log("[3] Home Type")
                                AppNModeModel.leftListID = 0
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_TUTORIAL)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_N_MODE_MANUAL)
                                break;
                            case AppHome_Enum.E_OPT_SPLIT_SCREEN:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)

                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            default:
                                break
                            }
                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_CUSTOMODE:
                            // need to check Powertrain or Chassis Screen before generate the actions
                            // default: Powertrain screen
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_N_MODE_CUSTOM_RESET:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_CUSTOM_MODE)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }

                            break;
                        case HMIEVENTS.EVT_GOTO_N_MODE_PERFORMMANCE_TIMER:
                            // need to check Lap Screen or Acceleration Screen before generate the actions
                            // default : Lap screen
                            if (AppNModeModel.itemPerFormanceFocused == 0) {
                                if(AppHomeModel.isWideScr){
                                    if(index == 0)
                                    {
                                        // to do something when List setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        if(AppHomeModel.listOptMenu[0].dataEvent !== undefined){
                                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE_DEPTH,AppHomeModel.listOptMenu[0].dataEvent)
                                        }
                                    }
                                    else{
                                        AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                        AppHomeModel.optMenuAnimation = false
                                    }
                                }else{
                                    if(index == 0)
                                    {
                                        // to do something when List setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        if(AppHomeModel.listOptMenu[0].dataEvent !== undefined){
                                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE_DEPTH,AppHomeModel.listOptMenu[0].dataEvent)
                                        }
                                    }
                                }
                            }
                            else {
                                if(AppHomeModel.isWideScr){
                                    if(index == 0)
                                    {
                                        // to do something when Lap timer setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        QML_Handler.qmlSendEvtKey(AppHomeModel.listOptMenu[0].keyEvent)
                                        AppHomeModel.optMenuAnimation = false
                                    }else if(index == 1)
                                    {
                                        // to do something when List setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        if(AppHomeModel.listOptMenu[1].dataEvent !== undefined){
                                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE_DEPTH,AppHomeModel.listOptMenu[1].dataEvent)
                                        }
                                    }
                                    else{
                                        AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                        AppHomeModel.optMenuAnimation = false
                                    }
                                }else{
                                    if(index == 0)
                                    {
                                        // to do something when Lap timer setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        QML_Handler.qmlSendEvtKey(AppHomeModel.listOptMenu[0].keyEvent)
                                        AppHomeModel.optMenuAnimation = false
                                    }else if(index == 1)
                                    {
                                        // to do something when List setting button is clicked at Lap screen
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        if(AppHomeModel.listOptMenu[1].dataEvent !== undefined){
                                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE_DEPTH,AppHomeModel.listOptMenu[1].dataEvent)
                                        }
                                    }
                                }

                            }

                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_GFORCE:
                            if(AppHomeModel.isWideScr){
                                if(index == 0)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_GFORCE)

                                }else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                    AppHomeModel.optMenuAnimation = false
                                }
                            }else{
                                if(index == 0)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_GFORCE)

                                }else{

                                }
                            }

                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_TURBO:
                            if(index == 0)
                            {
                                // to do something when Vehicle speed checkbox is ckecked at Turbo screen
                                console.log("Change showVehicleSpeedTurbo")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppNModeModel.isShowVehicleSpeed = !AppNModeModel.isShowVehicleSpeed
                            }else if(index == 1)
                            {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_TURBO)
                            }
                            else{
                                if(AppHomeModel.isWideScr){
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                    AppHomeModel.optMenuAnimation = false
                                }
                            }

                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_TORQUE:
                            if(index == 0)
                            {
                                // to do something when Vehicle speed checkbox is ckecked at Torque screen
                                console.log("checked")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppNModeModel.isShowVehicleSpeed = !AppNModeModel.isShowVehicleSpeed

                            }else if(index == 1)
                            {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_TORQUE)
                            }
                            else{
                                if(AppHomeModel.isWideScr){
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                    AppHomeModel.optMenuAnimation = false
                                }
                            }

                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_POWER:
                            if(index == 0){
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_POWER_UNIT_DEPTH,AppHome_Enum.TYPE_MODEL_POWER_UNIT)
                            }else if(index == 1)
                            {
                                console.log("checked")
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppNModeModel.isShowVehicleSpeed = !AppNModeModel.isShowVehicleSpeed

                            }else if(index == 2)
                            {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_POWER)
                            }
                            else{
                                if(AppHomeModel.isWideScr){
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                                    AppHomeModel.optMenuAnimation = false
                                }
                            }

                            break;
                        case HMIEVENTS.EVT_GOTO_N_MODE_GAUGES:
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_N_MODE_OIL_TEMP_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_COOLANT_TEMP_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_SPEED_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_POWER_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_TORQUE_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_TURBO_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_GFORCE_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_DUAL_GAUGES_RESET:
                            case AppHome_Enum.E_OPT_N_MODE_RESET_GAUGE_HISTORY:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_RESET_GAUGE_HISTORY)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_POWER_UNIT_SETTINGS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_POWER_UNIT_DEPTH,AppHome_Enum.TYPE_MODEL_POWER_UNIT)
                                break
                            case AppHome_Enum.E_OPT_N_MODE_SELECT_GAUGES:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_N_MODE_SELECT_GAUGES)
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }

                            break;

                        case HMIEVENTS.EVT_GOTO_N_MODE_PERFORMANCE_LEVEL_2:
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                            AppHomeModel.optMenuAnimation = false
                            break;
                        case HMIEVENTS.EVT_GOTO_N_MODE_POWER_LEVEL_2:
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                            AppHomeModel.optMenuAnimation = false
                            break
                        case HMIEVENTS.EVT_GOTO_CLIMATE:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN:
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_CLIMATE_SETTING:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.showClimateSetting()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_FRONT_HEAT:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.requestShowSeatHeating()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_REAR_SEAT_HEATING:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.requestShowRearSeatHeating()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_FRONT_CLIMATE_SCREEN:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.showFrontClimateControlScreen()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_REAR_CLIMATE_SCREEN:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.showRearClimateControlScreen()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_EV_ECO3_ECO_DRIVING:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECODRIVING)
                                break;
                            case AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION:
                                if(AppPHEVModel.vcuEvReady)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ENERGYINFO_NERGYCONSUMPTION)
                                }else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppPHEVModel.popupInfoText = "STR_EV_USE_FEATURE_AFTER_START"
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                    AppHomeModel.optMenuAnimation = false
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION:
                                AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_BATTERY_STATUS)
                                AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                //AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_ENERGY_MANAGEMENT)
                                break;
                            case AppHome_Enum.E_OPT_EV_CHARGING_STATIONS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppPHEVModel.naviExist){
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI_NEAR_BY_STATION)
                                }else
                                {
                                    AppPHEVModel.popupInfoText = "STR_EV_NAVI_NOT_AVAILABLE"
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                    AppHomeModel.optMenuAnimation = false
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_SETTINGS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppPHEVModel.isSupportUX30() && AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_EV)
                                {
                                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVSETTING_MAINMENU)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_GOTO_EV_SETTING_IN_SETUP)
                                }
                                else{
                                    AppPHEVModel.leftType = APPENUMS.E_EV_SETTING_ECO3
                                    AppPHEVModel.EVSettingCurrentIndex = 0
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SETTING_MAIN)
                                }
                                break;
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                switch(AppHomeModel.currentScreen){
                                    case HMIEVENTS.EVT_GOTO_CLIMATE:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_CLIMATE_MANUAL)
                                        break;
                                    case HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_EV_MANUAL)
                                        break;
                                    case HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_HEV_MANUAL)
                                        break;
                                    case HMIEVENTS.EVT_GOTO_MAIN_HOME_SCREEN:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_SCREEN_MANUAL)
                                        break;
                                    case HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCE:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_HOME_SCREEN_MANUAL)
                                        break;
                                    case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_MAIN:
                                    default:
                                        AppHomeEngine.manualSetting(AppHome_Enum.APP_PHEV_MANUAL)
                                        break;
                                }
                                break;
                            case AppHome_Enum.E_OPT_SPLIT_SCREEN:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)

                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_REAR_CLIMATE_CONTROL:
                            console.debug("[3] Click at: " + indexOptItem);
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_REAR_CLIMATE_MANUAL)
                                break;
                            case AppHome_Enum.E_OPT_FRONT_HEAT:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.requestShowSeatHeating()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_REAR_SEAT_HEATING:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.requestShowRearSeatHeating()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_FRONT_CLIMATE_SCREEN:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.showFrontClimateControlScreen()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_CLICK_DISP_OFF)
                                break
                            case AppHome_Enum.E_OPT_CLIMATE_SETTING:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.showClimateSetting()
                                AppHomeModel.optMenuAnimation = false
                                break;
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_DRIVER_TALK:
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break;
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_DRIVER_TALK_MANUAL)
                                break;
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_QUIET_MODE:

                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                break;
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_QUIET_MODE_MANUAL)
                                break;
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break;
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ECODRIVING:
                            switch(indexOptItem){
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_CLICK_DISP_OFF)
                                break
                            case AppHome_Enum.E_OPT_EV_DELETE_HISTORY:
                                if(AppPHEVModel.ecodrivingHistory.length > 0)
                                {
                                    AppPHEVModel.isDeleteHistory = 2
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.optMenuAnimation = false
                                }
                                break
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                                break
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_ENERGYINFO_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_ENERGYINFO_NERGYCONSUMPTION:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_ECODRIVING:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_SOLAR_ROOT:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_SETTING_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_SCHEDULING_STARTDRIVING:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_DISCHARGING_MAIN:
                        case HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR:
                            switch(indexOptItem)
                            {
                            case AppHome_Enum.E_OPT_DISPLAY_OFF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_CLICK_DISP_OFF)
                                break
                            case AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)                              
                                if(AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR){
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                }
                                else{
                                    quitOptMenu()
                                    AppHomeModel.optMenuAnimation = false
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_CHARGING_STATIONS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppPHEVModel.naviExist){
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI_NEAR_BY_STATION)
                                }else
                                {
                                    AppPHEVModel.popupInfoText = "STR_EV_NAVI_NOT_AVAILABLE"
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                    AppHomeModel.optMenuAnimation = false
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_SETTINGS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppPHEVModel.isSupportUX30() && AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_EV)
                                {
                                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVSETTING_SETTING_ICON)
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_GOTO_EV_SETTING_IN_SETUP)
                                }
                                else{                 
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppPHEVModel.leftType = APPENUMS.E_EV_SETTING_ECO3
                                    AppPHEVModel.EVSettingCurrentIndex = 0
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SETTING_MAIN)
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_BATTERY_STATUS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)                    
                                if(AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR){
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                }
                                else{
                                    quitOptMenu()
                                    AppHomeModel.optMenuAnimation = false
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_SOLAR_ROOF:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)                                
                                if(AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR){
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                }
                                else{
                                    quitOptMenu()
                                    AppHomeModel.optMenuAnimation = false                                    
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppPHEVModel.vcuEvReady)
                                {                    
                                    if(AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR){
                                        AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                    }
                                    else{
                                        quitOptMenu()
                                        AppHomeModel.optMenuAnimation = false
                                        AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION
                                    }
                                }
                                else{
                                    AppPHEVModel.popupInfoText = "STR_EV_USE_FEATURE_AFTER_START"
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                                    AppHomeModel.optMenuAnimation = false
                                }
                                break;
                            case AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION_HISTORY:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if(AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR){
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                                }
                                else{
                                    quitOptMenu()
                                    AppHomeModel.optMenuAnimation = false
                                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY
                                }
                                break;
                            case AppHome_Enum.E_OPT_MANUAL:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.manualSetting(AppHome_Enum.APP_EV_MANUAL)
                                break
                            case AppHome_Enum.E_OPT_SPLIT_SCREEN:
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                if(AppHomeModel.isFullMode == true)
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                else
                                {
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                }
                                AppHomeModel.optMenuAnimation = false
                            }
                            break;
                        case HMIEVENTS.EVT_GOTO_MANUAL_HOME_SCREEN:
                        case HMIEVENTS.EVT_GOTO_MANUAL_DRIVER_TALK:
                        case HMIEVENTS.EVT_GOTO_MANUAL_DRIVING_INFO:
                            switch (indexOptItem){
                            case AppHome_Enum.E_OPT_SEARCH_FOR_SETTINGS:
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                AppHomeEngine.request_searchForSettings()
                                break;
                            default:
                                AppHomeModel.isTouchSSBtn = true
                                    if(AppHomeModel.isFullMode == true)
                                    {
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                    }
                                    else
                                    {
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                        AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                                    }
                                    AppHomeModel.optMenuAnimation = false
                                   break;
                        }
                        break;
                        default:
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            AppHomeModel.isFullMode = !AppHomeModel.isFullMode;
                            AppHomeModel.optMenuAnimation = false
                            console.log("[3] QML Option Menu: default case")
                            break;
                        }
                    }
                }
            }
            Q_StraightScrollBar_Opt {
                id: scrollbar
                anchors {
                    top: optMenuListView.top
                    right: optMenuListView.right
                }
                heightSet: optMenuListView.height
                z: 100
                opacity: 0
                listContentY:optMenuListView.contentY
                listContentHeight:optMenuListView.contentHeight
                listHeight:optMenuListView.height
                visible: optMenuListView.contentHeight > 630
            }
        }
    }

    Timer{
        id: turnOffTimer
        interval: 10000
        repeat: false
        running : true
        onTriggered: {
            quitOptMenu()
            AppHomeModel.optMenuAnimation = false
            AppHomeModel.optMenuShow = false
            AppHomeModel.optMenuAnimationTimer = false
        }
        onRunningChanged: {
            if(running){
                _LOG("OPTION MENU TIMER HIDE START")
            }else{
                _LOG("OPTION MENU TIMER HIDE STOP")
            }
        }
    }

//    YAnimator {
//        id: animator
//        target: optMenuListView;
//        from: ConstantModel.MENU_LIST_Y - optMenuListView.height
//        to: ConstantModel.MENU_LIST_Y
//        duration: 100
//        running: false
//        onRunningChanged: {
//            console.log("[3] Destroyed" + (ConstantModel.MENU_LIST_Y - optMenuListView.height))
//            //            AppHomeModel.optMenuShow = false
//            AppHomeModel.optMenuAnimationTimer = animator.running
//            if((!running) && (optMenuListView.y == (ConstantModel.MENU_LIST_Y - optMenuListView.height))) {
//                console.log("Hide popup")
//            }
//        }
//    }

    ParallelAnimation {
        id: animator
        OpacityAnimator {
            id: animatorOptMenu
            target: optMenuListView;
            from: 0
            to: 1
            duration: 100
        }
        OpacityAnimator {
            id: animatorScrbar
            target: scrollbar;
            from: 0
            to: 1
            duration: 100
        }
        running: false
        onRunningChanged: {
            console.log("[3] Destroyed" + (ConstantModel.MENU_LIST_Y - optMenuListView.height))
            //            AppHomeModel.optMenuShow = false
            AppHomeModel.optMenuAnimationTimer = animator.running
            //if((!running) && (.y == (ConstantModel.MENU_LIST_Y - .height))) {
            //console.log("Hide popup")
            //}
        }
    }

    Connections{
        target: AppHomeModel
        onSwitchToOtherApp: {
            animator.stop()
            optMenuListView.opacity = 1
            scrollbar.opacity = 1
            console.log("[3] Connections Yanimator" + AppHomeModel.optMenuShow)
        }
    }

    Connections {
        target: AppHomeModel
        onIsDisplayOffChanged: {
            if (AppHomeModel.optMenuShow) {
                if (AppHomeModel.isDisplayOff) {
                    if (!turnOffTimer.running)
//                        turnOffTimer.stop()
                        turnOffTimer.start()
                }
//                else {
//                    turnOffTimer.start()
//                }
            }
        }

        onOptMenuAnimationChanged:{
            if(!AppHomeModel.optMenuAnimation) {
                turnOffTimer.stop()
                quitOptMenu()
            }
        }

        onOptMenuAnimationTimerChanged:{
            //            optMenuArea.state = "hide"
            //            optMenuListView.visible = false
            if(!AppHomeModel.optMenuAnimation && ! AppHomeModel.optMenuAnimationTimer){
                state = false
            }
            else
            {
                if (!state)
                {
                    console.log("[3] Reset state = true. Not call hide OptionMenu while showing.")
                    state = true
                }
            }

            if(!state){
                optMenuListView.visible = false;
                var OSD_ID = 13; //this is popup onscr ID, refer to  AppHome_ScreenDefs.h
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_REQUEST_HIDE_POPUP,OSD_ID);
                AppHomeModel.optMenuShow = false
            }
        }

        onCloseAllOptMenu: {
            quitOptMenu()
            AppHomeModel.optMenuAnimation = false

        }
        onListOptMenuChanged:
        {
            lmd.clear()
            creatModel(AppHomeModel.listOptMenu);
        }
    }

    Behavior on width {
        SequentialAnimation{
            NumberAnimation {duration: 50}
        }
    }
    onAwMenuShowViewChanged: {
        if(awMenuShowView && AppHomeModel.optMenuShow){
            turnOffTimer.stop()
        }else {
            turnOffTimer.restart()
        }
    }

    onPopupSXMChanged: {
        if(popupSXM && AppHomeModel.optMenuShow){
            turnOffTimer.stop()
        }else {
            turnOffTimer.restart()
        }
    }
    Component.onCompleted: {
        animator.running = true
        AppHomeEngine.notifyMenuBtnSelected(true)
        optMenuArea.state = "show"
        console.log("AppHomeModel.optMenuShow2 = "+ AppHomeModel.optMenuShow)
    }
    Component.onDestruction: {
        AppHomeModel.optMenuShow = false
        AppHomeModel.optMenuAnimation = false
        AppHomeModel.optMenuAnimationTimer = false
    }
    function quitOptMenu(){
        animationUp()
        //        if(!AppHomeModel.awMenuShow && AppHomeModel.optMenuShow || optMenuArea.state == "show"){
        //            if(optMenuArea.state !== "hide") {
        //                optMenuArea.state = "hide"
        //            }
        //        }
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
}
