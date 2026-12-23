import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"

QEvMenuCard {
    id: root
    /************************************ PROPERTIES ************************************/
    width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 939 : 619
    height: 189
    title: TranslationsModel.STR_EV_CHARGING_MANAGEMENT
    property var nextDeprtTime: AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]
    property var expectedDay: [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
    property var begExpectedTime: AppPHEVModel.begExpectedTime
    property var endExpectedTime: AppPHEVModel.endExpectedTime
    property var nextDepartMonth: [TranslationsModel.STR_EV_JAN,TranslationsModel.STR_EV_FEB,TranslationsModel.STR_EV_MAR,TranslationsModel.STR_EV_APR,TranslationsModel.STR_EV_MAY,TranslationsModel.STR_EV_JUN,TranslationsModel.STR_EV_JUL, TranslationsModel.STR_EV_AUG, TranslationsModel.STR_EV_SEP, TranslationsModel.STR_EV_OCT, TranslationsModel.STR_EV_NOV, TranslationsModel.STR_EV_DEC]

    QText{
        id: idNextDepart
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: contentTopMargin + 24
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        width: isWideScreen || !idNextDepartValue.visible ? 422 : 269
        fontSize: ConstantModel.FONT_SIZE_23
        color: ConstantModel.GENERAL_COLOR_GREY
        text: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
              ? ((AppPHEVModel.scheLocState && AppPHEVModel.scheLocUsed && AppPHEVModel.chargeLocationState === 0) ? TranslationsModel.STR_EV_OUT_OF_LOCATION : TranslationsModel.STR_EV_NEXT_DEPARTURE) : TranslationsModel.STR_EV_START_DRIVING_NOT_SET
    }

    QText{
        id: idNextDepartValue
        visible: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
        anchors.left: idNextDepart.right
        anchors.leftMargin: isWideScreen ? 47 : 33
        anchors.verticalCenter: idNextDepart.verticalCenter
        horizontalAlignment: isWideScreen && AppPHEVModel.timeValid? Text.AlignLeft : Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        width: isWideScreen ? 422 : 269
        fontSize: ConstantModel.FONT_SIZE_23
        color: ConstantModel.GENERAL_COLOR_GREY
        text: AppPHEVModel.timeValid ? nextDepartMonth[AppPHEVModel.nextDepartDate.getMonth()] + " " + AppPHEVModel.nextDepartDate.getDate() + (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage ? TranslationsModel.STR_EV_DAY : "") + " (" + expectedDay[AppPHEVModel.nextDepartDate.getDay()] + ") "+ nextDeprtTime.clockString : "--"
    }

    QText{
        id: idOffpeakTime
        visible: AppPHEVModel.schedValid()
        anchors.left: idNextDepart.left
        anchors.verticalCenter: idNextDepart.verticalCenter
        anchors.verticalCenterOffset: 57
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSize: ConstantModel.FONT_SIZE_27
        width: btnWidth - 48
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: isWideScreen ? TranslationsModel.STR_EV_EXPECTED_CHARING_TIME + ": " + expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + " - " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString : TranslationsModel.STR_EV_EXPECTED_CHARING_TIME + ": " + "\n" + expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + " - " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_36

    }

    Item{
        id: status
        visible: !AppPHEVModel.schedValid()
        anchors
        {
            top: idNextDepart.verticalCenter
            topMargin: 24
            horizontalCenter: parent.horizontalCenter
        }
        width: parent.width
        height: 69
        Item
        {
            id: charge_status
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen ? 250 : 106
            width: 152
            height: 69
            Q_ThemeImage
            {
                id: charge_status_icon
                themeSource: defineModel.ev_ic_sch_charging
            }
            QText
            {
                id: charge_status_text
                anchors.left: charge_status_icon.right
                anchors.leftMargin: 11
                anchors.verticalCenter: charge_status_icon.top
                anchors.verticalCenterOffset: 30
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                fontSize: ConstantModel.FONT_SIZE_30
                width: 69 + 91
                color: ConstantModel.GENERAL_COLOR_WHITE
                text: !AppPHEVModel.chargingClimateOff
                    ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_ON) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)
            }
        }

        Item
        {
            id: climate_status
            anchors.right: parent.right
            anchors.rightMargin: isWideScreen ? 294 : 101
            width: 152
            height: 69
            Q_ThemeImage
            {
                id: climate_status_icon
                themeSource: defineModel.ev_ic_sch_climate
            }
            QText
            {
                id: climate_status_text
                anchors.left: climate_status_icon.right
                anchors.leftMargin: 11
                anchors.verticalCenter: climate_status_icon.top
                anchors.verticalCenterOffset: 30
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                fontSize: ConstantModel.FONT_SIZE_30
                width: 69 + 91
                color: ConstantModel.GENERAL_COLOR_WHITE
                text: !AppPHEVModel.chargingClimateOff
                    ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_ON) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)
            }
        }
    }

    Connections
    {
        target: AppPHEVModel
        onNextDepartDateChanged:
        {
            idNextDepart.text = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                                                        ? ((AppPHEVModel.scheLocState && AppPHEVModel.scheLocUsed && AppPHEVModel.chargeLocationState === 0) ? TranslationsModel.STR_EV_OUT_OF_LOCATION : TranslationsModel.STR_EV_NEXT_DEPARTURE) : TranslationsModel.STR_EV_START_DRIVING_NOT_SET })
            idNextDepartValue.visible = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)})
            idNextDepartValue.text = Qt.binding(function() { return AppPHEVModel.timeValid ? nextDepartMonth[AppPHEVModel.nextDepartDate.getMonth()] + " " + AppPHEVModel.nextDepartDate.getDate() + (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage ? TranslationsModel.STR_EV_DAY : "") + " (" + expectedDay[AppPHEVModel.nextDepartDate.getDay()] + ") "+ nextDeprtTime.clockString : "--" })
            idOffpeakTime.visible = AppPHEVModel.schedValid()
            status.visible = !AppPHEVModel.schedValid()
            charge_status_text.text = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff
                                                             ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_ON) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)})
            climate_status_text.text = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff
                                                               ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_ON) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)})
        }
        onSchedValidChanged:
        {
            idOffpeakTime.visible = AppPHEVModel.schedValid()
            status.visible = !AppPHEVModel.schedValid()
        }
    }

    Component.onCompleted: {
        AppPHEVModel.updateNextDepartDate()
        idOffpeakTime.visible = AppPHEVModel.schedValid()
        status.visible = !AppPHEVModel.schedValid()
    }
}
