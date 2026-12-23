import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/phev"

QPHEvMenuCardnew {
    id: root

    /************************************ PROPERTIES ************************************/
    btnWidth: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?485:353
    btnHeight: 522
    number_image: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? "_01":"_03"
    title: TranslationsModel.STR_EV_CHARGING_MANAGEMENT
    property var nextDeprtTime: AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]
    property var expectedDay: [TranslationsModel.STR_EV_SUN,TranslationsModel.STR_EV_MON,TranslationsModel.STR_EV_TUE,TranslationsModel.STR_EV_WED,TranslationsModel.STR_EV_THU,TranslationsModel.STR_EV_FRI,TranslationsModel.STR_EV_SAT ]
    property var begExpectedTime: AppPHEVModel.begExpectedTime
    property var endExpectedTime: AppPHEVModel.endExpectedTime
    property var nextDepartMonth: [TranslationsModel.STR_EV_JAN,TranslationsModel.STR_EV_FEB,TranslationsModel.STR_EV_MAR,TranslationsModel.STR_EV_APR,TranslationsModel.STR_EV_MAY,TranslationsModel.STR_EV_JUN,TranslationsModel.STR_EV_JUL, TranslationsModel.STR_EV_AUG, TranslationsModel.STR_EV_SEP, TranslationsModel.STR_EV_OCT, TranslationsModel.STR_EV_NOV, TranslationsModel.STR_EV_DEC]

    property var expectedDayFull:
       [TranslationsModel.STR_HOME_CLOCK_SUN,
        TranslationsModel.STR_HOME_CLOCK_MON,
        TranslationsModel.STR_HOME_CLOCK_TUE,
        TranslationsModel.STR_HOME_CLOCK_WED,
        TranslationsModel.STR_HOME_CLOCK_THU,
        TranslationsModel.STR_HOME_CLOCK_FRI,
        TranslationsModel.STR_HOME_CLOCK_SAT ]

    QText{
        id: idNextDepart
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 198
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: btnWidth - 30
        fontSize: isWideScreen ? ConstantModel.FONT_SIZE_31 : ConstantModel.FONT_SIZE_27
        color: ConstantModel.GENERAL_COLOR_888888
        text: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
              ? TranslationsModel.STR_EV_NEXT_DEPARTURE : (isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? TranslationsModel.STR_EV_START_DRIVING_NOT_SET : TranslationsModel.STR_EV_START_DRIVING_NOT_SET_SS_ON)
    }

    QText{
        id: idNextDepartValue
        visible: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: idNextDepart.verticalCenter
        anchors.verticalCenterOffset: isWideScreen ? 46 : 44
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: btnWidth - 30
        fontSize: isWideScreen ? ConstantModel.FONT_SIZE_31 : ConstantModel.FONT_SIZE_27
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: AppPHEVModel.timeValid ?getNextDepartureDate() : "--"
    }

    QText{
        id: idOffpeakTime
        visible: AppPHEVModel.schedValid()
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: idNextDepartValue.verticalCenter
        anchors.verticalCenterOffset: isWideScreen ? 155 : 95
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSize: isWideScreen ? ConstantModel.FONT_SIZE_31 : ConstantModel.FONT_SIZE_27
        width: btnWidth - 30
        color: ConstantModel.GENERAL_COLOR_GREY
        text: TranslationsModel.STR_EV_EXPECTED_CHARING_TIME
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_31
    }


    QText{
        id: idOffpeakTimeValue
        visible: idOffpeakTime.visible
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: idOffpeakTime.verticalCenter
        anchors.topMargin: isWideScreen ? 30.5 : 55.5
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSize: isWideScreen ? ConstantModel.FONT_SIZE_31 : ConstantModel.FONT_SIZE_27
        width: btnWidth - 30
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: isWideScreen ? expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + " - " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString : expectedDay[AppPHEVModel.schedSt_Day] + " " + begExpectedTime.clockString + "\n- " + expectedDay[AppPHEVModel.schedEnd_Day] + " " + endExpectedTime.clockString
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_32
    }

    Item{
        id: status
        visible: !AppPHEVModel.schedValid()
        anchors
        {
            top: idNextDepartValue.verticalCenter
            topMargin: isWideScreen ? 138 : 140
            left: parent.left
            leftMargin: isWideScreen ? 169 : 103
        }
        width: 162
        height: 81
        Q_ThemeImage
        {
            id: charge_status_icon
            themeSource: defineModel.phev_ic_main_charging
        }
        QText
        {
            anchors.left: charge_status_icon.right
            anchors.verticalCenter: charge_status_icon.top
            anchors.verticalCenterOffset: 40
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            fontSize: ConstantModel.FONT_SIZE_30
            width: 71
            color: ConstantModel.GENERAL_COLOR_WHITE
            text: AppPHEVModel.timeValid ? ((nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_ON) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)) : (": " + TranslationsModel.STR_OFF)
        }
    }

    Connections
    {
        target: AppPHEVModel
        onNextDepartDateChanged:
        {
            idNextDepart.text = Qt.binding(function() {return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                                                       ? TranslationsModel.STR_EV_NEXT_DEPARTURE : (isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? TranslationsModel.STR_EV_START_DRIVING_NOT_SET : TranslationsModel.STR_EV_START_DRIVING_NOT_SET_SS_ON) })
            idNextDepartValue.visible = Qt.binding(function() {return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63) })
            idNextDepartValue.text = Qt.binding(function() { return AppPHEVModel.timeValid ? getNextDepartureDate() : "--" })
            idOffpeakTime.visible = AppPHEVModel.schedValid()
            status.visible = !AppPHEVModel.schedValid()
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
    function getNextDepartureDate () {
        var day_abb = expectedDay[AppPHEVModel.nextDepartDate.getDay()];
        var day_full = expectedDayFull[AppPHEVModel.nextDepartDate.getDay()];
        var month = nextDepartMonth[AppPHEVModel.nextDepartDate.getMonth()]
        var time = nextDeprtTime.clockString;
        var result;
        switch (AppPHEVModel.curLanguage)
        {
        case APPENUMS.E_LANGUAGE_CS:
        case APPENUMS.E_LANGUAGE_DE:
        case APPENUMS.E_LANGUAGE_HR:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_IT:
            result = day_abb + " " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_FN:
            result = day_abb + " " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_SLOVENIAN:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "d. M. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_BG:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_EN_UK:
        case APPENUMS.E_LANGUAGE_SV:
        case APPENUMS.E_LANGUAGE_GREEK:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_NL:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd-MM-yyyy ") + time;
            break;
        case APPENUMS.E_LANGUAGE_HU:
            result = day_full + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "MM. dd. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_RO:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_FR:
            result = day_abb + ". " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_EN_AU:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd-MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_SK:
            result = day_abb + "., " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break
        case APPENUMS.E_LANGUAGE_PL:
            result = day_abb + "., " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM.yyyy ") + time;
            break;
        case APPENUMS.E_LANGUAGE_PT:
            result = day_abb + "., " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd-MM ") + time;
            break;
        case APPENUMS.E_LANGUAGE_DA:
            result = day_abb + "., den " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_RU:
        case APPENUMS.E_LANGUAGE_NR:
            result = day_abb + "., " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_TR:
            result = day_full + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_UKRAINIAN:
            result = day_full + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
            break;
        case APPENUMS.E_LANGUAGE_ES:
            result = day_full + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM.yyyy ") + time;
            break;
        case APPENUMS.E_LANGUAGE_KO:
            result = month + " " + AppPHEVModel.nextDepartDate.getDate() + TranslationsModel.STR_EV_DAY + " (" + day_abb + ") " + time;
            break;
        default:
            result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
            break;
        }
        return result;
    }
}
