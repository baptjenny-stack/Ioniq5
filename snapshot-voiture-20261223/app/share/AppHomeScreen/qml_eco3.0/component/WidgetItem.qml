import QtQuick 2.0
import "common"

Item {
    id: root
    width: 561
    height: 373

    property var slotID
    property var lableTitle
    property int textSize: 45
    property var iconBground:[defineModel.home_bg_edit_n, defineModel.home_bg_edit_p, defineModel.home_bg_edit_f, defineModel.home_bg_edit_move]
    property var icons:{ "STR_HOME_CLIMATE" : defineModel.home_ic_edit_climate,
                         "STR_HOME_WEATHER" : defineModel.home_ic_edit_weather,
                         "STR_HOME_WIDGET_MEDIA"      : defineModel.home_ic_edit_music,
                         "STR_HOME_CLOCK"   : AppHomeModel.clockType === 2? defineModel.home_ic_edit_analogue : defineModel.home_ic_edit_clock,
                         "STR_HOME_ELECTRIC_VEHICLE"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_HYBRID"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_ONLY_PLUGIN_HYBRID"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_N_MODE"   : defineModel.home_ic_edit_nmode,
                         "STR_HOME_SPORTS"   : defineModel.home_ic_edit_sports,
                         "STR_HOME_TRIP_INFO"   : defineModel.home_ic_edit_trip,
                         "STR_HOME_DRV_SPEED_DISTRIBUTION"   : defineModel.home_ic_edit_speed,
                         "STR_HOME_DRIVING_DATA"   : defineModel.home_ic_edit_driving,
                         "STR_HOME_DRIVER_TALK"   : defineModel.home_ic_edit_rear,
                         "STR_HOME_WIDGET_TORQUE"    : defineModel.home_ic_edit_torque,
                         "STR_HOME_WIDGET_TURBO"    : defineModel.home_ic_edit_turbo,
                         "STR_HOME_WIDGET_POWER"    : defineModel.home_ic_edit_power,
                         "STR_HOME_WIDGET_FORCE"    : defineModel.home_ic_edit_gforce,
                        }


    property bool icoPressed: false
    property bool icoFocus: false
    property bool icoMove: false
    focus: true

    Q_ThemeImage {
        id: imageItemN; visible: !(icoPressed || icoFocus || icoMove)
        anchors.fill: parent
        themeSource: iconBground[0]
    }

    Q_ThemeImage {
        id: imageItemP; visible: icoPressed && !icoMove && !icoFocus
        anchors.fill: parent
        themeSource: iconBground[1]
    }

    Q_ThemeImage {
        id: imageItemF; visible: icoFocus && !icoPressed && !icoMove
        anchors.fill: parent
        themeSource: iconBground[2]
    }

    Q_ThemeImage {
        id: imageItemMove; visible: icoMove
        anchors.fill: parent
        themeSource: iconBground[3]
    }

    QText {
        id: idText
        anchors.top: parent.top
        anchors.topMargin: 55 - font.pixelSize/2
        anchors.left: parent.left
        anchors.leftMargin: 20
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: textSize
        color: "#FFFFFF"
        width: 521
        height: idText.font.pixelSize
        textBold: true
        text: TranslationsModel.getDefineLocalize(lableTitle) + AppHomeModel.textUpdate
    }


    Q_ThemeImage {
        id: icon
        anchors.top: parent.top
        anchors.topMargin: 143
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: icons[lableTitle]
    }
}
