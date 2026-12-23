import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS        1.0
import "../component/common"
import "../component"

Item {
    id: idClimateAppMain
    width: 640
    height: 630

//    Q_ThemeImage {
//        themeSource: defineModel.clm_bg_list_bg
//    }
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool datcOption1: appClimateModel.datcOption1 != 0xFF
    property bool datcOption3: appClimateModel.datcOption3 != 0xFF
    property bool datcOption5: appClimateModel.datcOption5 != 0xF
    property bool visibleWasherFluid: !datcOption3 ? false : appClimateModel.datcOption3WshFluid == 1
    property bool visibleAutoDehumidify: !datcOption3 ? false : appClimateModel.datcoption3AutoDehumidify == 1
    property bool visibleSmartVentialtion: !datcOption1 ? false : appClimateModel.datcOption1SmartVent == 1
    property bool visibleDefogDefrost: !datcOption3 ? false : appClimateModel.datcOption3DefoggingLogic == 1
    property bool visibleAutoDefog: !datcOption1 ? false : appClimateModel.datcOption1Ads == 1
    property bool visiblebtnSeatHeating: (appClimateModel.seatHeatingValue >= 1 && appClimateModel.seatHeatingValue <= 8) && appClimateModel.seatHeatingValue != 5 && appClimateModel.seatHeatingValue != 8 // Only for Front and not support when value is 5 and 8
    property bool visibleRearSeatHeating: (appClimateModel.rearSeatHeatingVal >= 1 && appClimateModel.rearSeatHeatingVal <= 5)
    property bool visibleAutoDry: !datcOption5 ? false : appClimateModel.datcOption5AutoDry == 1
    property bool visibleLockRearClimateControl: appClimateModel.isRearClimateShow || (!datcOption1 ? false : appClimateModel.datcOption1RearLock == 0x01)

    //property bool visibleRearClimateControl: (!datcOption1 && !datcOption3) ? false : appClimateModel.vehicleMode == 2
    property bool visibleRearClimateControl: false
    property bool isRearClimateScn: true

    property bool visibleTunnel: appClimateModel.visibleTunnel
    property bool showRecirculateAir: visibleWasherFluid || visibleTunnel
    property bool showDividedLine: visibleAutoDehumidify || visibleSmartVentialtion || visibleDefogDefrost || visibleAutoDefog || visibleIndirectVent
    property bool visibleIndirectVent: appClimateModel.visibleIndirectionVent
    property bool visibleWheelWarmer: appClimateModel.visibleSteeringWheelWarmer
    property bool visibleDrvSeatWarmer: appClimateModel.visibleSeatWarmer
    property bool showAutoControl: visibleWheelWarmer || visibleDrvSeatWarmer

    property var modelList: [
        //Lock Rear climate
        {idx: 0,   itemVisible: visibleLockRearClimateControl,  itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_CLIMATE_FEATURES_LOCK_REAR_CLIMATE_CONTROLS},
        {idx: 1,   itemVisible: visibleAutoDry,                 itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_AUTOMATIC_DRY},
        {idx: 2,   itemVisible: visibleAutoDehumidify,          itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_AUTOMATIC_VENTILATION_AUTO_DEHUMIDIFY},
        {idx: 3,   itemVisible: visibleSmartVentialtion,        itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_AUTOMATIC_VENTILATION_SMART_VENTILATION},
        {idx: 4,   itemVisible: visibleDefogDefrost,            itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_DEFOG_DEFROST_OPTIONS_DEFOG_DEFROST},
        {idx: 5,   itemVisible: visibleAutoDefog,               itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_DEFOG_DEFROST_OPTIONS_AUTO_DEFOG},
        {idx: 6,   itemVisible: visibleIndirectVent,            itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_CLIMATE_FEATURES_INDIRECT_VENTILATION},
        //Internal air circulation
        {idx: 7,   itemVisible: showRecirculateAir,             itemEnable: false, itemActive: true,  isCheckbox: false,  label: TranslationsModel.STR_SETTING_USM_CLIMATE_RECIRCULATE_AIR},
        {idx: 8,   itemVisible: visibleWasherFluid,             itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_CLIMATE_ACTIVATE_UPON_WASHER_FLUID_USE},
        {idx: 9,   itemVisible: visibleTunnel,                  itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_AUTOMATIC_CONTROL_BEFORE_TUNNEL_ENTRY},
        //Heating menu
        {idx: 10,  itemVisible: showAutoControl,                itemEnable: false, itemActive: true,  isCheckbox: false,  label: TranslationsModel.STR_SETTING_USM_HEATED_VENTILATED_FEATURES_AUTO_COMFORT_CONTROL_3RD},
        {idx: 11,  itemVisible: visibleWheelWarmer,             itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_PREVIOUS_FUNC_AUTO_START_STEERTING_WARM},
        {idx: 12,  itemVisible: visibleDrvSeatWarmer,           itemEnable: true , itemActive: true,  isCheckbox: true,   label: TranslationsModel.STR_SETTING_USM_PREVIOUS_FUNC_AUTO_START_SEAT_WARM_VENT},
    ]

    function createModel()
    {
        mod.clear()
        for(var i = 0; i < modelList.length; i++)
        {
            if(modelList[i].itemVisible)
            {
                mod.append(modelList[i])
            }
        }
    }

    function getFrontSeatLabel(val){
        var label = TranslationsModel.STR_HOME_FRONT_HEAT_VENTILATION
        switch (val) {
        case 1:
        case 3:
        case 5:
        case 8:
            label = TranslationsModel.STR_HOME_FRONT_HEAT_VENTILATION
            break;
        case 2:
        case 4:
        case 6:
            label = TranslationsModel.STR_HOME_FRONT_HEAT
            break;
        case 7:
            label = TranslationsModel.STR_HOME_FRONT_VENTILATION
            break;
        default:
            label = TranslationsModel.STR_HOME_FRONT_HEAT_VENTILATION
            break;
        }
        return label;
    }
    function getRearSeatLabel(val){
        var label = TranslationsModel.STR_HOME_REAR_HEAT_VENTILATION
        switch (val) {
        case 1:
        case 3:
            label = TranslationsModel.STR_HOME_REAR_HEAT_VENTILATION
            break;
        case 2:
        case 4:
            label = TranslationsModel.STR_HOME_REAR_HEAT
            break;
        case 5:
            label = TranslationsModel.STR_HOME_REAR_VENTILATION
            break;
        default:
            label = TranslationsModel.STR_HOME_REAR_HEAT_VENTILATION
            break;
        }
        return label;
    }
    function countBtnShow(){
        var btn1 = btnArea.visible ? 1 : 0
        var btn2 = btnSeatHeating.visible ? 1 : 0
        var btn3 = btnRearSeatHeating.visible ? 1 : 0
        return btn1 + btn2 + btn3
    }

    MouseArea{
        anchors.fill: parent
        onPressed: {
            if(AppHomeModel.isOnScrShowing){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_ALL_POPUP)
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            }
        }
    }

    Connections{
        target: appClimateModel
        onSignalAnimationScr: {
            right_left_animation.startAnimation()
        }
    } //connection

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }

    Item {
        id: contentArea
        anchors.fill: parent

        ListModel {
            id: mod
        }

        Item {
            id: titleClmSetting
            width: parent.width
            height: 90
            y: 0
            Q_ThemeImage {
                id: titleBg
                height: 90
                width: 638
                anchors.right: parent.right
                themeSource: defineModel.clm_bg_list_title
            }
            Text {
                id: titleText
                text: TranslationsModel.STR_CLIMATE_MENU_CLIMATE_SETTING_2ND
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                font.pixelSize: 42
                font.family: "HKMC_FONT_B"
            }
        }

        //Show when no have menu in setting
        Q_ThemeImage {
            id: imgBgNosetting
            width: 640
            height: 540
            anchors {
                right: parent.right
                top: titleClmSetting.bottom
            }
            themeSource: defineModel.clm_bg_def
            visible: lv.count == 0 //No have setting item in listview
        }

        Q_ThemeImage {
            id: left_line
            height: parent.height
            x: 0
            themeSource: defineModel.clm_bg_line
        }

        Q_ThemeImage {
            id: title_line
            x: 0
            width: parent.width
            y: 90
            themeSource: defineModel.co_bg_list_line_m
            fillMode: Image.TileHorizontally
        }

        Q_ListViewForClmSetting {
            id: lv
            model: mod
            width: parent.width
            height: 108*(5- countBtnShow())
            y: 90
            interactive: lv.contentHeight > (108*(5- countBtnShow()))
            itemState:[
                appClimateModel.isRearLock == 2,
                appClimateModel.autoDry == 2,
                appClimateModel.autoDehumidify == 2,
                appClimateModel.smartVentOnOffStatus == 1,
                appClimateModel.defoggingLogicOnOff == 2,
                appClimateModel.autoDefSystemStatus == 1,
                appClimateModel.indirectionVentilation == 2,
                -1, // title
                appClimateModel.washerFluidOnOff == 2,
                appClimateModel.enteringTunnels == 2,
                -1, //title
                appClimateModel.steeringWheelWarmer == 2,
                appClimateModel.seatWarmer == 2,
            ]
            onNotifyInteractItem: {
                if(AppHomeModel.isOnScrShowing){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_ALL_POPUP)
                }
                if(appClimateModel.flagClmSetting == false){
                    switch(id){
                    case 0:
                        if(appClimateModel.isRearLock == 2){
                            appClimateModel.setUserIsRearLock(1);
                        }else{
                            appClimateModel.setUserIsRearLock(2);
                        }
                        break;
                    case 1:
                        if(appClimateModel.autoDry == 2){
                            appClimateModel.setUserAutoDry(1);
                        }else{
                            appClimateModel.setUserAutoDry(2);
                        }
                        break;
                    case 2:
                        if(appClimateModel.autoDehumidify == 2){
                            appClimateModel.setUserAutoDehumidify(1);
                        }else{
                            appClimateModel.setUserAutoDehumidify(2);
                        }
                        break;
                    case 3:
                        if(appClimateModel.smartVentOnOffStatus == 1){
                            appClimateModel.setUserSmartVentOnOffStatus(0);
                        }else{
                            appClimateModel.setUserSmartVentOnOffStatus(1);
                        }
                        break;
                    case 4:
                        if(appClimateModel.defoggingLogicOnOff == 2){
                            appClimateModel.setUserDefoggingLogicOnOff(1);
                        }else{
                            appClimateModel.setUserDefoggingLogicOnOff(2);
                        }
                        break;
                    case 5:
                        if(appClimateModel.autoDefSystemStatus == 1){
                            appClimateModel.setUserAutoDefSystemStatus(0);
                        }else{
                            appClimateModel.setUserAutoDefSystemStatus(1);
                        }
                        break;
                    case 6:
                        if(appClimateModel.indirectionVentilation == 2){
                            //appClimateModel.setCanIndirectionVent(1)
                            appClimateModel.indirectionVentilation = 1
                        } else {
                            appClimateModel.indirectionVentilation = 2
                        }
                        break;
                    case 8:
                        if(appClimateModel.washerFluidOnOff == 2){
                            appClimateModel.setUserWasherFluidOnOff(1);
                        }else{
                            appClimateModel.setUserWasherFluidOnOff(2);
                        }
                        break;
                    case 9:
                        if(appClimateModel.enteringTunnels == 2){
                            appClimateModel.enteringTunnels = 1
                        } else {
                            appClimateModel.enteringTunnels = 2
                            //appClimateModel.setCanEnteringTunnel(2)
                        }

                        break;
                    case 11:
                        if(appClimateModel.steeringWheelWarmer == 2){
                            appClimateModel.setCanSteeringWheelWarmer(1)
                        } else {
                            appClimateModel.setCanSteeringWheelWarmer(2)
                        }
                        break;
                    case 12:
                        if(appClimateModel.seatWarmer == 2){
                            appClimateModel.setCanSeatWarmer(1)
                        } else {
                            appClimateModel.setCanSeatWarmer(2)
                        }
                        break;
                    default:
                        break;
                    }
                }
            }
        }

        Item {
            id: btnArea
            width: 640
            height: 108
            anchors {
                left: parent.left
                bottom: btnSeatHeating.visible ? btnSeatHeating.top : (btnRearSeatHeating.visible ? btnRearSeatHeating.top : parent.bottom)
                bottomMargin: 0
            }
            visible: visibleRearClimateControl
            QHMI_Button_new {
                id: rear_clm_btn
                btnHeight: 78
                btnWidth: 614
                anchors {
                    left: parent.left ; leftMargin: 13
                    top: parent.top ; topMargin: 15
                }
                icons: ["","",""]
                leftImages: ["image://AppHomeScreen/general/co_btn_bottom_l_n.png", "image://AppHomeScreen/general/co_btn_bottom_l_p.png"]
                middleImages: ["image://AppHomeScreen/general/co_btn_bottom_m_n.png", "image://AppHomeScreen/general/co_btn_bottom_m_p.png"]
                rightImages: ["image://AppHomeScreen/general/co_btn_bottom_r_n.png", "image://AppHomeScreen/general/co_btn_bottom_r_p.png"]
                label: isRearClimateScn? TranslationsModel.STR_CLIMATE_FRONT_CLIMATE_BUTTON : TranslationsModel.STR_CLIMETE_REAR_CLIMATE_CONTROL_TITME
                txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                labelSize: ConstantModel.FONT_SIZE_36
                btnDisable: false
                onButtonClicked: {
                    if(AppHomeModel.isOnScrShowing){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_ALL_POPUP)
                    }
                    if(isRearClimateScn){
                        //AppHomeEngine.activateHvac(1)
                        AppHomeEngine.showFrontClimateControlScreen()
                    }
                    else
                    {
                        AppHomeEngine.showRearClimateControlScreen()
                    }
                }
            }
        }

        //Front Seat Heating button:
        Item {
            id: btnSeatHeating
            width: 640
            height: 108
            anchors {
                left: parent.left
                bottom: btnRearSeatHeating.visible ? btnRearSeatHeating.bottom : parent.bottom
                bottomMargin: btnRearSeatHeating.visible ? 108 : 0
            }
            visible: visiblebtnSeatHeating
            QHMI_Button_new {
                btnHeight: 78
                btnWidth: 614
                anchors {
                    left: parent.left;   leftMargin: 13
                    top: parent.top ;     topMargin: 15
                }
                icons: ["","",""]
                leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
                middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
                rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
                label: getFrontSeatLabel(appClimateModel.seatHeatingValue)
                txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                labelSize: ConstantModel.FONT_SIZE_36
                onButtonClicked: {
                    if(AppHomeModel.isOnScrShowing){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_ALL_POPUP)
                    }
                    AppHomeEngine.requestShowSeatHeating()
                }
            }
        }

        //Rear Seat Heating button:
        Item {
            id: btnRearSeatHeating
            width: 640
            height: 108
            anchors {
                left: parent.left
                bottom: parent.bottom
            }
            visible: visibleRearSeatHeating
            QHMI_Button_new {
                btnHeight: 78
                btnWidth: 614
                anchors {
                    left: parent.left;   leftMargin: 13
                    top: parent.top ;     topMargin: 15
                }
                icons: ["","",""]
                leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
                middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
                rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
                label: getRearSeatLabel(appClimateModel.rearSeatHeatingVal)
                txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                labelSize: ConstantModel.FONT_SIZE_36
                onButtonClicked: {
                    if(AppHomeModel.isOnScrShowing){
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_ALL_POPUP)
                    }
                    AppHomeEngine.requestShowRearSeatHeating()
                }
            }
        }

        Component.onCompleted:  {
            createModel()
        }
    }

    onModelListChanged: {
        createModel()
    }

    Component.onCompleted: {
        right_left_animation.startAnimation()
    }
}
