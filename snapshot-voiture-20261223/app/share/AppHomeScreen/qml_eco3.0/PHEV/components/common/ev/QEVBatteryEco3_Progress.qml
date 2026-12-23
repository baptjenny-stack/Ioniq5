import QtQuick 2.0
import "../"

Item{
    id:battery_pro
    width: 801
    height: 105

    property alias percentBatterry: percentBatterry
    property int perNumber
    property int percentBat: AppPHEVModel.batLevel > 0 ? AppPHEVModel.batLevel : 0

    Q_ThemeImage{
        id: background_image
        anchors.top: parent.top
        anchors.left: parent.left
        width: 801
        height: sourceSize.height
        themeSource: defineModel.ev_charging_bg_w_01
    }
    Item{
        id: percentBatterry
        visible: (perNumber > 0 && percentBat > 0)
        anchors.top: parent.top
        anchors.left: parent.left
        height: background_image.height
        width: (perNumber > 0 && percentBat > 0) ? percentBat >= perNumber ? shadowBatterry.width
                                                                           : shadowBatterry.width * percentBat/perNumber : 0
        Q_ThemeImage{
            id: left_line_image
            anchors.left: parent.left
            anchors.top: parent.top
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_bar_01_l
        }
        Q_ThemeImage{
            id: mid_line_image
            anchors.left: left_line_image.right
            anchors.top: parent.top
            width: percentBatterry.width -left_line_image.width - right_list_image.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_bar_01_m
        }
        Q_ThemeImage {
            id: right_list_image
            anchors.left: mid_line_image.right
            anchors.top: parent.top
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_bar_01_r
        }
    }
    Q_ThemeImage{
        id: right_pattern_image
        visible: percentBatterry.width > 81
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 15
            left:percentBatterry.left
        }
        width: sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.ev_etc_charging_pattern_l_01
    }
    Q_ThemeImage{
        id: left_pattern_image
        visible: percentBatterry.width > 162
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 15
            right:percentBatterry.right
        }
        width: sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.ev_etc_charging_pattern_r_01
    }
    QText{
        id:progress_Text_left
        visible: percentBatterry.width < 83
        font.pixelSize: 24
        width: 70
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: AppPHEVModel.batLevel > 0 ? AppPHEVModel.batLevel + "%" : "---%"
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 15
            left:percentBatterry.left
            leftMargin: 13
        }
    }
    QText{
        id:progress_Text_right
        visible: !progress_Text_left.visible
        font.pixelSize: 24
        width: 70
        text: AppPHEVModel.batLevel > 0 ? AppPHEVModel.batLevel + "%" : "---%"
        color: ConstantModel.GENERAL_COLOR_WHITE
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 15
            right:percentBatterry.right
            rightMargin: -13
        }
    }

    Item{
        id: shadowBatterry
        visible: (perNumber > 0 && percentBat > 0)
        anchors.top: parent.top
        anchors.topMargin: 30
        anchors.left: parent.left
        height: left_shadow_image.height
        width: 801
        Q_ThemeImage{
            id: left_shadow_image
            anchors.left: parent.left
            anchors.top: parent.top
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_shadow_l
        }
        Q_ThemeImage{
            id: mid_shadow_line
            anchors.left: left_shadow_image.right
            anchors.top: parent.top
            width: percentBatterry.width - left_shadow_image.width - right_shadow_image.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_shadow_m
        }
        Q_ThemeImage {
            id: right_shadow_image
            anchors.left: mid_shadow_line.right
            anchors.top: parent.top
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_charging_shadow_r
        }
    }

        Item {
            width: isWideScreen ? 378 : 359
            height: parent.height
            anchors.left: parent.left
            anchors.leftMargin: 801
            QText{
                id: txtPercent
                fontSize: 39
                horizontalAlignment: Text.AlignLeft
                color: "#ffffff"//day "#000000"
                text: perNumber === -1 ? "---" : perNumber
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 15
                anchors.left: parent.left
                anchors.leftMargin: 35
            }
            QText{
                id: txtPercentunit
                fontSize: 28
                horizontalAlignment: Text.AlignLeft
                color: "#ffffff"//day "#000000"
                text: "%"
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: 19
                anchors.left: txtPercent.right
            }
        }
    }
