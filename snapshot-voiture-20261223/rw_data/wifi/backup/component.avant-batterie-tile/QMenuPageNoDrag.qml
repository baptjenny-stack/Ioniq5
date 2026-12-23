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
    property bool isFullMode: AppHomeModel.isFullMode
    property bool isWideScreen: AppHomeModel.isWideScr
    property bool isFullScreen: isFullMode && isWideScreen
    property bool _isAdvancedMode: AppHomeModel.isAdvancedMode
    signal itemPressAndHold()

    property string imageEditBG: isWideScreen ? defineModel.home_bg_icon_edit_p : defineModel.home_bg_icon_edit_s_p
    property string imageP: defineModel.home_bg_icon_p

    model: pageModel
    delegate:
        Item{
        id: itemContent
        property bool atPressState: true
        width: root.cellWidth
        height: root.cellHeight
        Component{
            id: idItemAllmenus
            QMenuItemNoDrag{
                id: idCusMenuItem
                firstPress: itemContent.atPressState
                isEmptyItem: !(model.visible === true)
            }
        }

        Timer {
            id: delayPressTimer
            interval: 100
        }

        Loader{
            id: menuItem
            sourceComponent: idItemAllmenus
            anchors.fill: parent
            property int pageIndex: root.pageIndex
            property int itemIndex: index
            property int itemId: itemID
            property int fontSize: 39
            QEnlargedMouseArea {
                id: mouseArea

                enabled: model.visible === true

                widthLeftMultiple:      (menuItem.itemIndex % (nbrItemsPerPage/2) == 0)      ? 1.25 : 1.0
                widthRightMultiple:     ((menuItem.itemIndex+ 1) % (nbrItemsPerPage/2) == 0) ? 1.25 : 1.0
                heightTopMultiple:      menuItem.itemIndex < nbrItemsPerPage/2               ? 1.5 : 1.0
                heightBottomMultiple:   menuItem.itemIndex >= nbrItemsPerPage/2              ? 1.5 : 1.0

                onReleased: {
                    timerLongPress.stop()
                    if(itemContent.atPressState && !tonedown){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.itemClicked(itemID, tonedown)
                    }

                    itemContent.atPressState = false
                }

                onPressed: {
                    delayPressTimer.start()
                    timerLongPress.start()
                    itemContent.atPressState = true
                }
                function onLongPress(){
                    if(itemContent.atPressState){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        itemPressAndHold()
                    }
                    timerLongPress.stop()
                }

                onPositionChanged: {
                    if(!containsMouse && itemContent.atPressState) {
                        itemContent.atPressState = false
                    }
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

                onCanceled: {
                    timerLongPress.stop()
                    itemContent.atPressState = false
                }
            }
        }
    }
}
