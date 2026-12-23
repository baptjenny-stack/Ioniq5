//THIS QML ONLY USE TO LOAD Item
import QtQuick 2.0

import "../../component/common"

import HMIEVENTS 1.0

ListView{
    id: rootlsv
    property int numberItemInview: 0
    property int offset: 0
    snapMode: ListView.SnapToItem
//    boundsBehavior: Flickable.StopAtBounds
    /**********************************/
    property bool allowFocus: true //TODO: AppSettingModel.inScrFocus && !AppSettingModel.popupIsShowing

    onAllowFocusChanged:
    {
        if(allowFocus == false)
        {
            rootlsv.cancelAll()
        }
    }

    function existPressed()
    {
        var isPress = false;
        try{
            for(var index = 0;index < contentItem.children.length;index ++)
            {
                {
                    if(contentItem.children[index].isPressed() == true)
                    {
                        isPress = true;
                    }
                }

            }
        }catch(e){ }
        return isPress;
    }

    function cancelAll()
    {
        try
        {
            for(var index = 0;index < contentItem.children.length;index ++)
            {
                {
                    contentItem.children[index].itemCanceled()
                }
            }
        }catch(e){ }
    }

    onCurrentIndexChanged: {
        rootlsv.positionViewAtIndex(rootlsv.currentIndex, ListView.Contain);
    }
//    onMovementEnded: {
//        var tmp_index_top =  rootlsv.indexAt(50, rootlsv.contentY + 10)
//        var tmp_index_end =  rootlsv.indexAt(50, rootlsv.contentY + rootlsv.height - 10) == -1?rootlsv.count - 1: rootlsv.indexAt(50, rootlsv.contentY + rootlsv.height - 10)
//        var isScroolUp = (rootlsv.verticalVelocity > 0 || atYEnd) && !atYBeginning
//        if(rootlsv.count > 0 && (rootlsv.currentIndex > tmp_index_end || rootlsv.currentIndex < tmp_index_top)){
//            if(isScroolUp) {
//                rootlsv.currentIndex = tmp_index_top
//                rootlsv.positionViewAtIndex(tmp_index_top, ListView.Beginning);
//            }
//            else{
//                rootlsv.currentIndex = tmp_index_end
//                rootlsv.positionViewAtIndex(tmp_index_end, ListView.End);
//            }
//        }
//        else
//        {
//            rootlsv.positionViewAtIndex(rootlsv.currentIndex, ListView.Contain);
//        }
//    }

    Component.onDestruction: {
        rootlsv.destroy()
    }
}
