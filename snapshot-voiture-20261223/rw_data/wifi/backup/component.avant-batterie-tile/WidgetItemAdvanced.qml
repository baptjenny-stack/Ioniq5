import QtQuick 2.0
import "common"

Item {
    id: root
    property bool _isWideScreen: AppHomeModel.isWideScr
    width: _isWideScreen? 438 : 375
    height: _isWideScreen? 402 : 345

    property var slotID
    property var lableTitle
    property int textSize: 45
    property var iconBground: /*_isWideScreen? [defineModel.home_bg_ad_edit_n, defineModel.home_bg_ad_edit_p, defineModel.home_bg_ad_edit_f, defineModel.home_bg_ad_edit_move]
                                                    : */[defineModel.home_bg_ad_edit_8_n, defineModel.home_bg_ad_edit_8_p, defineModel.home_bg_ad_edit_8_f, defineModel.home_bg_ad_edit_move_8]
    property var icons:{ "STR_HOME_MAP": defineModel.home_ic_edit_map,
                         "STR_HOME_CLIMATE" : defineModel.home_ic_edit_climate,
                         "STR_HOME_WEATHER" : defineModel.home_ic_edit_weather,
                         "STR_HOME_WIDGET_MEDIA"      : defineModel.home_ic_edit_music,
                         "STR_HOME_CLOCK"   : AppHomeModel.clockType === 2? defineModel.home_ic_edit_analogue : defineModel.home_ic_edit_clock,
                         "STR_HOME_ELECTRIC_VEHICLE"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_HYBRID"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_ONLY_PLUGIN_HYBRID"   : defineModel.home_ic_edit_ev,
                         "STR_HOME_N_MODE"   : defineModel.home_ic_edit_nmode,
                         "STR_HOME_SPORTS"   : defineModel.home_ic_edit_sports,
                         "STR_HOME_DRIVING_INFO_WIDGET"   : defineModel.home_ic_edit_trip,
                         "STR_HOME_TRIP_INFO"   : defineModel.home_ic_edit_trip,
                         "STR_HOME_DRV_SPEED_DISTRIBUTION"   : defineModel.home_ic_edit_speed,
                         "STR_HOME_DRIVING_DATA"   : defineModel.home_ic_edit_driving,
                         "STR_HOME_DRIVER_TALK"   : defineModel.home_ic_edit_rear,
                         "STR_HOME_WIDGET_TORQUE"    : defineModel.home_ic_edit_torque,
                         "STR_HOME_WIDGET_TURBO"    : defineModel.home_ic_edit_turbo,
                         "STR_HOME_WIDGET_POWER"    : defineModel.home_ic_edit_power,
                         "STR_HOME_WIDGET_FORCE"    : defineModel.home_ic_edit_gforce,
                         "STR_HOME_CALL_HISTORY"    : defineModel.home_ic_edit_call,
                         "STR_HOME_WIDGET_PHONE_FAVOURITES"    : defineModel.home_ic_edit_favorite,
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
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 54 //+ (idText.lineCount - 1)/2 * 45
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: textSize
        width: parent.width - 15
        wrapMode: Text.Wrap
        height: idText.font.pixelSize
        lineHeightMode: Text.FixedHeight
        lineHeight: 45
        textBold: true
        text: TranslationsModel.getDefineLocalize(lableTitle) + AppHomeModel.textUpdate
    }


    Q_ThemeImage {
        id: icon
        anchors.top: parent.top
        anchors.topMargin: _isWideScreen? 160 : 133
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: icons[lableTitle]
    }
}
