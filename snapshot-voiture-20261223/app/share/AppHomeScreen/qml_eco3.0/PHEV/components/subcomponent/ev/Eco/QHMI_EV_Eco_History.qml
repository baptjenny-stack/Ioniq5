import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id: root
    x: AppPHEVModel.isDeleteHistory === 2 ? -375 : 0
    height : 540
    width : DEVICE_WIDTH === 1920 ? (AppPHEVModel.isDeleteHistory === 2 ? 1920 : 1545) : (AppPHEVModel.isDeleteHistory === 2 ? 1280 : 905)

    QListView{
        id: rootLsv
        /*************************** PROPERTIES  ***************************/
        property int itemSelected: 0
        property int btnHeight: 108


        property int isInteractive: (rootLsv.count > 4)? true : false
        property bool isLoading: false
        property bool isLoadingAll: false
        clip: true
        /*************************** SIGNALS  ***************************/
        signal signalItemSelected(var index)
        signal deleteButtonRelease(var index)
        /*************************** PROPERTIES  UI ***************************/
        width: AppPHEVModel.isDeleteHistory === 2 ? 1280 : 905
        //height: Math.min(108*5, 108*rootLsv.count) + 5
        height: AppPHEVModel.isDeleteHistory === 2 ? 108*4 : 108*5//btnHeight
    //    20170515004
        interactive: isInteractive
        currentIndex: 0
        model: AppPHEVModel.ecodrivingHistory
        numberItemInview: Math.min(4, rootLsv.count)
        boundsBehavior: (AppPHEVModel.isDeleteHistory === 2 && rootLsv.count <= 4) || (AppPHEVModel.isDeleteHistory === 1 && rootLsv.count <= 5) ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds

        /*************************** DELEGATE UI ***************************/

        delegate: QEVHistoryHorizontalListButton {
            mouseEnable: AppPHEVModel.isDeleteHistory === 2 ? true:false
            btnWidth: AppPHEVModel.isDeleteHistory === 2 ? 1280 : 905
            width: AppPHEVModel.isDeleteHistory === 2 ? 1280 : 905
            btnHeight: 108
            date:
            {
                if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage)
                {
                    TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy. M. d."))
                }
                else {
                    TranslationsModel.getDefineLocalize(modelData.dateTxt)
                }
            }
            range:
            {//20170801007_Add Begin
                if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH || AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM )
                {
                    return modelData.rangeTxt.toFixed(0)
                }else
                {
                    return (modelData.rangeTxt*256.0/412.0).toFixed(0)
                }
            }
            avg:
            {
                if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH)
                {
                    return modelData.avgTxt >= 100 ? modelData.avgTxt.toFixed(0) : modelData.avgTxt.toFixed(1)
                }else if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM)
                {
                    return 100/modelData.avgTxt >= 100 ? (100/modelData.avgTxt).toFixed(0) : (100/modelData.avgTxt).toFixed(1)
                }else
                {
                    return modelData.avgTxt*256.0/412.0 >= 100 ? (modelData.avgTxt*256.0/412.0).toFixed(0) : (modelData.avgTxt*256.0/412.0).toFixed(1)
                }
            }
            isCbVisible: bottomBtn.visible
            iconSource: index === highestFuelIndex() ? defineModel.ev_ic_highest_fuel : ""
            lineVisible: index === (highestFuelIndex() -1) ? false : true
            id: itemDelegate
            usingBeepSound: true
            anchors.left: parent.left; anchors.leftMargin: 0
            isSelected: index === highestFuelIndex()
            isDeleted: modelData.isDeleted

            onReleased: {
                rootLsv.itemSelected = index
                if(AppPHEVModel.isDeleteHistory === 2)
                {
                    rootLsv.currentIndex = index
                    rootLsv.signalItemSelected(index)
                    console.log("onReleased history index: " + index)
                    modelData.isDeleted = !modelData.isDeleted
                    modelData.isDeleted ? anyItemChecked++ : anyItemChecked--
                }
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
                if(rootLsv.model.get(i).id == _value)
                    return i
            }
            return 0
        }
        function resetFocus()
        {
            rootLsv.currentIndex = rootLsv.itemSelected
        }
    }

    Q_StraightScrollBar {
        id: scrollbar
        anchors {
            top: rootLsv.top
            right: rootLsv.right
        }
        z: 10
        heightSet: AppPHEVModel.isDeleteHistory == 2? 108 * 4 : ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
        listContentY:rootLsv.contentY
        listContentHeight:rootLsv.contentHeight
        listHeight: rootLsv.height
        visible: AppPHEVModel.isDeleteHistory == 2? rootLsv.count > 4 : rootLsv.count > 5
    }

    QText{
        id: noHistory
        visible: rootLsv.count === 0
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.left
        anchors.horizontalCenterOffset: 452
        width: 573
        height: parent.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeight: 45
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: TranslationsModel.STR_EV_NO_INFORMATION
        onVisibleChanged: {
            bottomBtn.visible = (AppPHEVModel.isDeleteHistory === 2) && (rootLsv.count > 0)
        }
    }

    // bottom buttons
    Item{
        id: bottomBtn
        anchors.top: rootLsv.bottom
        anchors.left: parent.left
        width: 1280
        height: 108
        visible: (AppPHEVModel.isDeleteHistory === 2) && (rootLsv.count > 0)
        QEvButtonBox{
            id: idBtnMarkAll
            imagePattern: "general/co_btn_bottom"
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.top: parent.top
            anchors.topMargin: 9
            btnWidth: (parent.width-48)/3
            btnHeight: 78
            label: TranslationsModel.STR_EV_MARK_ALL
            color:isEnableDeleBtnMarkall() ?"#ffffff":"#4e4e4e"
            enabled: isEnableDeleBtnMarkall()
            onReleased: {
                for(var i = 0;i< rootLsv.count; i ++)
                {
                    AppPHEVModel.ecodrivingHistory[i].isDeleted = true
                }
                anyItemChecked = rootLsv.count
//                rootLsv.isLoadingAll = true
            }
        }
        QEvButtonBox{
            id: idBtnUnmarkAll
            imagePattern: "general/co_btn_bottom"
            anchors.left: idBtnMarkAll.right
            anchors.leftMargin: 12
            anchors.top: parent.top
            anchors.topMargin: 9
            btnWidth: idBtnMarkAll.width
            btnHeight: idBtnMarkAll.height
            label: TranslationsModel.STR_EV_UNMARK_ALL
            color:isEnableDeleBtn() ?"#ffffff":"#4e4e4e"
            enabled: isEnableDeleBtn()
            onReleased: {

                for(var i = 0;i< rootLsv.count; i ++)
                {
                    AppPHEVModel.ecodrivingHistory[i].isDeleted = false
                }
                anyItemChecked = 0
//                rootLsv.isLoadingAll = true
            }
        }
        QEvButtonBox{
            id: idBtnDelete
            imagePattern: "general/co_btn_bottom"
            anchors.left: idBtnUnmarkAll.right
            anchors.leftMargin: 12
            anchors.top: parent.top
            anchors.topMargin: 9
            btnWidth: idBtnMarkAll.width
            btnHeight: idBtnMarkAll.height
            label: TranslationsModel.STR_EV_DELETE
            color:isEnableDeleBtn() ?"#ffffff":"#4e4e4e"
            enabled: isEnableDeleBtn()
            onReleased: {
                AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_DELETE_HISTORY
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_YESNOECODRIVING)
//            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_DELECODRIVING)
           }
        }
    }

    Connections {
        target: AppPHEVModel

        onIsDeleteHistoryChanged:
        {
            bottomBtn.visible = (AppPHEVModel.isDeleteHistory === 2) && (rootLsv.count > 0)
            anyItemChecked = getItemChecked()
            if(AppPHEVModel.isDeleteHistory != 2){
                root.refreshSelectedValue();
            }
            if(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECODRIVING === AppHomeModel.currentScreen)
            {
                AppHomeModel.listOptMenu = Qt.binding(function(){return AppPHEVModel.isDeleteHistory === 1 ?
                                                                     ((AppPHEVModel.ecodrivingHistory.length > 0 && AppPHEVModel.isDeleteHistory === 1) ?
                                                                          [
                                                                              {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: true},
                                                                              {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                          ] :
                                                                          [
                                                                              {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: false},
                                                                              {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                          ])
                                                                   : [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
            }
        }

        onEcodrivingHistoryChanged:
        {
            if(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECODRIVING === AppHomeModel.currentScreen)
            {
                AppHomeModel.listOptMenu = Qt.binding(function(){return AppPHEVModel.isDeleteHistory === 1 ?
                                                                     ((AppPHEVModel.ecodrivingHistory.length > 0 && AppPHEVModel.isDeleteHistory === 1) ?
                                                                          [
                                                                              {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: true},
                                                                              {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                          ] :
                                                                          [
                                                                              {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: false},
                                                                              {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                          ])
                                                                   : [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
            }
        }
    }

    function getItemChecked() {
        var num = 0
        for(var i = 0;i< rootLsv.count; i ++)
        {
            if(AppPHEVModel.ecodrivingHistory[i].isDeleted === true)
            {
                num ++
            }
        }
        return num
    }

    function isEnableDeleBtn() {
        for(var i = 0;i< rootLsv.count; i ++)
        {
            if(AppPHEVModel.ecodrivingHistory[i].isDeleted === true)
            {
                return true
            }
        }
        return false
    }
    function isEnableDeleBtnMarkall(){
        for(var i = 0;i< rootLsv.count; i ++)
        {
            if(AppPHEVModel.ecodrivingHistory[i].isDeleted === false)
            {
                return true
            }
        }
        return false
    }

    function highestFuelIndex() {
        var max= 0
        for(var i = 0;i< rootLsv.count; i ++)
        {
            if(AppPHEVModel.ecodrivingHistory[max].avgTxt < AppPHEVModel.ecodrivingHistory[i].avgTxt)
            {
                max = i
            }
        }
        return max
    }
    function refreshSelectedValue(){
        if(AppPHEVModel.ecodrivingHistory.length > 0){
            for (var i =0 ; i< AppPHEVModel.ecodrivingHistory.length; i++){
                AppPHEVModel.ecodrivingHistory[i].isDeleted = false
            }
        }
    }

    Component.onCompleted: {
        rootLsv.resetFocus()
        if (AppPHEVModel.isReloadCurrentIndex)
        {
            AppPHEVModel.isDeleteHistory = 1
        }else if(2 === AppPHEVModel.isDeleteHistory)
        {
            anyItemChecked = getItemChecked()
        }
        else AppPHEVModel.isDeleteHistory = 1
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppPHEVModel.isDeleteHistory === 1 ?
                                                             ((AppPHEVModel.ecodrivingHistory.length > 0 && AppPHEVModel.isDeleteHistory === 1) ?
                                                                  [
                                                                      {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: true},
                                                                      {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                  ] :
                                                                  [
                                                                      {indexOptItem: AppHome_Enum.E_OPT_EV_DELETE_HISTORY,   label: TranslationsModel.STR_EV_DELETE_HISTORY, isItemSelect: false,    isEnabled: false},
                                                                      {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                                  ])
                                                           : [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})
    }
    Component.onDestruction: {
//        root.refreshSelectedValue()
    }
}

