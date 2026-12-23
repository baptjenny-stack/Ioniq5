import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../"
QButtonExtend{
    id: btn_bottom
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property var icon_btn: ["","",""]
    readonly property int  isPRESSED_ : 0
    readonly property int  isFOCUS_   : 1
    readonly property int  isNORMAL_  : 2



    property var  nextDeprtTime  : AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]

    property var expectedDayFull:
       [TranslationsModel.STR_HOME_CLOCK_SUN,
        TranslationsModel.STR_HOME_CLOCK_MON,
        TranslationsModel.STR_HOME_CLOCK_TUE,
        TranslationsModel.STR_HOME_CLOCK_WED,
        TranslationsModel.STR_HOME_CLOCK_THU,
        TranslationsModel.STR_HOME_CLOCK_FRI,
        TranslationsModel.STR_HOME_CLOCK_SAT ]

    property var expectedDay:
       [TranslationsModel.STR_EV_SUN,
        TranslationsModel.STR_EV_MON,
        TranslationsModel.STR_EV_TUE,
        TranslationsModel.STR_EV_WED,
        TranslationsModel.STR_EV_THU,
        TranslationsModel.STR_EV_FRI,
        TranslationsModel.STR_EV_SAT ]

    property var nextDepartMonth:
       [TranslationsModel.STR_EV_JAN,
        TranslationsModel.STR_EV_FEB,
        TranslationsModel.STR_EV_MAR,
        TranslationsModel.STR_EV_APR,
        TranslationsModel.STR_EV_MAY,
        TranslationsModel.STR_EV_JUN,
        TranslationsModel.STR_EV_JUL,
        TranslationsModel.STR_EV_AUG,
        TranslationsModel.STR_EV_SEP,
        TranslationsModel.STR_EV_OCT,
        TranslationsModel.STR_EV_NOV,
        TranslationsModel.STR_EV_DEC]

    property int  buttonCase: 0
    readonly property int _A: 0
    readonly property int _C: 2

    property string lable_btn_text: ""
    property int lable_btn_width: 0
    property int lable_btn_size_text: 0
    property int lable_btn_vertical_offset: 23 
    property bool isSetNextDepart :nextDeprtTime.isSet
    onButtonCaseChanged: {
        lable_next_departure.width = (buttonCase === _C) ? ((isSetNextDepart && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63) ? 627 : 825) : 372
    }

    Item{
        id: btn_next_departure
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth

        Item {
            id: next_departure_content
            width: img_next_departure.visible ? (img_next_departure.width + (isWideScreen ? 15 : 5) + next_departure_content_txt.width)
                                              : next_departure_content_txt.width
            height: parent.height
            anchors.horizontalCenter: parent.horizontalCenter

            Q_ThemeImage{
                id: img_next_departure
                visible: switch(buttonCase)
                         {
                         case _A: return (type_value_next_departure_text.visible) || (type_value_next_departure_text_err.visible  &&  !isWideScreen)
                         case _C: return (type_value_next_departure_text_err.visible  &&  !isWideScreen) || (!type_value_next_departure_text_err.visible)
                         }
                anchors.left: parent.left
                anchors.leftMargin:switch(buttonCase)
                                   {
                                   case _A: return (parent.width - width -  ( isWideScreen ? (15 + type_value_next_departure_text.width) : (9 + type_value_next_departure_text_err.width) ) )/2
                                   case _C: return !type_value_next_departure_text_err.visible ?  (parent.width - (width + 15 + type_value_next_departure_text.width))/2   : (parent.width - (width + 9 + type_value_next_departure_text_err.width))/2
                                   }
                anchors.verticalCenter: parent.verticalCenter
                width: sourceSize.width
                height: sourceSize.height
                themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ? icon_btn[isPRESSED_] : btn_bottom.isFocused ? icon_btn[isFOCUS_]  : icon_btn[isNORMAL_ ] )
            }

            Item {
                id: next_departure_content_txt
                height: parent.height
                width: switch(buttonCase)
                       {
                       case _A: return (img_next_departure.visible ? (isWideScreen ? 372+ 9+10 : 250+9+10)
                                                                   : (isWideScreen ? 520+ 9+10 : 320+9+10))
                       case _C: return (img_next_departure.visible ? (isWideScreen ? 710+ 9+10 : 390+9+10)
                                                                   : (isWideScreen ? 825+ 9+10 : 530+9+10))
                       }
                anchors.left: img_next_departure.visible ? img_next_departure.right
                                                         : parent.left
                anchors.leftMargin: img_next_departure.visible ? (isWideScreen ? 6 : 0/*15 : 9*/)
                                                               : 5 //0


                QText{
                    id: lable_next_departure
                    visible: isWideScreen ? true : false
                    width: parent.width
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.top
                    anchors.verticalCenterOffset: type_value_next_departure_text.visible ? (type_value_next_departure_text.lineCount < 2 ? 23 : 16)
                                                                                         : (type_value_next_departure_text_err.lineCount < 2 ? 23 :
                                                                                            type_value_next_departure_text_err.lineCount < 4 ? 16 : 14)
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.NoWrap
                    color: HomeThemeHelper.firstTextPHEVColor
                    opacity: mouseEnable ? 1 : 0.2
                    text: ""
                    font.pixelSize: 27
                    Component.onCompleted:
                    {
                        lable_next_departure.text = Qt.binding(function(){return lable_btn_text})
//                        lable_next_departure.font.pixelSize = Qt.binding(function(){return (lable_next_departure.contentWidth > lable_next_departure.width ? 24 : 27)})
                    }
                    onTextChanged: {
                        lable_next_departure.font.pixelSize = 27
                        if(lable_next_departure.contentWidth > lable_next_departure.width)
                            lable_next_departure.font.pixelSize = 24
                    }

                }
                QText {
                    id: type_value_next_departure_text
                    visible: (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)
                    width: parent.width
                    font.pixelSize: 24
                    lineHeight: 33
                    lineHeightMode: Text.FixedHeight
                    color: HomeThemeHelper.fifthTextPHEVColor
                    text: AppPHEVModel.timeValid ? getNextDepartureDate() : "--"
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: isWideScreen ? parent.top  : parent.verticalCenter
                    anchors.verticalCenterOffset:isWideScreen ?  58 : 0
                    wrapMode: Text.NoWrap
                    Component.onCompleted: {
                        if (contentWidth > width){
                            type_value_next_departure_text.font.pixelSize = Qt.binding(function() {return 22})
                        }
                    }

                    onTextChanged: {
                        type_value_next_departure_text.font.pixelSize = Qt.binding(function() {return 24})
                        if (type_value_next_departure_text.contentWidth > type_value_next_departure_text.width){
                            type_value_next_departure_text.font.pixelSize = Qt.binding(function() {return 22})
                        }
                    }
                }

                QText {
                    id: type_value_next_departure_text_err
                    visible: !type_value_next_departure_text.visible
                    width: parent.width
                    font.pixelSize: 22
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 22
                    wrapMode: Text.WordWrap
                    color: HomeThemeHelper.fifthTextPHEVColor
                    text: TranslationsModel.STR_EV_NEXT_DEPARTURE_GUIDE
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: isWideScreen ? parent.top  : parent.verticalCenter
                    anchors.verticalCenterOffset:isWideScreen ? (type_value_next_departure_text_err.lineCount < 2 ? 58 :
                                                                 type_value_next_departure_text_err.lineCount === 2 ? (47 + 21 * (type_value_next_departure_text_err.lineCount - 1)/2) : (39 + 21 * (type_value_next_departure_text_err.lineCount - 1)/2))
                                                              : (-(type_value_next_departure_text_err.lineCount - 1) / (31 / 2))
                    Component.onCompleted: {
                        type_value_next_departure_text_err.text = Qt.binding(function() {return  TranslationsModel.STR_EV_NEXT_DEPARTURE_GUIDE})
                        if(type_value_next_departure_text_err.lineCount > 1 && type_value_next_departure_text_err.lineCount < 3)
                        {
                            type_value_next_departure_text_err.font.pixelSize =  21
                            type_value_next_departure_text_err.lineHeight = 21
                        }
                        else if(type_value_next_departure_text_err.lineCount > 2)
                        {
                            type_value_next_departure_text_err.font.pixelSize =  19
                            type_value_next_departure_text_err.lineHeight = 19
                        }
                        else{

                        }
                    }
                }

                Connections {
                    target: AppPHEVModel
                    onNextDepartDateChanged:
                    {
                        type_value_next_departure_text.visible = Qt.binding(function() { return (nextDeprtTime.isSet && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63)})
                        type_value_next_departure_text.text = Qt.binding(function() { return AppPHEVModel.timeValid ? getNextDepartureDate() : "--" })

                    }
                }
            }


        }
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
                result = day_abb + " " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
                break;
            case APPENUMS.E_LANGUAGE_SK:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
                break
            case APPENUMS.E_LANGUAGE_PL:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM.yyyy ") + time;
                break;
            case APPENUMS.E_LANGUAGE_PT:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd-MM ") + time;
                break;
            case APPENUMS.E_LANGUAGE_DA:
                result = day_abb + ", den " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
                break;
            case APPENUMS.E_LANGUAGE_RU:
            case APPENUMS.E_LANGUAGE_NR:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
                break;
            case APPENUMS.E_LANGUAGE_TR:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd.MM. ") + time;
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
            case APPENUMS.E_LANGUAGE_CN_TC:
                result = Qt.formatDate(AppPHEVModel.nextDepartDate, "M ") + "月"+ Qt.formatDate(AppPHEVModel.nextDepartDate, " d ") + "日"+ "（" + day_abb + "）" + time;
                break;
            default:
                result = day_abb + ", " + Qt.formatDate(AppPHEVModel.nextDepartDate, "dd/MM ") + time;
                break;
            }
            return result;
        }

    Component.onCompleted: {
        AppPHEVModel.updateNextDepartDate()
    }
}
