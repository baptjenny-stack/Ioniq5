import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root
    x: 0
    width: AppHomeModel.isWideScr? (!_isSSShowing ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH) : ConstantModel.SCREEN_WIDTH
    height: ConstantModel.MENU_BAR_HEIGHT
    property alias displayOffEnale: displayOffbtn.visible
    property alias defaultEnale: defaultbtn.visible
    property alias searchEnable: searchSettingsIcon.visible
    property alias title: titleID.text
    property int _ITEM_FOCUSING: -1
    property bool editVisible: true
    property bool updateBtnVisible: false
    property string menuIconSource: defineModel.home_ic_settings
    property string menuIconSearch: defineModel.home_ic_search
    property bool fullModeForTopBar: !AppHomeModel.isFullMode && AppHomeModel.isWideScr
    signal buttonDisplayOffCicked()
//    signal buttonEditClicked()
    signal buttonUpdateClicked()
    signal buttonDefaultClicked()
    property bool _isSSShowing: AppHomeModel.isWideScr && !AppHomeModel.isFullMode && (AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS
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

    Q_ThemeImage{
        id: imgBgr
        width: parent.width
        height: ConstantModel.MENU_BAR_HEIGHT
        fillMode: Image.TileHorizontally
        themeSource: defineModel.bg_title
    }

    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         anchors.left: parent.left
         anchors.top: parent.top
         anchors.topMargin: 90
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
     }

//    Q_ThemeImage{
//        id: titleIcon
//        width: ConstantModel.TITLE_ICON_WIDTH
//        height: ConstantModel.TITLE_ICON_HEIGHT
//        anchors.left: parent.left; anchors.leftMargin: 33
//        anchors.verticalCenter: parent.verticalCenter
//        themeSource: menuIconSource
//    }

    QTitleButton{
        id: searchSettingsIcon
        visible: false
        usingBeepSound: true
        width: 138
        anchors.left: parent.left
        anchors.leftMargin: 12
        heightBottomMultiple: 1.0
        Q_ThemeImage{
            width: sourceSize.width
            height: sourceSize.height
            anchors.centerIn: parent
            themeSource: menuIconSearch
        }
        onReleased: {
            AppHomeEngine.request_searchForSettings()
        }

    }

    QText{
        id: titleID
        textBold: true
        anchors.verticalCenter:  parent.verticalCenter
        anchors.left: distance_align() ? parent.left : defaultEnale ? defaultbtn.right : displayOffbtn.right
        anchors.leftMargin: distance_align() ? ((imgBgr.width - titleID.width)/2) : 12
        font.pixelSize: ConstantModel.FONT_SIZE_42
        color: HomeThemeHelper.normalTextColor
    }
//    QTitleButton {
//        id: editbtn
//        property int indexItem: 0
//        usingBeepSound: true
//        anchors.right: displayOffbtn.visible ? displayOffbtn.left : parent.right
//        anchors.rightMargin: displayOffbtn.visible ? 6 : AppHomeModel.isWideScr ? 652 : 12 //12 + 640 : 12
//        onReleased: buttonEditClicked()
//        label: TranslationsModel.STR_HOME_REARRANGE_ICONS
//        labelSize: ConstantModel.FONT_SIZE_39
//        visible: editVisible
//        labelFont: "HKMC_FONT_R"
//        labelYOffset: 0
//    }
    QTitleButton {
        id: displayOffbtn
        property int indexItem: 1
        usingBeepSound: true
        anchors.left: !searchEnable  ? parent.left : searchSettingsIcon.right
        anchors.leftMargin: !searchEnable ? 12 : 6
        onReleased: buttonDisplayOffCicked()
        label: TranslationsModel.STR_HOME_TITLE_DIS_OFF
        labelSize: ConstantModel.FONT_SIZE_39
        labelFont: "HKMC_FONT_R"
        visible: false
        widthLeftMultiple: !searchEnable ? 1.5 : 1
        widthRightMultiple: 1.5
        heightTopMultiple: 1.5
        heightBottomMultiple: 1.0
        //labelYOffset: 1
    }

    QTitleButton {
        id: defaultbtn
        usingBeepSound: true
        anchors.left: !searchEnable ? parent.left : searchSettingsIcon.right
        anchors.leftMargin: !searchEnable ? 12 : 6
        onReleased: buttonDefaultClicked()
        label: TranslationsModel.STR_HOME_REARRANGE_DEFAULT
        labelSize: ConstantModel.FONT_SIZE_39
        labelFont: "HKMC_FONT_R"
        visible: false
        widthLeftMultiple: !searchEnable ? 1.5 : 1
        widthRightMultiple: 1.5
        heightTopMultiple: 1.5
        heightBottomMultiple: 1.5
    }

//    QTitleButton {
//        id: updateBtn
//        width: 156
//        usingBeepSound: true
//        anchors.right: parent.right
//        anchors.rightMargin: 12
//        visible: updateBtnVisible
//        onReleased: buttonUpdateClicked()
//        widthLeftMultiple: 1.5
//        widthRightMultiple: 1.5
//        heightTopMultiple: 1.5
//        heightBottomMultiple: 1.5
//        Q_ThemeImage {
//            anchors.centerIn: parent
//            themeSource: defineModel.tmu_ic_update_n
//        }
//    }

    function distance_align(){
        var widthBgr = (imgBgr.width)/2
        var distance = 0
        if(searchEnable){
            if(defaultEnale){
                distance =  (titleID.width)/2 + defaultbtn.width + searchSettingsIcon.width + 30
            }else if(displayOffEnale){
                distance =  (titleID.width)/2 + displayOffbtn.width+ searchSettingsIcon.width + 30
            }
            if (distance < widthBgr){
                return true;
            }else{
                return false;
            }
        }else{
            if(defaultEnale){
                distance = (titleID.width)/2 + defaultbtn.width + 24
            }else if(displayOffEnale){
                distance = (titleID.width)/2 +  displayOffbtn.width + 24
            }
            if (distance < widthBgr){
                return true;
            }else{
                return false;
            }
        }
    }

    Component.onCompleted: {

    }
}

