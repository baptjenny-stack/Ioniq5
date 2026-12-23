import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id : root
    height : 540
    width : DEVICE_WIDTH === 1920 ? 1545 : 905

    /********************************FUNCTION***********************************/
    function getSource(){

        if(linetab.mousePressed && !isExit && AppPHEVModel.routeDisplay)
            return defineModel.co_btn_check_on_p
        else if(AppPHEVModel.routeDisplay)
            return defineModel.co_btn_check_on_n
        else if(linetab.mousePressed && !isExit && !AppPHEVModel.routeDisplay)
            return defineModel.co_btn_check_off_p
        else if(!AppPHEVModel.routeDisplay)
            return defineModel.co_btn_check_off_n
    }

    property bool isExit: linetab.isExit

    QHorizontalListButton{
        leftImages:[defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_p]
        id : linetab
        anchors.top: parent.top
        height: 108
        btnWidth: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 1545 : 905
        focus: root.focus

        Q_ThemeImage {
            id: btnCheckBox
            anchors.left: parent.left
            anchors.leftMargin: 33
            anchors.top: parent.top
            anchors.topMargin: 23
            themeSource: getSource()
        }

        QText {
            id : textCheckBox
            anchors.left: btnCheckBox.right
            anchors.leftMargin: 12
            anchors.verticalCenter: btnCheckBox.verticalCenter
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 1407 : 767
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: ConstantModel.FONT_SIZE_39
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            text : TranslationsModel.STR_EV_SHOW_EV_BATTERY_WARNING
            font.pixelSize: ConstantModel.FONT_SIZE_39
            color: ConstantModel.GENERAL_COLOR_WHITE
        }

        onReleased: {
            console.log("onReleasedButton")
            AppPHEVModel.routeDisplay = !AppPHEVModel.routeDisplay
        }
    }

    Q_ThemeImage{
        id: map
        themeSource: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?  defineModel.ev_etc_set : defineModel.ev_etc_set_s
        anchors.top: linetab.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 1545 : 905
        height: 432

        QText {
            id : idDestination
            anchors.left: parent.left
            anchors.leftMargin: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 302 : 100
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 50
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 291 : 172
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            text : TranslationsModel.STR_EV_DESTINATION
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#a7b2c1"
        }

        QText {
            id : idWaypoint
            anchors.left: idDestination.left
            anchors.verticalCenter: idDestination.verticalCenter
            anchors.verticalCenterOffset: 132
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 291 : 172
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            text : TranslationsModel.STR_EV_WAYPOINT
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#a7b2c1"
        }

        QText {
            id : idCurrentPosition
            anchors.left: idDestination.left
            anchors.verticalCenter: idWaypoint.verticalCenter
            anchors.verticalCenterOffset: 70
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 291 : 172
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            text : TranslationsModel.STR_EV_CURRENT_POSITION
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#a7b2c1"
        }

        QText {
            id : idStartPoint
            anchors.left: idDestination.left
            anchors.verticalCenter: idCurrentPosition.verticalCenter
            anchors.verticalCenterOffset: 69
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 291 : 172
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            text : TranslationsModel.STR_EV_START_POINT
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#a7b2c1"
        }

        QText {
            id : idExceedRange
            anchors.left: idDestination.right
            anchors.leftMargin: 156
            anchors.verticalCenter: idDestination.verticalCenter
            anchors.verticalCenterOffset: 56
            width: 232
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text : TranslationsModel.STR_EV_EXCEEDS_RANGE
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#7b7f97"
        }

        QText {
            id : idAvailRange
            anchors.left: idExceedRange.left
            anchors.verticalCenter: idExceedRange.verticalCenter
            anchors.verticalCenterOffset: 109
            width: 232
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text : TranslationsModel.STR_EV_AVAIABLE_RANGE
            font.pixelSize: ConstantModel.FONT_SIZE_26
            color: "#4ab1a9"
        }

        Q_ThemeImage{
            id: idChargeStattion
            themeSource: defineModel.ev_ic_charge_station
            anchors
            {
                bottom: parent.bottom
                bottomMargin: 18
                left: parent.left
                leftMargin: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 625 : 304
            }
        }
        QText {
            id : idSearchStation
            anchors.left: idChargeStattion.right
            anchors.leftMargin: 38
            anchors.verticalCenter: idChargeStattion.verticalCenter
            anchors.verticalCenterOffset: -1.5
            width: 300
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            text : TranslationsModel.STR_EV_SEARCH_STATION
            font.pixelSize: ConstantModel.FONT_SIZE_24
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: ConstantModel.FONT_SIZE_29
            color: "#a7b2c1"
        }
    }

}
