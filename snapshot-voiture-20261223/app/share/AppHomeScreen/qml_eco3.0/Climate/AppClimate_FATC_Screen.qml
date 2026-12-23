import QtQuick 2.1
import "Component"
import AppHome_Enum 1.0
import HMIEVENTS            1.0
import AppClimateEnum       1.0
import "../component/common"
import "../component"

Item {
    id: root
    width: 1280
    height: 630
    y: 90
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool issmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOn: appClimateModel.mainBlower > 0 && appClimateModel.datcOpSts == 1
    property bool isClimateOff: !(issmartVent) && ((appClimateModel.mainBlower == 0) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool isOffPlus: appClimateModel.isOffPlus
    property bool isFullMode: AppHomeModel.isFullMode && AppHomeModel.isWideScr
    property bool isMTC: appClimateModel.isMTC
    property int maxBlowerDisp: isMTC ? 7 : 10//9
    property int blowerDisp: appClimateModel.mainBlower >= maxBlowerDisp ? maxBlowerDisp : appClimateModel.mainBlower

    property string ambientTemp: appClimateModel.ambienTemp

    property int drModeDisp: appClimateModel.drModeDisp
    property bool isDriverOnly: appClimateModel.driverOnly == 1 ? true : false
    property bool isHeat: appClimateModel.heat == 1 ? true : false
    property bool isFrontAuto: appClimateModel.displayAuto == 1
    property bool isFrontAC: appClimateModel.displayAC == 1
    property bool isFrontSYNC: appClimateModel.syncDisp == 1
    property int variant_RHD: appClimateModel.variantRHD

    property int tempUnit: appClimateModel.tempUnit == 2 ? 2 : 1
    property int tempDisp_Sts: appClimateModel.tempDispSts // 0: TypeA;  1: TypeB
    property bool isEV: appClimateModel.getEcoType() === 0x08
    property bool isHEV: appClimateModel.getEcoType() === 0x18
    property bool isEU: appClimateModel.countryVariant != 12

    property int tempBlower: -1
    property int variantMode: appClimateModel.variantModeValue
    property bool datcOption1: appClimateModel.datcOption1 != 0xFF
    property bool datcOption3: appClimateModel.datcOption3 != 0xFF

    property bool visibleCo2: appClimateModel.co2Warning == 1
    property bool visibleWasherFluid: appClimateModel.datcOption3WshFluid == 1
    property bool visibleAutoDehumidify: appClimateModel.datcoption3AutoDehumidify == 1
    property bool visibleSmartVentialtion: appClimateModel.datcOption1SmartVent == 1
    property bool visibleDefogDefrost: appClimateModel.datcOption3DefoggingLogic == 1
    property bool visibleAutoDefog: appClimateModel.datcOption1Ads == 1
    property bool visibleLockRearClimateControl: appClimateModel.isRearClimateShow || appClimateModel.datcOption1RearLock == 0x01
    property bool isSetVisible: (visibleWasherFluid || visibleAutoDehumidify || visibleSmartVentialtion || visibleDefogDefrost || visibleAutoDefog || visibleLockRearClimateControl)

    Component.onCompleted: {
        right_left_animation.startAnimation()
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
        width: 1280
        height: 630
        clip: true
        y: 0
        opacity: 1
        Q_ThemeImage{
            x: 0
            y: 0
            themeSource: "image://AppHomeScreen/climate/clm_car_bg.png"
            visible: true
        }
        QHMI_CO2Item{
            x: 27
            y: 36
            width: 129
            height: 66
            visible: visibleCo2
            mountEnable: false
        }

        QHMI_AirCleaning {
            id: airclean
            anchors{
                top: parent.top
                topMargin: 352
                horizontalCenter: parent.horizontalCenter
            }
            visible: isClimateOn && !isAirCleaningControllable
        }

        QHMI_AirCleaningButton {
            id: aircleanButton
            anchors{
                top: parent.top
                topMargin: 304
                horizontalCenter: parent.horizontalCenter
            }
            visible: isClimateOn && isAirCleaningControllable
        }

        QHMI_OutsideTemp {
            id: ambientTemp_item
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 69
            anchors.left: parent.left
            anchors.leftMargin: 30
            temperatureValue: ambientTemp
            templateUnit: tempUnit
            visible: true
        }

        QHMI_WindDirection_drv_background { //Climate Mode DRIVER (Left)
            id: driver_mode
            visible: (isClimateOn || isOffPlus) && (!variant_RHD || !isDriverOnly)
            topVisible: true
            x: 0
            y: 0
            mode: drModeDisp
            isClimateOffPlus: isOffPlus
            levelTemp: levelDriver
        }

        QHMI_WindDirection_psg_background { //Climate Mode Passenger (Right)
            id: driver_Psmode
            visible: (isClimateOn || isOffPlus) && (!variant_RHD || !isDriverOnly)
            topVisible: variant_RHD && isDriverOnly //show when DriverOnly and RHD, this cas Driver not show
            x: 0
            y: 0
            mode: drModeDisp
            isClimateOffPlus: isOffPlus
            levelTemp: levelDriver
        }

        QHMI_Temperature_Ctrl_Center{
           x: 360
           y: 22
        }

        QHMI_Button { //Button OFF
            id: btn_Off
            LayoutMirroring.enabled: variant_RHD
            anchors {
                left: parent.left
                leftMargin: (btn_DriverOnly.visible) ? 29 : 259
                top: parent.top
                topMargin: 532
            }
            width: 230
            height: 90
            btnWidth: 230
            btnHeight: 90
            label: TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
            txtColor: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            labelSize: 39
            mountEnable: true //!isClimateOff
            leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, "", "", ""]
            middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, "", "", ""]
            rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, "", "", ""]
            onButtonClicked: {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_BLOWER_OFF, 0)
            }
        }

        QHMI_Button_Blower {
            id: btn_front_blower
            LayoutMirroring.enabled: variant_RHD
            anchors {
                left: parent.left
                leftMargin: 791
                top: parent.top
                topMargin: 532
            }
            level: blowerDisp
            mntEnable: true //!isClimateOff
            onButton: isClimateOn
            isFront: true
            isAutoDisp: appClimateModel.frontBlwAutoDisp == 2
            stateOfAutoBlrower: appClimateModel.getDatcMltAutoBlrTxt
            autoStep: appClimateModel.getAutoStep
            onBtnClicked:
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_BLOWER_FRONT_CLIMATE)
            }
        }

        QHMI_Button_Driver_Only{
            id: btn_DriverOnly
            visible: isHEV || (isEV && appClimateModel.driverOnlySupport)
            LayoutMirroring.enabled: variant_RHD
            anchors {
                left: parent.left
                leftMargin: 259
                top: parent.top
                topMargin: 532
            }
            mntEnable: true //!isClimateOff
            onButton: isDriverOnly
            onBtnClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DR_ONLY, (isDriverOnly ? 0 : 1))
            }
        }

        QHMI_Button_AUTO {
            id: btn_front_auto
            LayoutMirroring.enabled: variant_RHD
            anchors {
                left: parent.left
                leftMargin: 29
                top: parent.top
                topMargin: (btn_DriverOnly.visible) ? 442 : 532
            }
            isAuto: isFrontAuto
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_DATC_AUTO, 1)
            }
        }

        QHMI_Button_AC {
            id: btn_front_ac
            LayoutMirroring.enabled: variant_RHD
            anchors {
                right: parent.right
                rightMargin: 29
                top: parent.top
                topMargin: 532
            }
            isAuto: isFrontAC
            mountEnable: true //!isClimateOff
            onButtonClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_FRONT_AC, (isFrontAC ? 0 : 1))
            }
        }

        QHMI_Button_HEAT {
            id: btn_Heat
            LayoutMirroring.enabled: variant_RHD
            anchors {
                right: parent.right
                rightMargin: 29
                top: parent.top
                topMargin: 442
            }
            onButton: isHeat
            visible: isEV && appClimateModel.heatSupport
            mntEnable: true //!isClimateOff
            onBtnClicked:
            {
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_HEAT, (isHeat ? 0 : 1))
            }
        }

        QHMI_Button { //Button "Wind Direction"
            id: btn_wind_direction
            anchors {
                left: parent.left
                leftMargin: 505
                top: parent.top
                topMargin: 450
            }
            btnWidth: 270
            btnHeight: 180
            mountEnable: true //!isClimateOff
            icons: ["", "", ""]
            leftImages: ["image://AppHomeScreen/climate/clm_dic_bottom_btn_n.png", "image://AppHomeScreen/climate/clm_dic_bottom_btn_p.png", "", "", ""]
            onButtonClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_WIND_DIR_DR_CLIMATE)
            }
            QHMI_WindDirection_new {
                id: front_drv_dir
                visible: true
                mode: drModeDisp
                mainBlowerDisp: blowerDisp
                isClimateOff: root.isClimateOff
                isOffPlus: root.isOffPlus
            }
        }
    }
}
