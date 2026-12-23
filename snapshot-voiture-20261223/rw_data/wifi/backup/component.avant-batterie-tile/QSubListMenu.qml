import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root
    property int    selectIndex:    -1
    property int    focusIndex:     0
    property alias listInteractive: lstview.interactive
    property alias  model:          lstview.model
    property alias  count:          lstview.count
    property alias  contentY:       lstview.contentY
    property alias  contentHeight:       lstview.contentHeight
    property alias  contentX:       lstview.contentX
    property alias  currentIndex:   lstview.currentIndex
    property alias  currentItem:    lstview.currentItem
    property alias  delegate: lstview.delegate
    property alias  interactive: lstview.interactive
    property alias  lstviewHight: lstview.height
    property real _Curv_AFactor: -0.00125
    property real _Curv_BFactor: 435 //395 + 40
    property real _Curv_CFactor: 0
    property real _Curv_YOffset: 20
    signal itemClicked(var index)
    signal movementEnded()

    function calc_X (index) {
        var currentY = calc_Y(index)
        return ((_Curv_AFactor*currentY*(currentY-_Curv_BFactor))) + _Curv_CFactor
    }

    function calc_Y (index) {
        return  index * 112 - Math.round(lstview.contentY) - _Curv_YOffset
    }

    function calc_Visible (index) {
        var currentY = calc_Y(index)
        if (currentY < -67 || currentY >= (ConstantModel.DELEGATE_SUBLIST_Y * 4.6))
            return false
        else
            return true
    }

    function positionViewAtIndex(index, mode){
        lstview.positionViewAtIndex(index, mode)
    }

    ListView {
        id: lstview
        anchors.left: parent.left; anchors.leftMargin: 397//457 - 60
        y: ConstantModel.LSTVIEW_SUB_Y
        width: ConstantModel.LSTVIEW_SUB_WIDTH
        height: 550 //110 * 5
        interactive: true
        boundsBehavior: Flickable.DragAndOvershootBounds
        snapMode: ListView.SnapToItem
        clip: true
        onMovementEnded: {
            root.movementEnded()
        }
    }
}
