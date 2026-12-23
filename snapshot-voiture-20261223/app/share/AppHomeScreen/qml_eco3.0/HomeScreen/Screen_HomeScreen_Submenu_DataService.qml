import QtQuick 2.0
import QtGraphicalEffects 1.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"

QRootScreen {
    readonly property int showDur: 500
    id: root
    anchors.left: parent.left; anchors.leftMargin: (AppHomeModel.usingRHD) ? (640): (0)
    y:              0
    width: AppHomeModel.isFullMode? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: ConstantModel.SCREEN_WIDTH
        y: 0
        width: DEVICE_WIDTH - ConstantModel.SCREEN_WIDTH
        height: 720
        color: "black"
    }
    Q_ThemeImage {
        id: homeScreenBackGround
        anchors.left: parent.left; anchors.leftMargin: 0
        mirror: false
        themeSource: defineModel.homeScr_background
    }
    Q_ThemeImage{
        id: bgrMask
        anchors.left: parent.left; anchors.leftMargin: 0
        width: homeScreenBackGround.width
        height: 720
        visible: false
        Q_ThemeImage{
            mirror: false
            anchors.left: parent.left; anchors.bottom: parent.bottom
            themeSource: defineModel.homeScr_2dep_list_mask
        }
    }
    SequentialAnimation {
        id: goSubMenuAni
        running: false
        PauseAnimation { duration: 60 }

        ParallelAnimation {
            PropertyAnimation {
                target: homeScreenBackGround
                property: "x"
                from: 0
                to: -778
                duration: 700
            }
            PropertyAnimation { target: subMenuIcon; property: "opacity"; from: 0; to: 1; duration: showDur }
            PropertyAnimation { target: listView; property: "opacity"; from: 0; to: 1; duration: showDur }
        }
    }
    Item {
        id: groupMain
        QSubListMenu{
            id:listView
            width: AppHomeModel.isFullMode ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
            height: DEVICE_HEIGHT
            visible: true
            listInteractive: !AppHomeModel.optMenuShow
            clip: true
            focus: true
            model: AppHomeModel.listSubmenuDataService
            currentIndex: AppHomeModel.lstDataServiceCurrentIdx
            delegate: QSubListDelegate {
                id: delegate
                width:      ConstantModel.DELEGATE_SUBLIST_X
                height:     ConstantModel.DELEGATE_SUBLIST_Y
                labelItem.text: TranslationsModel.getDefineLocalize(modelData.label) + AppHomeModel.textUpdate
                labelItem.color: modelData.tonedown ? defineModel.ColorDisableGrey: (index == listView.currentIndex) ? defineModel.ColorBrightGrey : defineModel.ColorSubTextGrey
                themeSource: (delegate.mousePressed) ? modelData.iconP : (index == listView.currentIndex) ? modelData.iconF: modelData.tonedown ? modelData.iconD : modelData.iconN
                lineVisible: index !== (listView.count - 1)
                forceFocus:  index == listView.currentIndex  && listView.focus == true && AppHomeModel.focusHKThisApp && !AppHomeModel.optMenuShow && isOnTop
                onReleased: {
                    AppHomeModel.lstDataServiceCurrentIdx = index
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_SUBMENU_DATASERVICE_ITEMCLICKED, modelData.itemID)
                }
                Connections {
                    target: listView
                    onContentYChanged : {
                        delegate.icoX = listView.calc_X(index)
                        delegate.visible = listView.calc_Visible(index)
                    }
                }
                Component.onCompleted: {
                    delegate.icoX = listView.calc_X(index)
                    delegate.visible = listView.calc_Visible(index)
                }
            }
            onMovementEnded:  {
                listView.focus = true
                _GROUP_FOCUSING = 0
                var _currentY = Math.max(0, listView.contentY)
                var _numOfPages = Math.floor(lstviewHight/ConstantModel.DELEGATE_SUBLIST_Y)
                var _topIndex = Math.floor(_currentY/ConstantModel.DELEGATE_SUBLIST_Y)
                var _botIndex = _topIndex + (_numOfPages -1)

                if(AppHomeModel.lstDataServiceCurrentIdx >= _topIndex && AppHomeModel.lstDataServiceCurrentIdx <= _botIndex){
                    return;
                }else if(AppHomeModel.lstDataServiceCurrentIdx < _topIndex) {
                    AppHomeModel.lstDataServiceCurrentIdx = _topIndex
                } else if(AppHomeModel.lstDataServiceCurrentIdx > _botIndex) {
                    AppHomeModel.lstDataServiceCurrentIdx = _botIndex
                }
            }
        }
        QMenuBarSubmenu{
            id: headerMenu
            y: 90
            title: TranslationsModel.STR_HOME_DATA_SERVICE
        }
    }
    OpacityMask {
        clip: true
        width: homeScreenBackGround.width
        height: 720
        anchors.left: parent.left
        themeSource: homeScreenBackGround
        maskSource: bgrMask
    }
    Q_ThemeImage {
        id: subMenuIcon
        opacity: 1
        width:  250
        height: 250
        anchors.left: parent.left; anchors.leftMargin: 126
        y:  318
        themeSource: defineModel.ico_home_data_service_s
    }
    QHMI_StraightScrollBar{
        id:scrollID
        anchors.left: parent.left ;
        anchors.leftMargin: ConstantModel.STRAIGHT_SCROLL_X
        y: 199
        listContentY: listView.contentY
        listContentHeight: listView.contentHeight
        listHeight: 550
        visible:    listView.count > 5
    }
    Q_ThemeImage {
        id: subMenuBg2Dept
        anchors.left: parent.left; anchors.leftMargin: 0
        y: ConstantModel.SUBMENUBG2DEPT_Y
        z: ConstantModel.SUBMENUBG2DEPT_Z
        themeSource: defineModel.homeScr_subMenuBg2Dept
    }
    Component.onCompleted: {
        AppHomeModel.screenNotSupportSS = false
        listView.positionViewAtIndex(AppHomeModel.lstDataServiceCurrentIdx, ListView.Beginning)
        AppHomeModel.listOptMenu = Qt.binding(function(){return [{label: TranslationsModel.STR_HOME_SUBSCRUPTION,       isItemSelect: false, isEnabled: true},
                                                                 {label: TranslationsModel.STR_HOME_SPLIT_SCREEN,  isItemSelect: true, isEnabled: true},]})
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }
    }
}
