import "."
import "./ev"
import QtQuick 2.0
import APPENUMS 1.0
import HMIEVENTS 1.0
import "../../../component/common"

Item
{
    id: idFlow
    property int battery_value: AppPHEVModel.batterySegment > 8 ? 8 : AppPHEVModel.batterySegment
    readonly property int  flowMode: AppPHEVModel.flowMode
    property bool isFullMode: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    property var reversed_left_bottom_listSource: isFullMode ? [defineModel.hev_flow_whe_eng_c_01,
        defineModel.hev_flow_whe_eng_c_02,
        defineModel.hev_flow_whe_eng_c_03,
        defineModel.hev_flow_whe_eng_c_04,
        defineModel.hev_flow_whe_eng_c_05,
        defineModel.hev_flow_whe_eng_c_06,
        defineModel.hev_flow_whe_eng_c_07,
        defineModel.hev_flow_whe_eng_c_08,
        defineModel.hev_flow_whe_eng_c_09,
        defineModel.hev_flow_whe_eng_c_10,
        defineModel.hev_flow_whe_eng_c_11,
        defineModel.hev_flow_whe_eng_c_12,
        defineModel.hev_flow_whe_eng_c_13,
        defineModel.hev_flow_whe_eng_c_14,
    ] : [defineModel.hev_flow_whe_eng_a_01,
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
     ]

    property var left_bottom_listSource: isFullMode ? [defineModel.hev_flow_eng_whe_c_01,
        defineModel.hev_flow_eng_whe_c_02,
        defineModel.hev_flow_eng_whe_c_03,
        defineModel.hev_flow_eng_whe_c_04,
        defineModel.hev_flow_eng_whe_c_05,
        defineModel.hev_flow_eng_whe_c_06,
        defineModel.hev_flow_eng_whe_c_07,
        defineModel.hev_flow_eng_whe_c_08,
        defineModel.hev_flow_eng_whe_c_09,
        defineModel.hev_flow_eng_whe_c_10,
        defineModel.hev_flow_eng_whe_c_11,
        defineModel.hev_flow_eng_whe_c_12,
        defineModel.hev_flow_eng_whe_c_13,
        defineModel.hev_flow_eng_whe_c_14,
    ] : [defineModel.hev_flow_eng_whe_a_01,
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
     ]

    property var reversed_right_bottom_listSource: isFullMode ? [defineModel.hev_flow_whe_mot_c_01,
        defineModel.hev_flow_whe_mot_c_02,
        defineModel.hev_flow_whe_mot_c_03,
        defineModel.hev_flow_whe_mot_c_04,
        defineModel.hev_flow_whe_mot_c_05,
        defineModel.hev_flow_whe_mot_c_06,
        defineModel.hev_flow_whe_mot_c_07,
        defineModel.hev_flow_whe_mot_c_08,
        defineModel.hev_flow_whe_mot_c_09,
        defineModel.hev_flow_whe_mot_c_10,
        defineModel.hev_flow_whe_mot_c_11,
        defineModel.hev_flow_whe_mot_c_12,
        defineModel.hev_flow_whe_mot_c_13,
        defineModel.hev_flow_whe_mot_c_14,
    ] : [defineModel.hev_flow_whe_mot_a_01,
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
     ]

    property var right_bottom_listSource: isFullMode ? [defineModel.hev_flow_mot_whe_c_01,
        defineModel.hev_flow_mot_whe_c_02,
        defineModel.hev_flow_mot_whe_c_03,
        defineModel.hev_flow_mot_whe_c_04,
        defineModel.hev_flow_mot_whe_c_05,
        defineModel.hev_flow_mot_whe_c_06,
        defineModel.hev_flow_mot_whe_c_07,
        defineModel.hev_flow_mot_whe_c_08,
        defineModel.hev_flow_mot_whe_c_09,
        defineModel.hev_flow_mot_whe_c_10,
        defineModel.hev_flow_mot_whe_c_11,
        defineModel.hev_flow_mot_whe_c_12,
        defineModel.hev_flow_mot_whe_c_13,
        defineModel.hev_flow_mot_whe_c_14,
    ] : [defineModel.hev_flow_mot_whe_a_01,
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
     ]

    property var middle_01_listSource: isFullMode ? [defineModel.hev_flow_eng_mot_c_01,
        defineModel.hev_flow_eng_mot_c_02,
        defineModel.hev_flow_eng_mot_c_03,
        defineModel.hev_flow_eng_mot_c_04,
        defineModel.hev_flow_eng_mot_c_05,
        defineModel.hev_flow_eng_mot_c_06,
        defineModel.hev_flow_eng_mot_c_07,
        defineModel.hev_flow_eng_mot_c_08,
        defineModel.hev_flow_eng_mot_c_09,
        defineModel.hev_flow_eng_mot_c_10,
        defineModel.hev_flow_eng_mot_c_11,
        defineModel.hev_flow_eng_mot_c_12,
        defineModel.hev_flow_eng_mot_c_13,
        defineModel.hev_flow_eng_mot_c_14,
        defineModel.hev_flow_eng_mot_c_15,
        defineModel.hev_flow_eng_mot_c_16,
        defineModel.hev_flow_eng_mot_c_17,
        defineModel.hev_flow_eng_mot_c_18,
        defineModel.hev_flow_eng_mot_c_19,
        defineModel.hev_flow_eng_mot_c_20,
    ] : [defineModel.hev_flow_eng_mot_a_01,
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
     ]

    property var middle_02_listSource: isFullMode ? [defineModel.hev_flow_mot_bat_c_01,
        defineModel.hev_flow_mot_bat_c_02,
        defineModel.hev_flow_mot_bat_c_03,
        defineModel.hev_flow_mot_bat_c_04,
        defineModel.hev_flow_mot_bat_c_05,
        defineModel.hev_flow_mot_bat_c_06,
        defineModel.hev_flow_mot_bat_c_07,
        defineModel.hev_flow_mot_bat_c_08,
        defineModel.hev_flow_mot_bat_c_09,
        defineModel.hev_flow_mot_bat_c_10,
        defineModel.hev_flow_mot_bat_c_11,
        defineModel.hev_flow_mot_bat_c_12,
        defineModel.hev_flow_mot_bat_c_13,
        defineModel.hev_flow_mot_bat_c_14,
        defineModel.hev_flow_mot_bat_c_15,
        defineModel.hev_flow_mot_bat_c_16,
        defineModel.hev_flow_mot_bat_c_17,
        defineModel.hev_flow_mot_bat_c_18,
        defineModel.hev_flow_mot_bat_c_19,
        defineModel.hev_flow_mot_bat_c_20,
    ] : [defineModel.hev_flow_mot_bat_a_01,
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
     ]

    property var middle_02_listSource_orange: isFullMode ? [defineModel.hev_flow_mot_bat_c_21,
        defineModel.hev_flow_mot_bat_c_22,
        defineModel.hev_flow_mot_bat_c_23,
        defineModel.hev_flow_mot_bat_c_24,
        defineModel.hev_flow_mot_bat_c_25,
        defineModel.hev_flow_mot_bat_c_26,
        defineModel.hev_flow_mot_bat_c_27,
        defineModel.hev_flow_mot_bat_c_28,
        defineModel.hev_flow_mot_bat_c_29,
        defineModel.hev_flow_mot_bat_c_31,
        defineModel.hev_flow_mot_bat_c_32,
        defineModel.hev_flow_mot_bat_c_33,
        defineModel.hev_flow_mot_bat_c_34,
        defineModel.hev_flow_mot_bat_c_35,
        defineModel.hev_flow_mot_bat_c_36,
        defineModel.hev_flow_mot_bat_c_37,
        defineModel.hev_flow_mot_bat_c_38,
        defineModel.hev_flow_mot_bat_c_39,
        defineModel.hev_flow_mot_bat_c_40,
    ] : [defineModel.hev_flow_mot_bat_a_19,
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
     ]

    property var reversed_middle_02_listSource: isFullMode ? [defineModel.hev_flow_bat_mot_c_01,
        defineModel.hev_flow_bat_mot_c_02,
        defineModel.hev_flow_bat_mot_c_03,
        defineModel.hev_flow_bat_mot_c_04,
        defineModel.hev_flow_bat_mot_c_05,
        defineModel.hev_flow_bat_mot_c_06,
        defineModel.hev_flow_bat_mot_c_07,
        defineModel.hev_flow_bat_mot_c_08,
        defineModel.hev_flow_bat_mot_c_09,
        defineModel.hev_flow_bat_mot_c_10,
        defineModel.hev_flow_bat_mot_c_11,
        defineModel.hev_flow_bat_mot_c_12,
        defineModel.hev_flow_bat_mot_c_13,
        defineModel.hev_flow_bat_mot_c_14,
        defineModel.hev_flow_bat_mot_c_15,
        defineModel.hev_flow_bat_mot_c_16,
        defineModel.hev_flow_bat_mot_c_17,
        defineModel.hev_flow_bat_mot_c_18,
        defineModel.hev_flow_bat_mot_c_19,
        defineModel.hev_flow_bat_mot_c_20,
    ] : [defineModel.hev_flow_bat_mot_a_01,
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
    width: isFullMode ? 1206 : 907
    height:540
    Q_ThemeImage
    {
        id: bg
        anchors{
            left: parent.left
//            leftMargin: -23
            top: parent.top
        }
        themeSource: defineModel.hev_flow_car_bg
    }

    Q_ThemeImage
    {
        id: flow_bg
        anchors{
            left: parent.left
            top: parent.top
        }
        themeSource: isFullMode ? defineModel.hev_flow_bg_3 : defineModel.hev_flow_bg_1
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_left_bottom
        anchors{
            top: flow_bg.top
            topMargin: 299
            left: flow_bg.left
            leftMargin: 102
        }
        visible: left_bottomVisible
        listSource: left_bottomReversed ? reversed_left_bottom_listSource : left_bottom_listSource
    }

    Q_ThemeImage
    {
        id: idFlow_left_bottom_hybrid_ready
        anchors{
            top: flow_bg.top
            topMargin: 299
            left: flow_bg.left
            leftMargin: 102
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_eng_whe_c_hr : defineModel.hev_flow_eng_whe_a_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_right_bottom
        anchors{
            top: idFlow_left_bottom.top
            left: idFlow_left_bottom.right
        }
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
        themeSource: isFullMode ? defineModel.hev_flow_whe_mot_c_hr : defineModel.hev_flow_whe_mot_a_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_middle_01
        anchors{
            left: parent.left
            leftMargin: 102
            top: parent.top
            topMargin: 173
        }
        durationAni: 58
        visible: middle_01Visible
        reversed: false
        listSource: middle_01_listSource
    }

    Q_ThemeImage
    {
        id: idFlow_middle_01_hybrid_ready
        anchors{
            left: parent.left
            leftMargin: 102
            top: parent.top
            topMargin: 173
        }
        visible: idFlow.flowMode === _MODE_NONE || idFlow.flowMode === _MODE_INVALID
        themeSource: isFullMode ? defineModel.hev_flow_eng_mot_c_hr : defineModel.hev_flow_eng_mot_a_hr
    }

    QAnimation_EnergyFlow
    {
        id: idFlow_middle_02
        anchors{
            top: idFlow_middle_01.top
            left: idFlow_middle_01.right
        }
        durationAni: 58
        visible: middle_02Visible
        listSource: middle_02Reversed ? reversed_middle_02_listSource : (middle_02_orange ? middle_02_listSource_orange : middle_02_listSource)
    }

    ParallelAnimation
    {
        id: animation
        running: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                  || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
        loops: Animation.Infinite

        NumberAnimation{
            id: ani1
            target: idFlow_left_bottom
            property: "idx"
            running: idFlow_left_bottom.visible && (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                     || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
            from: idFlow_left_bottom.reversed ? (idFlow_left_bottom.listSource.length-1) : 0
            to: idFlow_left_bottom.reversed ? 0 : (idFlow_left_bottom.listSource.length-1)
            duration: idFlow_left_bottom.durationAni * idFlow_left_bottom.listSource.length
        }

        NumberAnimation{
            id: ani2
            target: idFlow_right_bottom
            property: "idx"
            running: idFlow_right_bottom.visible && (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                     || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
            from: idFlow_right_bottom.reversed ? (idFlow_right_bottom.listSource.length-1) : 0
            to: idFlow_right_bottom.reversed ? 0 : (idFlow_right_bottom.listSource.length-1)
            duration: idFlow_right_bottom.durationAni * idFlow_right_bottom.listSource.length
        }

        NumberAnimation{
            id: ani3
            target: idFlow_middle_01
            property: "idx"
            running: idFlow_middle_01.visible && (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                     || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
            from: idFlow_middle_01.reversed ? (idFlow_middle_01.listSource.length-1) : 0
            to: idFlow_middle_01.reversed ? 0 : (idFlow_middle_01.listSource.length-1)
            duration: idFlow_middle_01.durationAni * idFlow_middle_01.listSource.length
        }

        NumberAnimation{
            id: ani4
            target: idFlow_middle_02
            property: "idx"
            running: idFlow_middle_02.visible && (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                     || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN)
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
        themeSource: isFullMode ? defineModel.hev_flow_mot_bat_c_hr : defineModel.hev_flow_mot_bat_a_hr
    }

    Q_ThemeImage
    {
        id: idFlow_engine
        anchors
        {
            left: parent.left
            leftMargin: 102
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
            leftMargin: isFullMode ? 487 : 407
            top: idFlow_engine.top
        }
        themeSource: defineModel.hev_flow_mortor
    }

    function getimage(index){
        switch(index)
        {
            case 0: return defineModel.hev_ic_battery_bar_01
            case 1: return defineModel.hev_ic_battery_bar_02
            case 2: return defineModel.hev_ic_battery_bar_03
            case 3: return defineModel.hev_ic_battery_bar_04
            case 4: return defineModel.hev_ic_battery_bar_05
            case 5: return defineModel.hev_ic_battery_bar_06
            case 6: return defineModel.hev_ic_battery_bar_07
            case 7: return defineModel.hev_ic_battery_bar_08
            default: return ""
        }
    }

    Q_ThemeImage
    {
        id: idFlow_battery_bg
        anchors
        {
            left: idFlow_electric_motor.left
            leftMargin: isFullMode ? 507 : 467
            top: idFlow_engine.top
        }
        themeSource: defineModel.hev_flow_battery

        Row{
            id: idRemainBt
            anchors.left: idFlow_battery_bg.left
            anchors.leftMargin: 64
            anchors.top: idFlow_battery_bg.top
            anchors.topMargin: 87
            visible: battery_value >= 1
            spacing: 2
            Repeater
            {
                model: battery_value <= 8 ? battery_value : 8
                Q_ThemeImage
                {
                    themeSource: getimage(index)
                }
            }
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
            leftMargin: isFullMode ? 248 : 209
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
            if((AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN))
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
            if((AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_HEV_ENERGY_FLOW_MAIN
                || AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ENERGYFLOW_MAIN))
            {
                animation.restart()
            }
        }
    }
}

