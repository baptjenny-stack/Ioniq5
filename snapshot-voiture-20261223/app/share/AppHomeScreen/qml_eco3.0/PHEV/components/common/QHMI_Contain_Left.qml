import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import QtGraphicalEffects   1.0
import "../../components/common"
import "../../components/common/ev"
import "../../components/"

Item {
    id: rootContainLeft
    property real itemContentY: lsv.contentY
    property real itemContentHeight: 0
    property real itemHeight: lsv.height
    property int  listCount: lsvCount()
//    property string currentRightQml: getRightQml()
    property string containSource:  ""
    property bool utilityAvaiable: AppPHEVModel.utilityMode === 0 || AppPHEVModel.utilityMode === 1 || AppPHEVModel.utilityMode === 2
    /********************** CONECTION **********************/


    /********************** SIGNALS **********************/

    signal requestRightContain(var sourcePath)
    signal requestRightContainReload(var sourcePath)

    /********************** FUNCTIONS **********************/

    function showPopupVcuObcNotRdy() {
        // show Popup Vehicle controller not ready
        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
    }

    function getModelLeft(){
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_EV_LEFT_ECO:
            return AppPHEVModel.ecoModel
        case APPENUMS.E_EV_LEFT_SETTING:
            return AppPHEVModel.settingModel
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.chargeManModel
        case APPENUMS.E_EV_SETTING_ECO3:
            return AppPHEVModel.ev_setting_eco3_Model
        default:
            console.error("Have not model left")
            break
        }

    }

    function getMyMenuCommand()
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_EV_LEFT_ECO:
            return AppPHEVModel.ecoCurrentIndex
        case APPENUMS.E_EV_LEFT_SETTING:
            return AppPHEVModel.settingCurrentIndex
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.chargeManCurrentIndex
        case APPENUMS.E_EV_SETTING_ECO3:
            return AppPHEVModel.EVSettingCurrentIndex
        default:
            console.error("Have not model left")
            break
        }
    }

    function setMyMenuCommand(data)
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            AppPHEVModel.phev_ecoCurrentIndex = data
            break
        case APPENUMS.E_EV_LEFT_ECO:
            AppPHEVModel.ecoCurrentIndex = data
            break
        case APPENUMS.E_EV_LEFT_SETTING:
            AppPHEVModel.settingCurrentIndex = data
            break
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            AppPHEVModel.chargeManCurrentIndex = data
            break
        case APPENUMS.E_EV_SETTING_ECO3:
            AppPHEVModel.EVSettingCurrentIndex = data
            break
        default:
            console.error("Have not model left")
            break
        }
    }

    function lsvCount(){
        var _count = 0;

        for(var i = 0; i < lsv.model.length; i ++){
            _count++
        }
        itemContentHeight = _count*lsv.delegateHeight //0
        return _count
    }

    function getContainSource(name){
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return "../components/subcomponent/phev/Eco/QHMI_PHEV_Eco_" + name + ".qml"
        case APPENUMS.E_EV_LEFT_ECO:
            return "../components/subcomponent/ev/Eco/QHMI_EV_Eco_" + name + ".qml"
        case APPENUMS.E_EV_LEFT_SETTING:
            return "../components/subcomponent/ev/Setting/QHMI_EV_Setting_" + name + ".qml"
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return "../components/subcomponent/ev/ChargeManagement/QHMI_EV_ChargeMan_" + name + ".qml"
        case APPENUMS.E_EV_SETTING_ECO3:
            return "../components/subcomponent/ev/Setting/QHMI_EV_Setting_" + name + ".qml"
        default:
            console.error("Have not contain source")
            break
        }
    }

    function initContainLeftIndex(){
        if(!AppPHEVModel.winterModeAvailable)
        {
            AppPHEVModel.settingCurrentIndex = 1
        }else
        {
            AppPHEVModel.settingCurrentIndex = 0
        }

        if(!AppPHEVModel.timeValid)
        {
            AppPHEVModel.chargeManCurrentIndex = 2
        }else if(0 === AppPHEVModel.vcuReady)
        {
            if(AppPHEVModel.naviExist && 1 !== AppPHEVModel.updateStatus)
            {
                AppPHEVModel.chargeManCurrentIndex = 1
            }else
            {
                AppPHEVModel.chargeManCurrentIndex = 2
            }
        }else
        {
            AppPHEVModel.chargeManCurrentIndex = 0
        }

        AppPHEVModel.ecoCurrentIndex = 0
        AppPHEVModel.isDeleteHistory = 0
//        AppPHEVModel.EVSettingCurrentIndex = 0

        lsv.currentIndex = getMyMenuCommand()
        lsvCount()
        console.log("1init AppPHEVModel.ecoCurrentIndex " + AppPHEVModel.ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " + AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
    }

    /********************** UI **********************/
    Q_ThemeImage{
        id: co_bg_list_tabline
        themeSource: defineModel.co_bg_list_tabline
        x: 373
    }

    ListView{
        id: lsv
        readonly property int delegateHeight: 108
        anchors.top: parent.top
        width: 375
        height: delegateHeight*5
        snapMode: ListView.SnapToItem; clip: true
        model: getModelLeft()
        cacheBuffer: delegateHeight*lsvCount()
        boundsBehavior: lsv.contentHeight <= ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds
        delegate:
            QEVDelegateLeft{
            id: delegateID
            btnWidth: 373
            anchors.left: parent.left; anchors.leftMargin: 0
            height: 108
            visible: model.modelData.itemVisible
            lineTopVisible: index === 0
            lineVisible: true
            forceFocus: getMyMenuCommand() === index && rootContainLeft.focus && (!AppPHEVModel.optMenuShow)
            dlgLabel: TranslationsModel.getDefineLocalize(model.modelData.label)
            isSelected: lsv.currentIndex === index
            mouseEnable: true
            onHeightChanged: {
                if(!visible) height = 0;
            }

            onReleased: {
                if (AppPHEVModel.leftType === APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT) {
                    if (index === 0 && (AppPHEVModel.vcuReady === 0)) {
                        showPopupVcuObcNotRdy();
                    }
                    else if (index === 3 && AppPHEVModel.obcReady === 0) {
                        showPopupVcuObcNotRdy();
                    }

                    else {
                        AppPHEVModel.previousIndex = lsv.currentIndex
                        lsv.currentIndex = index
                        setMyMenuCommand(index)
                        console.log("released: mymenuCommand " + getMyMenuCommand())
                        console.log("released: AppPHEVModel.ecoCurrentIndex " + AppPHEVModel.ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " +
                                     AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
                    }
                }else {
                    if(AppPHEVModel.leftType === APPENUMS.E_EV_SETTING_ECO3){
                        AppPHEVModel.focusArea = APPENUMS.E_FOCUS_LEFT_MENU
                    }
                    AppPHEVModel.previousIndex = lsv.currentIndex
                    lsv.currentIndex = index
                    setMyMenuCommand(index)
                    console.log("released: mymenuCommand " + getMyMenuCommand())
                    console.log("released: AppPHEVModel.ecoCurrentIndex " + AppPHEVModel.ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " +
                                AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
                }
            }
            onVisibleChanged: {
                if (AppPHEVModel.leftType === APPENUMS.E_EV_SETTING_ECO3) {
                    if(lsv.count > 0)
                    {
                        if(lsv.currentIndex === index && (lsv.model[index].itemVisible === false)){
                            for(var i = 0 ;  i < lsv.count; i ++){
                                if(i !== index && lsv.model[i].itemVisible){
                                    if(i <= lsv.count - 1){
                                        lsv.currentIndex = i
                                        return
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        onCurrentIndexChanged: {
            if(lsv.currentIndex >= 0)
                rootContainLeft.containSource = getContainSource(lsv.model[lsv.currentIndex].qmlSource)//requestRightContain(lsv.model[lsv.currentIndex].qmlSource)
            lsv.positionViewAtIndex(lsv.currentIndex, ListView.Contain)
        }
    }

    Q_StraightScrollBar {
        id: scrollbar
        anchors {
            top: lsv.top
            right: lsv.right
            rightMargin: 2
        }
        z: 10
        heightSet: ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
        listContentY:lsv.contentY
        listContentHeight:lsv.contentHeight
        listHeight: lsv.height
        visible: lsv.contentHeight > ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
    }

    Connections
    {
        target: AppPHEVModel
        onTimeValidChanged:
        {
            if((AppPHEVModel.chargeManCurrentIndex != 2) && (AppPHEVModel.chargeManCurrentIndex != 3))
            {
                if(!AppPHEVModel.timeValid)
                {
                    AppPHEVModel.chargeManCurrentIndex = 2
                }else if(0 === AppPHEVModel.vcuReady && AppPHEVModel.chargeManCurrentIndex == 0)
                {
                    if(AppPHEVModel.naviExist && 1 !== AppPHEVModel.updateStatus)
                    {
                        AppPHEVModel.chargeManCurrentIndex = 1
                    }else
                    {
                        AppPHEVModel.chargeManCurrentIndex = 2
                    }
                }else if(!AppPHEVModel.naviExist || (1 === AppPHEVModel.updateStatus) && AppPHEVModel.chargeManCurrentIndex == 1)
                {
                    AppPHEVModel.chargeManCurrentIndex = 0
                }

                lsv.currentIndex = getMyMenuCommand()
            }
        }

        onUpdateStatusChanged:
        {
            if(1 == AppPHEVModel.chargeManCurrentIndex && (!AppPHEVModel.naviExist || !AppPHEVModel.timeValid || (1 === AppPHEVModel.updateStatus)))
            {
                if(!AppPHEVModel.timeValid)
                {
                    AppPHEVModel.chargeManCurrentIndex = 2
                }else if(0 === AppPHEVModel.vcuReady)
                {
                    if(AppPHEVModel.naviExist && 1 !== AppPHEVModel.updateStatus)
                    {
                        AppPHEVModel.chargeManCurrentIndex = 1
                    }else
                    {
                        AppPHEVModel.chargeManCurrentIndex = 2
                    }
                }else
                {
                    AppPHEVModel.chargeManCurrentIndex = 0
                }
                lsv.currentIndex = getMyMenuCommand()
            }
        }

        onNaviExistChanged:
        {
            if(1 == AppPHEVModel.chargeManCurrentIndex && (!AppPHEVModel.naviExist || !AppPHEVModel.timeValid || (1 === AppPHEVModel.updateStatus)))
            {
                if(!AppPHEVModel.timeValid)
                {
                    AppPHEVModel.chargeManCurrentIndex = 2
                }else if(0 === AppPHEVModel.vcuReady)
                {
                    if(AppPHEVModel.naviExist && 1 !== AppPHEVModel.updateStatus)
                    {
                        AppPHEVModel.chargeManCurrentIndex = 1
                    }else
                    {
                        AppPHEVModel.chargeManCurrentIndex = 2
                    }
                }else
                {
                    AppPHEVModel.chargeManCurrentIndex = 0
                }
                lsv.currentIndex = getMyMenuCommand()
            }
        }
        onReCalculateIndexChanged:
        {
            if (AppPHEVModel.leftType === APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT && AppPHEVModel.reCalculateIndex === true )
            {
                initContainLeftIndex()
                AppPHEVModel.reCalculateIndex = false;
            }
        }
    }

    Connections
    {
        target: AppHomeModel
        onCurrentScreenChanged:
        {
            if(AppPHEVModel.isReloadCurrentIndex
                    && AppHomeModel.currentScreen >= HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN
                    && AppHomeModel.currentScreen <= HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
            {
                initContainLeftIndex()
            }
        }
    }

    Component.onCompleted: {
        if (AppPHEVModel.isReloadCurrentIndex)
        {
            initContainLeftIndex()
        }
        else
        {
            lsv.currentIndex = getMyMenuCommand()
            lsvCount()
            console.log("1 AppPHEVModel.ecoCurrentIndex " + AppPHEVModel.ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " + AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
        }
        AppPHEVModel.isReloadCurrentIndex = true
    }
}
