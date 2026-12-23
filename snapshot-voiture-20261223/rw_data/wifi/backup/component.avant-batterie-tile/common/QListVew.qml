import QtQuick 2.0

ListView {
    id: rootlsv
    property int groupID: 0
    property int numberItemInview: 0
    property int offset: 0
    property bool _stopAtBounds: true
    boundsBehavior: _stopAtBounds? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds
    /**********************************/

    function focusUp(){
        var _curIdx = rootlsv.currentIndex
        do {
            rootlsv.decrementCurrentIndex()
        } while (rootlsv.currentIndex > 0 && (!rootlsv.currentItem.visible || !rootlsv.currentItem.enabled))

        if(rootlsv.currentIndex ===  0 && (!rootlsv.currentItem.visible || !rootlsv.currentItem.enabled)){
            rootlsv.currentIndex = _curIdx
        }
    }
    function focusDown(){
        var _curIdx = rootlsv.currentIndex
        do{
            rootlsv.incrementCurrentIndex()
        }while(rootlsv.currentIndex < (rootlsv.count-1) && (!rootlsv.currentItem.visible || !rootlsv.currentItem.enabled))

        if(rootlsv.currentIndex === (rootlsv.count-1) && (!rootlsv.currentItem.visible || !rootlsv.currentItem.enabled)){
            rootlsv.currentIndex = _curIdx
        }
    }
    function excHK_DialPress(){
        try{
            rootlsv.currentItem.itemPressed()
        }catch(e){ }
    }
    function excHK_DialRelease(){
        try{
            rootlsv.currentItem.itemReleased()
        }catch(e){ }
    }

    function checkFocusViewUp(){
        if(rootlsv.indexAt(rootlsv.width/2, rootlsv.contentY+5) > rootlsv.currentIndex)
            rootlsv.positionViewAtIndex(rootlsv.currentIndex, ListView.Beginning)
    }
    function checkFocusViewDown(){
        if(rootlsv.indexAt(50, rootlsv.contentY + height - 5 ) < rootlsv.currentIndex)
            rootlsv.positionViewAtIndex(rootlsv.currentIndex, ListView.End)
    }

    function setViewUpPos(){
        var tmp_index_top =  rootlsv.indexAt(50, rootlsv.contentY+10)
        if(numberItemInview > 0)
            if(rootlsv.currentIndex - tmp_index_top >= numberItemInview ||rootlsv.currentIndex - tmp_index_top < 0 ){
                rootlsv.currentIndex = tmp_index_top
                rootlsv.positionViewAtIndex(tmp_index_top, ListView.Beginning);
            }
    }

    function setViewDownPos(){
        var tmp_index_end =  rootlsv.indexAt(50, rootlsv.contentY+height - 10)
        if(numberItemInview > 0)
            if((tmp_index_end - rootlsv.currentIndex)> (numberItemInview-1) || rootlsv.currentIndex > tmp_index_end){
                rootlsv.currentIndex = tmp_index_end
                rootlsv.positionViewAtIndex(tmp_index_end, ListView.End);
            }
    }
    onCurrentIndexChanged: {
//        checkFocusViewUp()
//        checkFocusViewDown()
    }
    onMovementEnded: {
        var isScroolUp = (verticalVelocity > 0 || atYEnd) && !atYBeginning
        if(rootlsv.count > numberItemInview){
            if(isScroolUp) {
                setViewUpPos()
            }
            else{
                setViewDownPos()
            }
        }
    }
}

