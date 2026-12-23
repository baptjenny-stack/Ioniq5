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
    property var temperatureValue: AppPHEVModel.climateScheUnitStr === "℃" ? AppPHEVModel.climateScheVal.toFixed(0)+AppPHEVModel.climateScheUnitStr
                                                                : AppPHEVModel.climateScheVal.toFixed(1) + AppPHEVModel.climateScheUnitStr

    property var frontDefogValue:  AppPHEVModel.climateDefrost ? "ON" : "OFF"
    /********************** FUNCTIONS **********************/

    function showPopupVcuObcNotRdy() {
        // show Popup Vehicle controller not ready
        AppPHEVModel.popupInfoText = "STR_SETTING_USM_POPUP_VEHICLE_CONNECTION_UNSTABLE"
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
    }

    function getMyMenuCommand()
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_EV_NEXT_DEPARTURE:
            return AppPHEVModel.nextDepartureCurrentIndex
        case APPENUMS.E_EV_SCHEDULED_CHARGING_SETTING:
            return AppPHEVModel.chargingSettingCurrentIndex
        case APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING:
            return AppPHEVModel.temperatureSettingCurrentIndex
        case APPENUMS.E_EV_SETTING_EV:
            return AppPHEVModel.EVSettingCurrentIndex
        default:
            console.error("Have not model left")
            break
        }
    }

    function setMyMenuCommand(data)
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_EV_NEXT_DEPARTURE:
            AppPHEVModel.nextDepartureCurrentIndex = data
            break
        case APPENUMS.E_EV_SCHEDULED_CHARGING_SETTING:
            AppPHEVModel.chargingSettingCurrentIndex = data
            break
        case APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING:
            AppPHEVModel.temperatureSettingCurrentIndex = data
            break
        case APPENUMS.E_EV_SETTING_EV:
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

    function initContainLeftIndex(){
        lsv.currentIndex = getMyMenuCommand()
        lsvCount()
    }


    /***********************MODEL****************************/

    ListModel{
        id: model
    }

    function createModel(data)
    {
        model.clear()
        for(var i=0;i<data.length;i++){
            model.append(data[i]);
        }
    }

    function getTimeTypeValue(data){
        var temp1 = data.isSet && data.clockHour < 31 && data.clockMin < 63 ? data.clockHour : "--"
        var temp2 =  data.isSet && data.clockHour < 31 && data.clockMin < 63 ? (data.clockMin < 10?"0"+data.clockMin:data.clockMin) : "--"
        var temp3 = data.isSet && data.clockHour < 31 && data.clockMin < 63 ? ((data.clockAmPm)? "AM" : "PM") : "--"
        return temp1 + ":" + temp2 + temp3
    }


    property var modeScheduledChargingSetting:
    [
        {lable: TranslationsModel.STR_EV_START, value : getTimeTypeValue(AppPHEVModel.tmpBegOffPeak)},
        {lable: TranslationsModel.STR_EV_END  , value : getTimeTypeValue(AppPHEVModel.tmpEndOffPeak)},
        {lable: "Off-peak time"               , value : ""                                          },
    ]

    property var modeNextDeparture:
    [
        {lable: "Departure time"                 , value : getTimeTypeValue(AppPHEVModel.tmpNextDprtTime)},
        {lable: TranslationsModel.STR_EV_REPEAT  , value : ""                                            },
    ]

    property var modeTargetTemperatureSetting:
    [
        {lable: "Temperature"    , value : temperatureValue },
        {lable: "Front defog"    , value : frontDefogValue  },
    ]
    property var modeEVSettingEco3:
    [
        {lable: TranslationsModel.STR_EV_STATE_OF_CHARGE_LIMIT      , value : ""},
        {lable: TranslationsModel.STR_EV_CHARGING_CURRENT           , value : ""},
        {lable: TranslationsModel.STR_EV_WINTER_MODE                , value : ""},
    ]



    /********************** UI **********************/

    Q_ThemeImage{
        id:list_bg
        themeSource: defineModel.co_split_bg
        anchors.fill: lsv
    }

    ListView{
        id: lsv
        readonly property int delegateHeight: 108
        anchors.top: parent.top
        width: APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING == AppPHEVModel.leftType ?  639   : 375
        height: delegateHeight*5
        snapMode: ListView.SnapToItem
        clip: true
        model: model
        cacheBuffer: delegateHeight*lsvCount()
        boundsBehavior: lsv.contentHeight <= ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds
        delegate:
            QEVDelegateLeft{
            id: delegateID
            btnWidth: APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING == AppPHEVModel.leftType ?  639   : 375
            anchors.left: parent.left
            anchors.leftMargin: 0
            height: 108
            forceFocus: getMyMenuCommand() === index && (!AppPHEVModel.optMenuShow)
            dlgLabel: lable
            dlgValue: value
            isSelected: lsv.currentIndex == index
            leftImages: APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING == AppPHEVModel.leftType ?  [defineModel.co_btn_bg_list_t2_108_s,defineModel.co_btn_bg_list_t2_108_s, defineModel.co_btn_bg_list_t2_108_p,""] : [defineModel.co_btn_bg_list_s_108_s, defineModel.co_btn_bg_list_s_108_s, defineModel.co_btn_bg_list_s_108_p]
            lineTopVisible: index === 0
            lineVisible: true
            onReleased: {
                AppPHEVModel.previousIndex = lsv.currentIndex
                lsv.currentIndex = index
                setMyMenuCommand(index)
            }
        }
    }


    Q_ThemeImage{
        id: co_bg_list_tabline
        themeSource: defineModel.co_bg_list_tabline
        anchors.right: lsv.right
        anchors.top: lsv.top
    }

    Q_StraightScrollBar {
        id: scrollbar
        anchors {
            top: lsv.top
            right: lsv.right
        }
        z: 10
        heightSet: ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
        listContentY:lsv.contentY
        listContentHeight:lsv.contentHeight
        listHeight: lsv.height
        visible: lsv.contentHeight > ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
    }

    Component.onCompleted: {

        switch(AppPHEVModel.leftType){
        case APPENUMS.E_EV_NEXT_DEPARTURE:
            createModel(modeNextDeparture)
            break
        case APPENUMS.E_EV_SCHEDULED_CHARGING_SETTING:
            createModel(modeScheduledChargingSetting)
            break
        case APPENUMS.E_EV_TARGET_TEMPERATURE_SETTING:
            createModel(modeTargetTemperatureSetting)
            break
        case APPENUMS.E_EV_SETTING_EV:
            createModel(modeEVSettingEco3)
            break
        default:
            break
        }

        if (AppPHEVModel.isReloadCurrentIndex)
        {
            initContainLeftIndex()
        }
        else
        {
            lsv.currentIndex = getMyMenuCommand()
            lsvCount()
        }
        AppPHEVModel.isReloadCurrentIndex = true
    }
}
