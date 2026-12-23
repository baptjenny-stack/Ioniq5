import QtQuick 2.3
import QtQml 2.2
import HMIEVENTS 1.0
import AppHome_Enum 1.0

import "../component"
import "../component/common"
import "../component/MyMenuComponent"

QRootScreen {
    id: root
    anchors.leftMargin:     (AppHomeModel.usingRHD) ? (640): (0)
    y:                       0
    width:                  AppHomeModel.isWideScr? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height:                 DEVICE_HEIGHT
    focus:                  isOnTop
    objectName:             "Screen_Edit_Home_Type"
    isEnable: !AppHomeModel.sysPopupShowing
    property bool _isAdvancedMode: AppHomeModel.isAdvancedMode
    property var optMenuModelData: _isAdvancedMode? (AppHomeModel.listWidgetAdvVisibleCount() > 3? [
                                                                                                       {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_WIDGET, label: TranslationsModel.STR_HOME_EDIT_WIDGET, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_MENU,   label: TranslationsModel.STR_HOME_EDIT_MENUS, isItemSelect: false, isEnabled: true},
                                                                                                                 ] : [
                                                                                                       {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                 ])
                                                              : (AppHomeModel.listWidgetAdvVisibleCount() > 2? [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_WIDGET, label: TranslationsModel.STR_HOME_EDIT_WIDGET, isItemSelect: false, isEnabled: true},
                                                                                                                     {indexOptItem: AppHome_Enum.E_OPT_EDIT_HOME_MENU,   label: TranslationsModel.STR_HOME_EDIT_MENUS, isItemSelect: false, isEnabled: true},
                                                                                                                 ] : [
                                                                                                                   {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                                                                                 ])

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

    QMenuBarSubmenu{
        id: headerMenuStatusBar
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_EDIT_HOME_LAYOUT
        defaultEnale: false
        fullModeForTopBar: false
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: content
        opacityTarget: content
    }

    Item {
        id: content
        height: 540
        width: parent.width
        anchors.top: parent.top
        anchors.topMargin: 180
        QEditLayoutButton {
            id: content_advanced
            width: AppHomeModel.isWideScr? 789 : 498
            height: 366
            anchors{
                top: parent.top
                topMargin: 30
                left: parent.left
                leftMargin: AppHomeModel.isWideScr? 165 : 132
            }

            sourceTypeHome: AppHomeModel.isWideScr ? defineModel.home_bg_adv_edit_a : defineModel.home_bg_adv_edit_c
            label: TranslationsModel.STR_HOME_ADVANCE_MODE
            btnSelected: _isAdvancedMode

            onReleaseEvent: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                AppHomeModel.isAdvancedMode = true
            }
        }

        QEditLayoutButton {
            id: content_basic
            width: content_advanced.width
            height: content_advanced.height
            anchors{
                top: content_advanced.top
                left: content_advanced.right
                leftMargin: AppHomeModel.isWideScr? 12 : 20
            }

            sourceTypeHome: AppHomeModel.isWideScr ? defineModel.home_bg_adv_edit_b : defineModel.home_bg_adv_edit_d
            label: TranslationsModel.STR_HOME_BASIC_MODE
            btnSelected: !_isAdvancedMode

            onReleaseEvent: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                AppHomeModel.isAdvancedMode = false
            }
        }
    }

    QText {
        anchors
        {
            verticalCenter: parent.bottom
            verticalCenterOffset: Text.lineCount === 3? -76 : -81
        }
        anchors.horizontalCenter: parent.horizontalCenter
        width: AppHomeModel.isWideScr ? parent.width - 330 : parent.width - 264
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: AppHomeModel.isWideScr? 39 : 36
        lineHeightMode: Text.FixedHeight
        lineHeight: AppHomeModel.isWideScr? 45 : 42
        wrapMode: Text.Wrap
        color: "#ffffff"
        text: AppHomeModel.isAdvancedMode ? (AppHomeModel.isWideScr? TranslationsModel.STR_HOME_ADVANCED_MODE_GUIDE : TranslationsModel.STR_HOME_ADVANCED_MODE_GUIDE_8) : TranslationsModel.STR_HOME_BASIC_MODE_GUIDE//"In this multi-page Home screen, large widgets are displayed on the first page, with Home screen icons shown on additional pages."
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
}
