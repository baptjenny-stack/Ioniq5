import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../common"
import "../../../common/ev"

Item{
    property var nextDeprtTime: AppPHEVModel.tmpNextDprtTime
    property bool isTimeFormat12: AppPHEVModel.isTimeFormat12

    QTimePicker_ECO3{
        id: idTimePicker
        anchors.left: parent.left
        anchors.leftMargin: isTimeFormat12 ? 56 : 141
        anchors.top: parent.top
        anchors.topMargin: 34
        width: isTimeFormat12 ? 519 : 348
        height: 291
        model: nextDeprtTime
    }

    QCustomVerticalImage{
        id: idDivider
        anchors.top: parent.top
        anchors.topMargin: 29
        anchors.left: idTimePicker.right
        anchors.leftMargin: isTimeFormat12 ? 49 : 136
        anchors.bottom: idTimePicker.bottom
        anchors.bottomMargin: -1
        imagePath: "ev/ev_etc_divider"
    }

    QText{
        anchors.left: idDivider.right
        anchors.leftMargin: 53
        width: 527
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: HomeThemeHelper.normalTextColor
        lineHeight: 42
        lineHeightMode: Text.FixedHeight
        text: AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_PHEV ? TranslationsModel.STR_PHEV_SC_DEPARTURE_TIME_NO_LINE : TranslationsModel.STR_EV_SCHEDULED_CHARE_CLIMATE_HELP
        anchors.verticalCenter: idTimePicker.verticalCenter
    }

    QCustomImage{
        anchors.top: idTimePicker.bottom
        anchors.topMargin: 30
        anchors.left: parent.left
        anchors.leftMargin: 3
        anchors.right: parent.right
        anchors.rightMargin: 3
        imagePath: "general/co_bg_list_line"
    }

    QDayOfWeekPicker_ECO_3{
        anchors.bottom: parent.bottom
        label: TranslationsModel.STR_EV_REPEAT
        selectedValue: nextDeprtTime.repeatDaysFlag
        onSelectedValueChanged: nextDeprtTime.repeatDaysFlag = selectedValue
    }

    Component.onCompleted:
    {
        if(nextDeprtTime.clockHour === 31 || nextDeprtTime.clockMin >= 63)
        {
            nextDeprtTime.repeatDaysFlag = 0
        }
    }
}
