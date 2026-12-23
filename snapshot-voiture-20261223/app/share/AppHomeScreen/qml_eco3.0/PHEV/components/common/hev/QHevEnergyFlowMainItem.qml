import "../"
import "../ev"
import QtQuick 2.0
import APPENUMS 1.0
import HMIEVENTS 1.0

Item
{
    id: idFlow
    property int battery_value: AppPHEVModel.batterySegment > 8 ? 8 : AppPHEVModel.batterySegment
    readonly property int  flowMode: AppPHEVModel.flowMode
    property bool isFullMode: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property var reversed_left_bottom_listSource: isFullMode ? [defineModel.hev_flow_whe_eng_a_01,
        defineModel.hev_flow_whe_eng_a_02,
        defineModel.hev_flow_whe_eng_a_03,
        defineModel.hev_flow_whe_eng_a_04,
        defineModel.hev_flow_whe_eng_a_05,
        defineModel.hev_flow_whe_eng_a_06,
        defineModel.hev_flow_whe_eng_a_07,
        defineModel.hev_flow_whe_eng_a_08,
        defineModel.hev_flow_whe_eng_a_09,
        defineModel.hev_flow_whe_eng_a_10,
        defineModel.hev_flow_whe_eng_a_11,
        defineModel.hev_flow_whe_eng_a_12,
    ] : [defineModel.hev_flow_whe_eng_b_01,
         defineModel.hev_flow_whe_eng_b_02,
         defineModel.hev_flow_whe_eng_b_03,
         defineModel.hev_flow_whe_eng_b_04,
         defineModel.hev_flow_whe_eng_b_05,
         defineModel.hev_flow_whe_eng_b_06,
         defineModel.hev_flow_whe_eng_b_07,
         defineModel.hev_flow_whe_eng_b_08,
     ]

    property var left_bottom_listSource: isFullMode ? [defineModel.hev_flow_eng_whe_a_01,
        defineModel.hev_flow_eng_whe_a_02,
        defineModel.hev_flow_eng_whe_a_03,
        defineModel.hev_flow_eng_whe_a_04,
        defineModel.hev_flow_eng_whe_a_05,
        defineModel.hev_flow_eng_whe_a_06,
        defineModel.hev_flow_eng_whe_a_07,
        defineModel.hev_flow_eng_whe_a_08,
        defineModel.hev_flow_eng_whe_a_09,
        defineModel.hev_flow_eng_whe_a_10,
        defineModel.hev_flow_eng_whe_a_11,
        defineModel.hev_flow_eng_whe_a_12,
    ] : [defineModel.hev_flow_eng_whe_b_01,
         defineModel.hev_flow_eng_whe_b_02,
         defineModel.hev_flow_eng_whe_b_03,
         defineModel.hev_flow_eng_whe_b_04,
         defineModel.hev_flow_eng_whe_b_05,
         defineModel.hev_flow_eng_whe_b_06,
         defineModel.hev_flow_eng_whe_b_07,
         defineModel.hev_flow_eng_whe_b_08,
     ]

    property var reversed_right_bottom_listSource: isFullMode ? [defineModel.hev_flow_whe_mot_a_01,
        defineModel.hev_flow_whe_mot_a_02,
        defineModel.hev_flow_whe_mot_a_03,
        defineModel.hev_flow_whe_mot_a_04,
        defineModel.hev_flow_whe_mot_a_05,
        defineModel.hev_flow_whe_mot_a_06,
        defineModel.hev_flow_whe_mot_a_07,
        defineModel.hev_flow_whe_mot_a_08,
        defineModel.hev_flow_whe_mot_a_09,
        defineModel.hev_flow_whe_mot_a_10,
        defineModel.hev_flow_whe_mot_a_11,
        defineModel.hev_flow_whe_mot_a_12,
    ] : [defineModel.hev_flow_whe_mot_b_01,
         defineModel.hev_flow_whe_mot_b_02,
         defineModel.hev_flow_whe_mot_b_03,
         defineModel.hev_flow_whe_mot_b_04,
         defineModel.hev_flow_whe_mot_b_05,
         defineModel.hev_flow_whe_mot_b_06,
         defineModel.hev_flow_whe_mot_b_07,
         defineModel.hev_flow_whe_mot_b_08,
     ]

    property var right_bottom_listSource: isFullMode ? [defineModel.hev_flow_mot_whe_a_01,
        defineModel.hev_flow_mot_whe_a_02,
        defineModel.hev_flow_mot_whe_a_03,
        defineModel.hev_flow_mot_whe_a_04,
        defineModel.hev_flow_mot_whe_a_05,
        defineModel.hev_flow_mot_whe_a_06,
        defineModel.hev_flow_mot_whe_a_07,
        defineModel.hev_flow_mot_whe_a_08,
        defineModel.hev_flow_mot_whe_a_09,
        defineModel.hev_flow_mot_whe_a_10,
        defineModel.hev_flow_mot_whe_a_11,
        defineModel.hev_flow_mot_whe_a_12,
    ] : [defineModel.hev_flow_mot_whe_b_01,
         defineModel.hev_flow_mot_whe_b_02,
         defineModel.hev_flow_mot_whe_b_03,
         defineModel.hev_flow_mot_whe_b_04,
         defineModel.hev_flow_mot_whe_b_05,
         defineModel.hev_flow_mot_whe_b_06,
         defineModel.hev_flow_mot_whe_b_07,
         defineModel.hev_flow_mot_whe_b_08,
     ]

    property var middle_01_listSource: isFullMode ? [defineModel.hev_flow_eng_mot_a_01,
        defineModel.hev_flow_eng_mot_a_02,
        defineModel.hev_flow_eng_mot_a_03,
        defineModel.hev_flow_eng_mot_a_04,
        defineModel.hev_flow_eng_mot_a_05,
        defineModel.hev_flow_eng_mot_a_06,
        defineModel.hev_flow_eng_mot_a_07,
        defineModel.hev_flow_eng_mot_a_08,
        defineModel.hev_flow_eng_mot_a_09,
        defineModel.hev_flow_eng_mot_a_10,
        defineModel.hev_flow_eng_mot_a_11,
        defineModel.hev_flow_eng_mot_a_12,
        defineModel.hev_flow_eng_mot_a_13,
        defineModel.hev_flow_eng_mot_a_14,
        defineModel.hev_flow_eng_mot_a_15,
        defineModel.hev_flow_eng_mot_a_16,
    ] : [defineModel.hev_flow_eng_mot_b_01,
         defineModel.hev_flow_eng_mot_b_02,
         defineModel.hev_flow_eng_mot_b_03,
         defineModel.hev_flow_eng_mot_b_04,
         defineModel.hev_flow_eng_mot_b_05,
         defineModel.hev_flow_eng_mot_b_06,
         defineModel.hev_flow_eng_mot_b_07,
         defineModel.hev_flow_eng_mot_b_08,
     ]

    property var middle_02_listSource: isFullMode ? [defineModel.hev_flow_mot_bat_a_01,
        defineModel.hev_flow_mot_bat_a_02,
        defineModel.hev_flow_mot_bat_a_03,
        defineModel.hev_flow_mot_bat_a_04,
        defineModel.hev_flow_mot_bat_a_05,
        defineModel.hev_flow_mot_bat_a_06,
        defineModel.hev_flow_mot_bat_a_07,
        defineModel.hev_flow_mot_bat_a_08,
        defineModel.hev_flow_mot_bat_a_09,
        defineModel.hev_flow_mot_bat_a_10,
        defineModel.hev_flow_mot_bat_a_11,
        defineModel.hev_flow_mot_bat_a_12,
        defineModel.hev_flow_mot_bat_a_13,
        defineModel.hev_flow_mot_bat_a_14,
        defineModel.hev_flow_mot_bat_a_15,
        defineModel.hev_flow_mot_bat_a_16,
        defineModel.hev_flow_mot_bat_a_17,
        defineModel.hev_flow_mot_bat_a_18,
    ] : [defineModel.hev_flow_mot_bat_b_01,
         defineModel.hev_flow_mot_bat_b_02,
         defineModel.hev_flow_mot_bat_b_03,
         defineModel.hev_flow_mot_bat_b_04,
         defineModel.hev_flow_mot_bat_b_05,
         defineModel.hev_flow_mot_bat_b_06,
     ]

    property var middle_02_listSource_orange: isFullMode ? [defineModel.hev_flow_mot_bat_a_19,
        defineModel.hev_flow_mot_bat_a_20,
        defineModel.hev_flow_mot_bat_a_21,
        defineModel.hev_flow_mot_bat_a_22,
        defineModel.hev_flow_mot_bat_a_23,
        defineModel.hev_flow_mot_bat_a_24,
        defineModel.hev_flow_mot_bat_a_25,
        defineModel.hev_flow_mot_bat_a_26,
        defineModel.hev_flow_mot_bat_a_27,
        defineModel.hev_flow_mot_bat_a_28,
        defineModel.hev_flow_mot_bat_a_29,
        defineModel.hev_flow_mot_bat_a_30,
        defineModel.hev_flow_mot_bat_a_31,
        defineModel.hev_flow_mot_bat_a_32,
        defineModel.hev_flow_mot_bat_a_33,
        defineModel.hev_flow_mot_bat_a_34,
        defineModel.hev_flow_mot_bat_a_35,
        defineModel.hev_flow_mot_bat_a_36,
    ] : [defineModel.hev_flow_mot_bat_b_07,
         defineModel.hev_flow_mot_bat_b_08,
         defineModel.hev_flow_mot_bat_b_09,
         defineModel.hev_flow_mot_bat_b_10,
         defineModel.hev_flow_mot_bat_b_11,
         defineModel.hev_flow_mot_bat_b_12,
     ]

    property var reversed_middle_02_listSource: isFullMode ? [defineModel.hev_flow_bat_mot_a_01,
        defineModel.hev_flow_bat_mot_a_02,
        defineModel.hev_flow_bat_mot_a_03,
        defineModel.hev_flow_bat_mot_a_04,
        defineModel.hev_flow_bat_mot_a_05,
        defineModel.hev_flow_bat_mot_a_06,
        defineModel.hev_flow_bat_mot_a_07,
        defineModel.hev_flow_bat_mot_a_08,
        defineModel.hev_flow_bat_mot_a_09,
        defineModel.hev_flow_bat_mot_a_10,
        defineModel.hev_flow_bat_mot_a_11,
        defineModel.hev_flow_bat_mot_a_12,
        defineModel.hev_flow_bat_mot_a_13,
        defineModel.hev_flow_bat_mot_a_14,
        defineModel.hev_flow_bat_mot_a_15,
        defineModel.hev_flow_bat_mot_a_16,
        defineModel.hev_flow_bat_mot_a_17,
        defineModel.hev_flow_bat_mot_a_18,
    ] : [defineModel.hev_flow_bat_mot_b_01,
         defineModel.hev_flow_bat_mot_b_02,
         defineModel.hev_flow_bat_mot_b_03,
         defineModel.hev_flow_bat_mot_b_04,
         defineModel.hev_flow_bat_mot_b_05,
         defineModel.hev_flow_bat_mot_b_06,
     ]

    readonly property int _MODE_NONE            :  0
    readonly property int _MODE_VEHICLE_STOP    :  1
    readonly property int _MODE_EV_PROPULSION   :  2
    readonly property int _MODE_POWER_ASSIST    :  3
    readonly property int _MODE_ENGINE_ONLY_PROPULSION :  4
    readonly property int _MODE_ENGINE_GENERATION :  5
    readonly property int _MODE_REGENERATION    :  6
    readonly property int _MODE_ENGINE_BRAKE    :  7
    readonly property int _MODE_POWER_RESERVED  :  8
    readonly property int _MODE_ENGINE_GENERATION_MOTOR_DRIVE :  9
    readonly property int _MODE_ENGINE_GENERATION_REGENERATION :  10
    readonly property int _MODE_ENGINE_BRAKE_REGENERATION :  11
    readonly property int _MODE_INVALID         :  15
    property bool left_bottomVisible: (idFlow.flowMode === _MODE_POWER_ASSIST) ||
                                   (idFlow.flowMode === _MODE_ENGINE_ONLY_PROPULSION) ||
                                   (idFlow.flowMode === _MODE_ENGINE_BRAKE) ||
                                   (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                                   (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)

    property bool left_bottomReversed: (idFlow.flowMode === _MODE_ENGINE_BRAKE) ||
                                   (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)

    property bool right_bottomVisible: (idFlow.flowMode === _MODE_EV_PROPULSION) ||
                                   (idFlow.flowMode === _MODE_POWER_ASSIST) ||
                                   (idFlow.flowMode === _MODE_REGENERATION) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION) ||
                                   (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)

    property bool right_bottomReversed: (idFlow.flowMode === _MODE_REGENERATION) ||
                                        (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION) ||
                                        (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)

    property bool middle_01Visible: (idFlow.flowMode === _MODE_ENGINE_GENERATION) ||
                                   (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION)


    property bool middle_02Visible: (idFlow.flowMode === _MODE_EV_PROPULSION) ||
                                   (idFlow.flowMode === _MODE_POWER_ASSIST) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION) ||
                                   (idFlow.flowMode === _MODE_REGENERATION) ||
                                   (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                                   (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION) ||
                                   (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)

    property bool middle_02_orange: (idFlow.flowMode === _MODE_ENGINE_GENERATION) ||
                                    (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                                    (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                                    (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION)

    property bool middle_02Reversed: (idFlow.flowMode === _MODE_EV_PROPULSION) ||
                                   (idFlow.flowMode === _MODE_POWER_ASSIST)

    property bool engineEnable : (idFlow.flowMode === _MODE_NONE) ||
                                 (idFlow.flowMode === _MODE_POWER_ASSIST) ||
                                 (idFlow.flowMode === _MODE_ENGINE_ONLY_PROPULSION) ||
                                 (idFlow.flowMode === _MODE_ENGINE_GENERATION) ||
                                 (idFlow.flowMode === _MODE_ENGINE_BRAKE) ||
                                 (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                                 (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                                 (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION) ||
                                 (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)
    property bool motorEnable: (idFlow.flowMode === _MODE_NONE) ||
                               (idFlow.flowMode === _MODE_EV_PROPULSION) ||
                               (idFlow.flowMode === _MODE_POWER_ASSIST) ||
                               (idFlow.flowMode === _MODE_ENGINE_GENERATION) ||
                               (idFlow.flowMode === _MODE_REGENERATION) ||
                               (idFlow.flowMode === _MODE_POWER_RESERVED) ||
                               (idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE) ||
                               (idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION) ||
                               (idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION)
    Q_ThemeImage
    {
        id: bg
        anchors{
            left: parent.left
            top: parent.top
        }
        themeSource: isFullMode ? defineModel.hev_flow_car_bg : defineModel.hev_flow_car_bg_s
    }

    Q_ThemeImage
    {
        id: flow_bg
        anchors{
            left: parent.left
            top: parent.top
        }
        themeSource: isFullMode ? defineModel.hev_flow_bg_1 : defineModel.hev_flow_bg_s_1
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_left_bottom
        anchors{
            top: bg.top
            topMargin: 299
            left: bg.left
            leftMargin: isFullMode ? 102 : 2
        }
        durationAni: isFullMode ? 83 : 125
        visible: left_bottomVisible
        listSource: left_bottomReversed ? reversed_left_bottom_listSource : left_bottom_listSource
    }

    Q_ThemeImage
    {
        id: idFlow_left_bottom_hybrid_ready
        anchors{
            top: bg.top
            topMargin: 299
            left: bg.left
            leftMargin: isFullMode ? 102 : 2
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_eng_whe_a_hr : defineModel.hev_flow_eng_whe_b_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_right_bottom
        anchors{
            top: idFlow_left_bottom.top
            left: idFlow_left_bottom.right
        }
        durationAni: isFullMode ? 83 : 125
        visible: right_bottomVisible
        listSource: right_bottomReversed ? reversed_right_bottom_listSource : right_bottom_listSource
    }

    Q_ThemeImage
    {
        id: idFlow_right_bottom_hybrid_ready
        anchors{
            top: idFlow_left_bottom.top
            left: idFlow_left_bottom.right
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_whe_mot_a_hr : defineModel.hev_flow_whe_mot_b_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_middle_01
        anchors{
            left: parent.left
            leftMargin: isFullMode ? 102 : 2
            top: parent.top
            topMargin: 173
        }
        durationAni: isFullMode ? 58 : 125
        visible: middle_01Visible
        reversed: false
        listSource: middle_01_listSource
    }

    Q_ThemeImage
    {
        id: idFlow_middle_01_hybrid_ready
        anchors{
            left: parent.left
            leftMargin: isFullMode ? 102 : 2
            top: parent.top
            topMargin: 173
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_eng_mot_a_hr : defineModel.hev_flow_eng_mot_b_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_middle_02
        anchors{
            top: idFlow_middle_01.top
            left: idFlow_middle_01.right
        }
        durationAni: isFullMode ? 58 : 175
        visible: middle_02Visible
        listSource: middle_02Reversed ? reversed_middle_02_listSource : (middle_02_orange ? middle_02_listSource_orange : middle_02_listSource)
    }

    ParallelAnimation
    {
        id: animation
        running: AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN
        loops: Animation.Infinite

        NumberAnimation{
            id: ani1
            target: idFlow_left_bottom
            property: "idx"
            running: idFlow_left_bottom.visible && AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN
            from: idFlow_left_bottom.reversed ? (idFlow_left_bottom.listSource.length-1) : 0
            to: idFlow_left_bottom.reversed ? 0 : (idFlow_left_bottom.listSource.length-1)
            duration: idFlow_left_bottom.durationAni * idFlow_left_bottom.listSource.length
        }

        NumberAnimation{
            id: ani2
            target: idFlow_right_bottom
            property: "idx"
            running: idFlow_right_bottom.visible && AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN
            from: idFlow_right_bottom.reversed ? (idFlow_right_bottom.listSource.length-1) : 0
            to: idFlow_right_bottom.reversed ? 0 : (idFlow_right_bottom.listSource.length-1)
            duration: idFlow_right_bottom.durationAni * idFlow_right_bottom.listSource.length
        }

        NumberAnimation{
            id: ani3
            target: idFlow_middle_01
            property: "idx"
            running: idFlow_middle_01.visible && AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN
            from: idFlow_middle_01.reversed ? (idFlow_middle_01.listSource.length-1) : 0
            to: idFlow_middle_01.reversed ? 0 : (idFlow_middle_01.listSource.length-1)
            duration: idFlow_middle_01.durationAni * idFlow_middle_01.listSource.length
        }

        NumberAnimation{
            id: ani4
            target: idFlow_middle_02
            property: "idx"
            running: idFlow_middle_02.visible && AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN
            from: idFlow_middle_02.reversed ? (idFlow_middle_02.listSource.length-1) : 0
            to: idFlow_middle_02.reversed ? 0 : (idFlow_middle_02.listSource.length-1)
            duration: idFlow_middle_02.durationAni * idFlow_middle_02.listSource.length
        }
    }

    Q_ThemeImage
    {
        id: idFlow_middle_02_hybrid_ready
        anchors{
            top: idFlow_middle_01.top
            left: idFlow_middle_01.right
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_mot_bat_a_hr : defineModel.hev_flow_mot_bat_b_hr
    }

    Q_ThemeImage
    {
        id: idFlow_engine
        anchors
        {
            left: parent.left
            leftMargin: isFullMode ? 102 : -25
            top: parent.top
            topMargin: 173
        }
        themeSource: defineModel.hev_flow_engine
    }

    Q_ThemeImage
    {
        id: idFlow_electric_motor
        anchors
        {
            left: idFlow_engine.left
            leftMargin: isFullMode ? 407 : 227
            top: idFlow_engine.top
        }
        themeSource: defineModel.hev_flow_mortor
    }

    Q_ThemeImage
    {
        id: idFlow_battery_bg
        anchors
        {
            left: idFlow_electric_motor.left
            leftMargin: isFullMode ? 467 : 214
            top: idFlow_engine.top
        }
        themeSource: isFullMode ? defineModel.hev_flow_battery : defineModel.hev_flow_battery

        Q_ThemeImage{
            id: idRemainBt1
            anchors.left: idFlow_battery_bg.left
            anchors.leftMargin: 64
            anchors.top: idFlow_battery_bg.top
            anchors.topMargin: 87
            themeSource: defineModel.hev_ic_battery_bar_l
            visible: battery_value >= 1
        }

        Row{
            id: idRemainBt2
            anchors
            {
                left: idRemainBt1.right
                leftMargin: 2
                top: idRemainBt1.top
            }
            visible: battery_value >= 2
            spacing: 2
            Repeater
            {
                model: battery_value < 7 ? battery_value - 1 : 6
                Q_ThemeImage
                {
                    themeSource: defineModel.hev_ic_battery_bar_m
                }
            }
        }

        Q_ThemeImage
        {
            id: idRemainBt3
            anchors
            {
                left: idFlow_battery_bg.right
                leftMargin: -82
                top: idRemainBt1.top
            }
            themeSource: defineModel.hev_ic_battery_bar_r
            visible: battery_value >= 8
        }

        Q_ThemeImage {
            id: chargeSts
            anchors.verticalCenter: idFlow_battery_bg.verticalCenter
            anchors.verticalCenterOffset: 2
            anchors.horizontalCenter: idFlow_battery_bg.horizontalCenter
            visible: idFlow.flowMode === _MODE_ENGINE_GENERATION || idFlow.flowMode === _MODE_REGENERATION
                     || idFlow.flowMode === _MODE_POWER_RESERVED || idFlow.flowMode === _MODE_ENGINE_GENERATION_MOTOR_DRIVE
                     || idFlow.flowMode === _MODE_ENGINE_GENERATION_REGENERATION || idFlow.flowMode === _MODE_ENGINE_BRAKE_REGENERATION
            themeSource: defineModel.phev_ic_battery_charging
        }
    }

    Q_ThemeImage
    {
        id: idFlow_wheel
        anchors
        {
            left: idFlow_engine.left
            leftMargin: isFullMode ? 209 : 116
            top: idFlow_engine.top
            topMargin: 126
        }
        themeSource: defineModel.hev_flow_wheel
    }

    Connections
    {
        target: AppPHEVModel
        onFlowModeChanged:
        {
            if(AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN)
            {
                animation.restart()
            }
        }
    }

    Connections
    {
        target: AppHomeModel
        onIsFullModeChanged:
        {
            if(AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_MAIN)
            {
                animation.restart()
            }
        }
    }
}

