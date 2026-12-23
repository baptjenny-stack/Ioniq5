import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0
import QtGraphicalEffects 1.0

QItem{
    id: idBarEco3
    width: isWideScreen ? 1299 : 1132
    height: 243
    property bool isDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property alias percentBatterry: percentBatterry
    property int perNumber
    property int distanceNumber
    property int percentBat: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel : 0
    property bool press_state: false
    property alias  btnWidth: idBarEco3.width
    property bool useWideScreenProperty: true
    property bool isWideScreen: idBarEco3.useWideScreenProperty ? (AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH) : false
    property bool charging: false
    property bool isFastCharge: false
    property bool isMouseEnable: false
    property int minPercentDischarging: AppPHEVModel.dischargingLevel > 20 ? AppPHEVModel.dischargingLevel : 20
    property int widthbat: isWideScreen ? 1299 : 1132
    property bool isV2GDischarging: AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 11 && (AppPHEVModel.vcmsAlarmSubcode === 1 ||AppPHEVModel.vcmsAlarmSubcode === 2 || AppPHEVModel.vcmsAlarmSubcode === 3 || AppPHEVModel.vcmsAlarmSubcode === 4)
    property bool isV2Lworking: AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 9
    property bool isV2LReady:   AppPHEVModel.vcmsReady === 1 && AppPHEVModel.vcmsAlarmStat === 4
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC
    property bool isDisplayDTE: false
    property int v2GDteValue
    property int minimumCapacity: ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? AppPHEVModel.dischargingLevel : 20

    QCustom3Or1Image{
        id: background_image
        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bg_01 : defineModel.ev_charging_bg_01_s
        imagePattern: "ev/ev_charging_bg_01"
        use3image: isKMC
        anchors.top: parent.top
        anchors.topMargin: 108
        anchors.left: parent.left
        width: widthbat
    }

    Q_Theme3Or1ImageCustoms{
        id: ev_bg_charging_bar_gray
        imagePattern: "ev/ev_bg_charging_bar_gray"
        soureceSingleImage : defineModel.ev_bg_charging_bar_gray
        use3image: isKMC
        hideLeft:  true
        hideRight: v2x_targetSoc.valueptr === 5
        visible: v2x_targetSoc.visible
        anchors.top: parent.top
        anchors.topMargin: 108
        anchors.right: parent.right
        width: ((5 - v2x_targetSoc.valueptr) * 10) * widthbat/100
    }

    QEvV2GTargetSoc{
        id: v2x_targetSoc
        anchors.top: parent.top
        anchors.topMargin: 42
        anchors.left: parent.left
        anchors.leftMargin: parent.width * 0.5
        width: parent.width * 0.5
        valueSOC: AppPHEVModel.isShowV2XFastChargeTargetSOC ? AppPHEVModel.batChgLvlFast : AppPHEVModel.batChgLvlNormal
        visible: isV2GDischarging
    }

//    Q_Theme3Or1ImageCustoms{
//        id: ev_charging_bar_03_hmc
//        soureceSingleImage: isWideScreen ? defineModel.ev_charging_bar_03 : defineModel.ev_charging_bar_03_s
//        use3image: false
//        hideRight:  percentBat < 100
//        visible: (percentBat > 0) && !isKMC
//        anchors.top: parent.top
//        anchors.topMargin: 108
//        anchors.left: parent.left
//        width: (v2x_percent.valueptr * 10 + 20) * widthbat/100
//    }

    Q_Theme3Or1ImageCustoms{
        id: percentBatterry
        soureceSingleImage: defineModel.ev_charging_bar_02
        imagePattern: "ev/ev_charging_bar_02"
        use3image: isKMC
        hideRight:  percentBat < 100
        visible: (percentBat > 0)
        anchors.top: parent.top
        anchors.topMargin: 108
        anchors.left: parent.left
        width: (percentBat > 0) ? (percentBat >= 100 ? widthbat
                                                     : widthbat * percentBat/100 ): 0
    }
    Q_ThemeImage{
        id: background_image_cover
        visible: !isKMC
        themeSource: isWideScreen ? defineModel.ev_charging_bg_cover_01 : defineModel.ev_charging_bg_cover_01_s
        anchors.top: parent.top
        anchors.topMargin: 108
        anchors.left: parent.left
        width: widthbat
    }

    QEvV2GDteEnergyInfor{
        id: v2x_dte
        anchors.top: parent.top
        anchors.topMargin: 174
        anchors.left: parent.left
        anchors.leftMargin: parent.width * 0.2
        width: parent.width * 0.6
        valueDte: v2GDteValue
        valueptr: ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
        visible: isDisplayDTE && (isV2Lworking || isV2LReady)
    }

    Connections{
        target: AppPHEVModel
        onDischargingLevelChanged :{
            v2x_dte.valueptr = ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? (AppPHEVModel.dischargingLevel - 20)/10 : 0
        }
    }

    QText{
        id: min_charging
        color: "#ff8a00"
        anchors.left: parent.left
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 78
        fontSize: ConstantModel.FONT_SIZE_30
        horizontalAlignment: Text.AlignHCenter
        text: ((AppPHEVModel.dischargingLevel >= 20) && (AppPHEVModel.dischargingLevel <= 80)) ? TranslationsModel.STR_EV_ECO_TARGET_CHARGE_FOR_NEXT_DEPARTURE + " " + AppPHEVModel.dischargingLevel +"%" : TranslationsModel.STR_EV_ECO_TARGET_CHARGE_FOR_NEXT_DEPARTURE + " 20%"
    }

    Q_ThemeImage{
        id: ev_charging_bar_flow_03
        visible: (percentBatterry.width >= 230) && !isKMC
        themeSource: defineModel.ev_charging_bar_flow_03
        anchors.top: percentBatterry.top
        anchors.right: percentBatterry.right
        width: sourceSize.width
        height: sourceSize.height
    }

//    QEv_AnimationChargingOrDischarging{
//        id: discharging_V2G
//        ischarging: false
//        visible: (percentBat > 20) && isV2GDischarging
//        width_animation: (percentBat > 20) ? ( widthbat * (percentBat - 20)/100) : ( widthbat * (20 - percentBat)/100)
//        anchors.top:percentBatterry.top
//        anchors.right: percentBatterry.right
//        anchors.rightMargin: ( widthbat * (percentBat - 20)/100)
//    }
    QEv_AnimationChargingOrDischarging{
        id: discharging_V2L
        ischarging: false
        visible: (percentBat > minimumCapacity)
        width_animation: (widthbat * (percentBat - minimumCapacity))/100
        anchors.top:percentBatterry.top
        anchors.right: percentBatterry.right
    }

    QText{
        id:progress_Text_left
        visible: percentBatterry.width < 110
        font.pixelSize: 33
        width: 110
        color: isDayGui ? "#ffffff" : "#b6c1c8"
        text: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel + "%" : "---%"
        anchors{
            verticalCenter: percentBatterry.top
            verticalCenterOffset: 24
            left:percentBatterry.left
            leftMargin: 12
        }
    }
//    Glow {
//        anchors.fill: progress_Text_left
//        visible: progress_Text_left.visible
//        radius: 2
//        samples: 5
//        color: isDayGui ? "#004d70" : "#012d42"
//        source: progress_Text_left
//        spread: 1.0
//    }

    QText{
        id:progress_Text_right
        visible: !progress_Text_left.visible
        font.pixelSize: 33
        width: 110
        text: AppPHEVModel.display_Batlevel > 0 ? AppPHEVModel.display_Batlevel + "%" : "---%"
        color: isDayGui ? "#ffffff" : "#b6c1c8"
        anchors{
            verticalCenter: percentBatterry.top
            verticalCenterOffset: 24
            right:percentBatterry.right
            rightMargin: -12
        }
    }
//    Glow {
//        anchors.fill: progress_Text_right
//        visible: progress_Text_right.visible
//        radius: 2
//        samples: 5
//        color: isDayGui ? "#004d70" : "#012d42"
//        source: progress_Text_right
//        spread: 1.0
//    }

}
