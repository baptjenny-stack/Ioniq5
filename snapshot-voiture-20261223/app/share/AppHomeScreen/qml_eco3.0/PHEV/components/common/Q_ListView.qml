//THIS QML ONLY USE TO LOAD Item
import QtQuick 2.0


import "../../components"
import "../../components/common"

import HMIEVENTS 1.0


ListView{
    id: rootlsv
    property int numberItemInview: 0
    property int offset: 0
    snapMode: ListView.SnapToItem
    /**********************************/
    property bool allowFocus: false

    property bool isSupportAutoLayoutPosition: true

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
        if(isSupportAutoLayoutPosition)
        {
            rootlsv.positionViewAtIndex(rootlsv.currentIndex, ListView.Contain);
        }
    }

    Component.onDestruction: {
        rootlsv.destroy()
    }
}
