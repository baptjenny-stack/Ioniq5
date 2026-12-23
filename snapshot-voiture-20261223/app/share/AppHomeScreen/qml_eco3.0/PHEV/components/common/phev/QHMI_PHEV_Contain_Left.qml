import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import QtGraphicalEffects   1.0
import "../../../components/common"
import "../../../components/common/ev"
import "../../../components/"

Item {
    id: rootContainLeft
    property real itemContentY: lsv.contentY
    property real itemContentHeight: 0
    property real itemHeight: lsv.height
    property int  listCount: lsvCount()
//    property string currentRightQml: getRightQml()
    property string containSource:  ""

    /********************** CONECTION **********************/


    /********************** SIGNALS **********************/

    signal requestRightContain(var sourcePath)
    signal requestRightContainReload(var sourcePath)

    /********************** FUNCTIONS **********************/

    function getModelLeft(){
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return AppPHEVModel.phev_ecoModel
        case APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.phev_chargeManModel
        default:
            console.error("Have not model left")
            break
        }

    }

    function getMyMenuCommand()
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return AppPHEVModel.phev_ecoCurrentIndex
        case APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.chargeManCurrentIndex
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
        case APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT:
            AppPHEVModel.chargeManCurrentIndex = data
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
        case APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT:
            console.log("../components/subcomponent/phev/ChargeManagement/QHMI_PHEV_ChargeMan_" + name + ".qml")
            return "../components/subcomponent/phev/ChargeManagement/QHMI_PHEV_ChargeMan_" + name + ".qml"
        default:
            console.error("Have not contain source")
            break
        }
    }

    function initContainLeftIndex(){
        if(!AppPHEVModel.timeValid || (0 === AppPHEVModel.HcuRdy))
        {
            if(0 === AppPHEVModel.obcReady)
            {
                if(AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_SCHEDULING_MAIN)
                {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
                }
            }else
            {
                AppPHEVModel.chargeManCurrentIndex = 1
            }
        }else
        {
            AppPHEVModel.chargeManCurrentIndex = 0
        }
        AppPHEVModel.phev_ecoCurrentIndex = 0
        AppPHEVModel.isDeleteHistory = 0

        lsv.currentIndex = getMyMenuCommand()
        lsvCount()
        console.log("1 AppPHEVModel.phev_ecoCurrentIndex " + AppPHEVModel.phev_ecoCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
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
        snapMode: ListView.SnapToItem
        clip: true
        model: getModelLeft()
        cacheBuffer: delegateHeight*lsvCount()
        boundsBehavior: Flickable.StopAtBounds
        delegate:
            QEVDelegateLeft{
            id: delegateID
            btnWidth: 373
            anchors.left: parent.left; anchors.leftMargin: 0
            height: 108
            visible: true
            lineTopVisible: index === 0
            lineVisible: true
            forceFocus: getMyMenuCommand() == index && rootContainLeft.focus && (!AppPHEVModel.optMenuShow)
            dlgLabel: TranslationsModel.getDefineLocalize(model.modelData.label)
            isSelected: lsv.currentIndex == index
            mouseEnable: (AppPHEVModel.leftType === APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT
                          && (index === 0 && !AppPHEVModel.timeValid)) ? false : true
//            onVisibleChanged: {
//                delegateID.height = delegateID.visible ? 108 : 0
//            }
            onHeightChanged: {
                if(!visible) height = 0;
            }

            onReleased: {
                if ( AppPHEVModel.leftType === APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT && AppPHEVModel.HcuRdy === 0 && index === 0) {
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
                else if (AppPHEVModel.leftType === APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT && AppPHEVModel.obcReady === 0 && index === 1) {
                    AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
                else {
                    lsv.currentIndex = index
                    setMyMenuCommand(index)
                    console.log("released: mymenuCommand " + getMyMenuCommand())
                    console.log("released: AppPHEVModel.phev_ecoCurrentIndex " + AppPHEVModel.phev_ecoCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
                }
            }
        }

        onCurrentIndexChanged: {
            if(lsv.currentIndex >= 0)
                rootContainLeft.containSource = getContainSource(lsv.model[lsv.currentIndex].qmlSource)//requestRightContain(lsv.model[lsv.currentIndex].qmlSource)
            lsv.positionViewAtIndex(lsv.currentIndex, ListView.Contain)
        }
    }

    Connections
    {
        target: AppPHEVModel
        onTimeValidChanged:
        {
            if(!AppPHEVModel.timeValid && AppPHEVModel.chargeManCurrentIndex == 0)
            {
                if(0 === AppPHEVModel.obcReady)
                {
                    if(AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_SCHEDULING_MAIN)
                    {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
                    }
                }else
                {
                    AppPHEVModel.chargeManCurrentIndex = 1
                    lsv.currentIndex = getMyMenuCommand()
                }
            }
        }
        onReCalculateIndexChanged:
        {
            if (AppPHEVModel.leftType === APPENUMS.E_PHEV_LEFT_CHARGE_MANAGEMENT && AppPHEVModel.reCalculateIndex === true )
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
            console.log("1 AppPHEVModel.phev_ecoCurrentIndex " + AppPHEVModel.phev_ecoCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex)
        }
        AppPHEVModel.isReloadCurrentIndex = true
    }
}
