import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0
import QtGraphicalEffects 1.0
import AppHome_Enum         1.0

QItem{
    id: idBarEco3
    width: ischarging ? (isWideScreen ? 1299 : 1130) : (isWideScreen ? 1343 : 1180)
    height: ischarging ? 237 : 180
    property bool isDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property alias percentBatterry: percentBatterry
    property alias labelSoure: powerClassification.text

    property alias timeProperty1   : limit.time1
    property alias timeProperty2   : limit.time2
    property alias lableProperty1  : limit.lable1
    property alias lableProperty2  : limit.lable2

    property int perNumber
    property int distanceNumber
    property int percentBat: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel : 0
    property bool press_state: false
    property alias  btnWidth: idBarEco3.width
    property bool _isUseWideScreenProperty: true
    property bool isWideScreen: idBarEco3._isUseWideScreenProperty ? (AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH) : false
    property bool ischarging: false
    property bool isFastCharge: false
    property bool isV2G: false
    property bool isMouseEnable: false
    property int widthbat: ischarging ? (isWideScreen ? 1299 : 1130)
                                      : (isWideScreen ? 1083 : 920)
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC
    property bool isOverlapping: checkOverlapping()
    //Status not charging
    QText{
        id: powerClassification
        fontSize: ConstantModel.FONT_SIZE_26
        width: 220
        visible: !ischarging
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 86
            left: parent.left
        }
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
    }

    Q_Theme3Or1ImageCustoms{
        id: background_image
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bg : defineModel.ev_charging_bg_s
        imagePattern: "ev/ev_charging_bg"
        visible: !ischarging
        use3image: isKMC
        anchors.top: parent.top
        anchors.topMargin: 72
        anchors.left: parent.left
        anchors.leftMargin: 260
        width: widthbat
    }

    Q_Theme3Or1ImageCustoms{
        id: batterryToTarget
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bar_g : defineModel.ev_charging_bar_g_s
        imagePattern: "ev/ev_charging_bar_g"
        use3image: isKMC
        hideLeft: (perNumber > percentBat)
        visible: ((perNumber > percentBat) && (percentBat > 0) && !ischarging)
        anchors.top: percentBatterry.top
        anchors.left: percentBatterry.right
        width:(perNumber - percentBat)* background_image.width/100
    }

    Q_Theme3Or1ImageCustoms{
        id: percentBatterry
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bar_b : defineModel.ev_charging_bar_b_s
        imagePattern: "ev/ev_charging_bar_b"
        use3image: isKMC
        hideRight: (perNumber > percentBat)
        visible: (percentBat > 0) && !ischarging
        anchors.top: background_image.top
        anchors.left: background_image.left
        width: (perNumber > 0) ? (percentBat >= 100 ? (widthbat)
                                                    : (widthbat * percentBat/100 ))
                               : 0
    }

    Q_ThemeImage{
        id: background_image_cover
        themeSource: isWideScreen ? defineModel.ev_charging_bg_cover : defineModel.ev_charging_bg_cover_s
        visible: !isKMC && !ischarging
        anchors.top: parent.top
        anchors.topMargin: 72
        anchors.left: parent.left
        anchors.leftMargin: 260
        width: widthbat
    }

    Q_ThemeImage{
        id: ev_charging_bar_flow_02
        visible: !isKMC  && !ischarging
        themeSource: defineModel.ev_charging_bar_flow_02
        anchors.top: percentBatterry.top
        anchors.right: percentBatterry.right
        width:  percentBatterry.width
    }

    QText{
        id:progress_Text_left
//        visible: percentBatterry.width < 110
        font.pixelSize: 24
        visible: !ischarging
        width: 65
        color: isDayGui ? "#ffffff" : "#b6c1c8"
        text: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel + "%" : "---%"
        anchors{
            verticalCenter: percentBatterry.top
            verticalCenterOffset: 15
            left:percentBatterry.left
            leftMargin: 12
        }
    }

    //Status charging
    QText{
        id: powerClassification_charging
        fontSize: 36
        width: 600
        text: labelSoure
        visible: ischarging
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 25
            left: parent.left
        }
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.NoWrap
        onTextChanged: {
            powerClassification.fontSize = Qt.binding(function() {return 36;})
            powerClassification.maximumLineCount = Qt.binding(function() {return 1;})
            powerClassification.wrapMode = Qt.binding(function() {return Text.NoWrap;})
            if(contentWidth > powerClassification.width){
                powerClassification.fontSize = Qt.binding(function() {return 26;})
            }if (contentWidth > powerClassification.width){
                powerClassification.maximumLineCount = Qt.binding(function() {return -1;})
                powerClassification.wrapMode = Qt.binding(function() {return Text.WordWrap;})
            }
        }
        Component.onCompleted: {
            powerClassification.fontSize = Qt.binding(function() {return 36;})
            powerClassification.maximumLineCount = Qt.binding(function() {return 1;})
            powerClassification.wrapMode = Qt.binding(function() {return Text.NoWrap;})
            if(contentWidth > powerClassification.width){
                powerClassification.fontSize = Qt.binding(function() {return 26;})
            }if (contentWidth > powerClassification.width){
                powerClassification.wrapMode = Qt.binding(function() {return Text.WordWrap;})
                powerClassification.maximumLineCount = Qt.binding(function() {return -1;})
            }
        }
    }

    Q_Theme3Or1ImageCustoms{
        id: background_image_charging
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bg_01 : defineModel.ev_charging_bg_01_s
        imagePattern: "ev/ev_charging_bg_01"
        visible: ischarging
        use3image: isKMC
        anchors.top: parent.top
        anchors.topMargin: 111
        anchors.left: parent.left
        width: widthbat
    }

    Q_Theme3Or1ImageCustoms{
        id: percentBatterry_charging
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bar_02 : defineModel.ev_charging_bar_02_s
        visible: (percentBat > 0) && !isKMC && ischarging
        anchors.top: parent.top
        anchors.topMargin: 111
        anchors.left: parent.left
        width: (perNumber > 0) ? (percentBat >= 100 ? (widthbat - ev_charging_bar_flow_01.width)
                                                    : ((widthbat * percentBat/100 > ev_charging_bar_flow_01.width) ? (widthbat * percentBat/100 - ev_charging_bar_flow_01.width) : 0))
                               : 0
        onWidthChanged: {
            isOverlapping = Qt.binding(function() {return checkOverlapping()})
        }
    }

    Q_ThemeImage{
        id: background_image_cover_charging
        themeSource: isWideScreen ? defineModel.ev_charging_bg_cover_01 : defineModel.ev_charging_bg_cover_01_s
        visible: !isKMC && ischarging
        anchors.top: parent.top
        anchors.topMargin: 111
        anchors.left: parent.left
        width: widthbat
    }

    Q_ThemeImage{
        id: ev_charging_bar_flow_01
        visible: ischarging && !isKMC
        themeSource: defineModel.ev_charging_bar_flow_01
        anchors.top: percentBatterry_charging.top
        anchors.left: percentBatterry_charging.right
        width: 32
        height: 48
    }

    Q_ThemeImage{
        id: ev_charging_bar_flow_03
        visible: ischarging && !isKMC
        themeSource: defineModel.ev_charging_bar_flow_03
        anchors.top: percentBatterry_charging.top
        anchors.right: percentBatterry_charging.right
        width: percentBatterry_charging.width >= 230 ? sourceSize.width : percentBatterry_charging.width
    }

    QCustom3Or1Image{
        id: percentBatterry_chargingKMC
        imagePattern: "ev/ev_charging_bar_03"
        use3image: true
        visible: (percentBat > 0) && ischarging && isKMC
        anchors.top: background_image_charging.top
        anchors.left: background_image_charging.left
        width: (perNumber > 0) ? (widthbat * percentBat/100) > 30 ? widthbat * percentBat/100 : 30
                               : 0
    }

    QCustom3Or1Image{
        id: ev_charging_flow_bg
//        use3image: isKMC
        visible: ((perNumber > percentBat) && (percentBat > 0) && ischarging)
        imagePattern: "ev/ev_charging_flow_bg"
        soureceSingleImage:defineModel.ev_charging_flow_bg
        anchors.verticalCenter: isKMC ? percentBatterry_chargingKMC.verticalCenter : percentBatterry_charging.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: percentBat * background_image_charging.width/100
        width:(perNumber - percentBat) * background_image_charging.width/100
    }

    QText{
        id:progress_Text_charging_right
//        visible: percentBatterry.width < 110
        font.pixelSize: 24
        lineHeight: 30
        visible: ischarging && !progress_Text_charging_left.visible
        width: 65
        color: isDayGui ? "#ffffff" : "#b6c1c8"
        text: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel + "%" : "---%"
        anchors{
            verticalCenter: percentBatterry_charging.top
            verticalCenterOffset: 24
            right: percentBatterry_charging.right
        }
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignRight

    }

    QText{
        id:progress_Text_charging_left
        font.pixelSize: 24
        lineHeight: 30
        visible: ischarging && (percentBatterry_charging.width < (65 + 9)) //currentSOC_bar.width < (width + leftMargin)
        width: 65
        color: isDayGui ? "#ffffff" : "#b6c1c8"
        text: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel + "%" : "---%"
        anchors{
            verticalCenter: percentBatterry_charging.top
            verticalCenterOffset: 24
            left: percentBatterry_charging.left
            leftMargin: 9
        }
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft

    }

//    Glow {
//        anchors.fill: ischarging ? progress_Text_charging_left.visible ? progress_Text_charging_left : progress_Text_charging_right
//                                 : progress_Text_left
//        visible: !isKMC
//        radius: 2
//        samples: 5
//        color: isDayGui ? "#004d70" : "#161618"
//        source: ischarging ? progress_Text_charging_left.visible ? progress_Text_charging_left : progress_Text_charging_right
//        : progress_Text_left
//        spread: 1.0
//    }

    onPerNumberChanged: {
        limit.valueptr = Qt.binding(function() { return (perNumber - 50)/10 })
    }

    QEVSlidebarStyle2Eco3{
        id: limit
        valueptr: (perNumber - 50)/10
        anchors.top : ischarging ? background_image_charging.verticalCenter : background_image.verticalCenter
        anchors.topMargin: root.isCharging ? -89 : -87
        anchors.right: ischarging ? background_image_charging.right : background_image.right
        anchors.rightMargin: -54
        useWideScreenPro: idBarEco3._isUseWideScreenProperty
        width: widthbat / 2 + 108
        isCharging: root.isCharging
        onSignalSavedata:
        {
            if (isFastCharge)
            {
                if ((valueptr*10 + 50) !== AppPHEVModel.batChgLvlFast)
                {
                    if(!AppPHEVModel.settingTargetSOCCondition(valueptr*10 + 50)){
                        limit.valueptr = (perNumber - 50)/10
                        return
                    }
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_DC_CHARGER_TARGET_SOC_ENERGE_INFO)
//                    visibleLoadingIcon = true
                    idBarEco3.isMouseEnable = true
                    AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_FAST, valueptr*10 + 50);
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_FAST
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                }
            }
            else {
                if ((valueptr*10 + 50) !== AppPHEVModel.batChgLvlNormal)
                {
                    if(!AppPHEVModel.settingTargetSOCCondition(valueptr*10 + 50)){
                        limit.valueptr = (perNumber - 50)/10
                        return
                    }
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_AC_CHARGER_TARGET_SOC_ENERGE_INFO)
//                    visibleLoadingIcon = true
                    idBarEco3.isMouseEnable = true
                    AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_NORMAL, valueptr*10 + 50);
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM
                    AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_SETTING_NORMAL
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                }
            }
        }
        round_icon_image.onXChanged: {
            isOverlapping = Qt.binding(function() {return checkOverlapping()})
        }
    }

    function finishCurrentAction(){
        switch(AppPHEVModel.currentAction)
        {
        case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SCHEDULING_OFFPEAK_TIME_SET ){
                    //20170617001_Add Begin: hide status bar when popup is showing
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SAVED)
                }
            }
            else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                limit.valueptr = (perNumber - 50)/10
                AppPHEVModel.clearTempSettings()
            }
            break
        case APPENUMS.E_USER_ACTION_RESET_DRIVING_HISTORY:
            if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_DELETED)
            }
            break;

        default:
            break
        }
    }


    function updateWhenOverlapping() {
        if (isOverlapping){
            progress_Text_charging_right.anchors.right = Qt.binding(function() {return undefined})
            progress_Text_charging_right.x = Qt.binding( function() {return (limit.x + limit.getPtrX() - 9 - progress_Text_charging_right.width)})
        }
        else{
            progress_Text_charging_right.anchors.right = Qt.binding(function() {return percentBatterry_charging.right})
        }
    }

    function checkOverlapping(){
        return !(((percentBatterry_charging.x + percentBatterry_charging.width + 9) < (limit.x + limit.round_icon_image.x)) || ((percentBatterry_charging.x + percentBatterry_charging.width - progress_Text_charging_right.width > limit.x + limit.round_icon_image.x + limit.round_icon_image.width)))
    }

    onIsOverlappingChanged: {
        updateWhenOverlapping()
    }

    Connections{
        target: AppPHEVModel
        onCurrentActionCompleted:{
            console.log("4 onCurrentActionCompleted: ",result)
//            limit.visibleLoadingIcon = false
            idBarEco3.isMouseEnable = false
            idBarEco3.finishCurrentAction()
        }
    }

}
