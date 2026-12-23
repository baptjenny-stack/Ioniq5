/*#############################################################################
 * Copyright 2015 LGE
 * This is UNPUBLISHED PROPRIETARY SOURCE CODE of LGE.
 * No part of this file may be copied, modified, sold, and distributed in any
 * form or by any means without prior explicit permission in writing from
 * FPT Software.
 *****************************
 *
 * File name            : QHMI_ListViewRadioButton.qml
 *
 * Decription           : This file contains source code of Display setting
 *
 * Author               : ManhHT1
 *
 * Created date         : 2016/04/01
 *
 * History
 *
 *  Date(DDMMYYY)   PIC	      Description
 *
 *  20160401      ManhHT1 	first created
 *  20160803      Ducnv10 	refact
 *
############################################################################*/

import QtQuick 2.0
import ".."
import HMIEVENTS 1.0

QListView{
    id: rootLsv
    /*************************** PROPERTIES  ***************************/
    property int itemSelected: -1
    property int groupID: 0
    property bool disFocus: false
    property int btnHeight: 108
    property int leftdistanceimage: 33
    property var leftImages1:["","",""]
//    property var middleImages1:["","",""]
//    property var rightImages1:["","",""]
    property int btnWidth1: 1260
    property string subText: ""
    property int itemHeight: 0

//    20170515004
    property int isInteractive: (rootLsv.count > 5)? true : false
    readonly property int normalDlgType: 1
    readonly property int largeDlgType: 2
    property int dlgType: normalDlgType
    clip: true
    /*************************** SIGNALS  ***************************/
    signal signalItemSelected(var index)
    signal deleteButtonRelease(var index)
    /*************************** PROPERTIES  UI ***************************/
    width: 1260
    //height: Math.min(108*5, 108*rootLsv.count) + 5
    height: 108*rootLsv.count + 2//btnHeight
//    20170515004
    interactive: isInteractive
    currentIndex: 0

    /*************************** DELEGATE UI ***************************/

    delegate: QEVDelegateListViewRadioButton {
        textDisplay: name
        btnWidth: btnWidth1
        leftImages:leftImages1
//        middleImages:middleImages1
//        rightImages:rightImages1
        id: itemDelegate
        leftdistance: leftdistanceimage
        delegateType: dlgType
        isListLine: true
        height: itemHeight
        usingBeepSound: true
        anchors.left: parent.left; anchors.leftMargin: 0
//        forceFocus: currentIndex == index && rootLsv.focus && AppSettingModel.inScrFocus && !AppSettingModel.popupIsShowing
        itemSelected: rootLsv.itemSelected == index

        onDeleteButtonRelease: {
            rootLsv.deleteButtonRelease(index)
        }
        onReleased: {
            rootLsv.currentIndex = index
            rootLsv.signalItemSelected(index)
        }

    }


    onFocusChanged: {
        if( rootLsv.parent && rootLsv.parent.isFocusScope){
            try{
                if(rootLsv.focus){
                    rootLsv.parent.saveCurFocus(rootLsv)
                }
                else{
                    rootLsv.parent.savePrevFocus(rootLsv)
                }
                //saveCurFocus
            }catch(e){
                console.log(e)
            }
        }
    }

    function getItemSelected(_value)
    {
        for(var i = 0;i< rootLsv.count; i ++)
        {
            if(rootLsv.model.get(i).id === _value)
                return i
        }
        return 0
    }
    function resetFocus()
    {
//        if(rootLsv.itemSelected != 0){
//            rootLsv.currentIndex  =  0/*rootLsv.itemSelected*/
//        }else{
//            rootLsv.currentIndex  =  Math.min(rootLsv.count, 1)
//        }
        rootLsv.currentIndex = rootLsv.itemSelected
    }

}
