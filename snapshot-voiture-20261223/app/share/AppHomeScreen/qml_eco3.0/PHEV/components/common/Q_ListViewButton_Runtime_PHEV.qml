import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS  1.0

import "../../components/common"
import "../common"


Q_ListView {
    id: root
    property var itemState: []
    property bool disFocus: false
    property bool rightAnchor1: false
    property int  itemSelected: -1
    property var modelList: []
    signal notifyInteractItem(var id, var evtKey)
    property int spacing
    property bool btnEnable: true
    property int indexOfItemChecked: -1
    property bool isLoading: false
    property bool isHeadlightAlert: false
    property int isInteractive: root.contentHeight > 540
    property bool _isRightMenuLevel1: false
    property bool isExceptionFlickable: false
    property bool isInteractiveException: false
    property int indexofRightIcon: -1
    signal rightExtenButtonRelease(var id)

    interactive: isExceptionFlickable ? isInteractiveException : isInteractive
    height: 108*5
    width: 740
    currentIndex: 0
    clip: true
    property int idRadioBtn: 0

    delegate: Q_DelegateListButton_Runtime_PHEV {

        id: delUSM
        itemData: modelData
        numItemTop: findItemTop()
        height: visible ? _default : 0
        heightBox: _default
        isRightMenuLevel1: _isRightMenuLevel1
        width: root.width
        isListLine: true
        fontSpacing: spacing
        isItemSelected: root.itemSelected === (itemData.idx - idRadioBtn)
        forceDisFocus: disFocus
        itemIsFocused: root.currentIndex === itemData.idx && !isArrowR && AppPHEVModel.focusArea === APPENUMS.E_FOCUS_RIGHT_MENU
        mouseEnable: enableMouse()

        onDiffCanceled: {
            root.cancelAll()
        }

        onReleased: {
            root.currentIndex = index
            AppPHEVModel.focusArea = APPENUMS.E_FOCUS_RIGHT_MENU
            indexOfItemChecked = isCheckbox ? index
                                            : (root.itemSelected + idRadioBtn == index ? root.indexOfItemChecked: index)

            root.notifyInteractItem(idx,itemData.eventKey)
        }

        onMouseEnableChanged: {
            if(root.count > 0)
            {
                if(root.currentIndex == index && (root.model[index].itemEnabled === false)){
                    for(var i = 0 ;  i < root.count; i ++){
                        if(i !== index && root.model[i].itemEnabled && root.model[i].itemVisible){
                            if(i <= root.count - 1){
                                root.currentIndex = i
                                return
                            }
                        }
                    }
                }
            }
        }

        function enableMouse(){
            if(btnEnable){
                return isActived && visible
            }else{
                return false
            }
        }

    }
    function findItemTop(){
        for (var i =0 ; i< root.count;i++){
            if(typeof root.model[i].itemVisible === "boolean"){
                if(root.model[i].itemVisible) return i;
            }else{
                return i;
            }
        }
        return -1;
    }
    function findItemBottom(){
        for (var i = (root.count-1) ; i>=0;i--){
            if(typeof root.model[i].itemVisible === "boolean"){
                if(root.model[i].itemVisible) return i;
            }else{
                return i;
            }
        }
        return -1;
    }

    Q_StraightScrollBar {
        id: scrollbar
        anchors {
            top: parent.top
            right: parent.right
        }
        heightSet: root.height
        z: 10
        listContentY:root.contentY
        listContentHeight:root.contentHeight
        listHeight:root.height
        visible: isExceptionFlickable ? isInteractiveException : (root.contentHeight > 108*5)
    }
}

