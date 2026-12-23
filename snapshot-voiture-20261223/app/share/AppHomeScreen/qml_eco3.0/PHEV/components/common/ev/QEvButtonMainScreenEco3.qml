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

             property int   typeValue             : 0
    readonly property int   typeNextDeparture     : 0
    readonly property int   typeScheduledCharging : 1
    readonly property int   typeDischarging       : 2

    property var  nextDeprtTime  : AppPHEVModel.nextDeprtTimeList[AppPHEVModel.nextDepartId]
    property var  begOffPeakTime : AppPHEVModel.begOffPeakTime
    property var  endOffPeakTime : AppPHEVModel.endOffPeakTime
    property var  begExpectedTime: AppPHEVModel.begExpectedTime
    property var  endExpectedTime: AppPHEVModel.endExpectedTime
    property bool scheChrgState  : AppPHEVModel.scheChrgState
    property bool scheClmtState  : AppPHEVModel.scheClmtState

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
    property bool  _V2G_SUPPORT: AppPHEVModel.supportV2G
    property bool  _V2L_SUPPORT:   AppPHEVModel.supportV2L
    property bool isSetNextDepart :nextDeprtTime.isSet
    property bool isDepartureTimeActive : btn_bottom.isSetNextDepart && ((AppPHEVModel.selectedNextDprtId1 && AppPHEVModel.nextDepartId === 0) || (AppPHEVModel.selectedNextDprtId2 && AppPHEVModel.nextDepartId === 1)) && nextDeprtTime.repeatDaysFlag !== 0 && nextDeprtTime.clockHour !== 31 && nextDeprtTime.clockMin < 63
    property var nextDepartureTextWidth: (buttonCase === _C) ? (btn_bottom.isWideScreen ? (img_next_departure.visible ? 627 : 825)
                                                                                        : (img_next_departure.visible ? 250 : 320))
                                                             : (btn_bottom.isWideScreen ? (img_next_departure.visible ? 435 : 520)
                                                                                        : (img_next_departure.visible ? 298 : 537))
    property bool isScheduledChargingAndClimateEnable: true

    onButtonCaseChanged: {
        lable_next_departure.width = Qt.binding(function(){ return btn_bottom.nextDepartureTextWidth})
    }

    Item{
        id: btn_next_departure
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth
        visible: typeValue === typeNextDeparture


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
                       case _A: return (img_next_departure.visible ? (isWideScreen ? 391 : 269)     //372+ 9+10 : 250+9+10)
                                                                   : (isWideScreen ? 539 : 339))    //520+ 9+10 : 320+9+10))
                       case _C: return (img_next_departure.visible ? (isWideScreen ? 729 : 409)     //710+ 9+10 : 390+9+10)
                                                                   : (isWideScreen ? 844 : 549))    //825+ 9+10 : 530+9+10))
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
                    visible: btn_bottom.isDepartureTimeActive
                    width: parent.width
                    font.pixelSize: 24
                    lineHeight: 33
                    lineHeightMode: Text.FixedHeight
                    color: HomeThemeHelper.fifthTextPHEVColor
                    text: AppPHEVModel.timeValid ? getNextDepartureDate() : "--"   //TODO
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: isWideScreen ? parent.top  : parent.verticalCenter
                    anchors.verticalCenterOffset:isWideScreen ?  58 : 0
                    wrapMode: Text.NoWrap
                    Component.onCompleted: {
                        if (contentWidth > width){
                            font.pixelSize = Qt.binding(function() {return 22})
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
                        type_value_next_departure_text.visible = Qt.binding(function() { return btn_bottom.isDepartureTimeActive})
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

    Item{
        id: btn_scheduled_charging
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth
        visible: typeValue === typeScheduledCharging

            Q_ThemeImage{
                id: img_scheduled_charging
                anchors.left: parent.left
                anchors.leftMargin: isWideScreen ? ((lable_scheduled_charging.contentWidth > lable_scheduled_charging.width) ?   (parent.width - (width + 15 + lable_scheduled_charging.contentWidth))/2 : (parent.width - (width + 15 + lable_scheduled_charging.width))/2 )
                                                 : (parent.width - (width + 25 + type_value_scheduledcharging.width))/2
                anchors.verticalCenter: parent.verticalCenter
                opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2
                width: sourceSize.width
                height: sourceSize.height
                themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ? icon_btn[isPRESSED_] : btn_bottom.isFocused ? icon_btn[isFOCUS_]  : icon_btn[isNORMAL_ ] )
            }

            QText{
                id: lable_scheduled_charging
                visible: isWideScreen ? true : false
                anchors.left: img_scheduled_charging.right
                anchors.leftMargin: 15
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: lable_btn_vertical_offset
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                color: HomeThemeHelper.firstTextPHEVColor
                opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2   //update folow UX 201015 , when charg off and climate off , the lable will opacity 20%
                text: ""
                width: 627
                onTextChanged: {
                    lable_scheduled_charging.font.pixelSize = 27
                    if(lable_scheduled_charging.contentWidth > lable_scheduled_charging.width)
                    {
                        lable_scheduled_charging.font.pixelSize = 24
                    }
                }
                Component.onCompleted: {
                    lable_scheduled_charging.text = Qt.binding(function(){ return btn_bottom.lable_btn_text})
                }


            }

                Item {
                    id: type_value_scheduledcharging
                    height: 33
                    width: isWideScreen ? 627 : (icon_1.width +status_charging.width + 30 + icon_2.width +status_climate.width + 23)
                    anchors.left:img_scheduled_charging.right
                    anchors.leftMargin: isWideScreen ? 15 : 25
                    anchors.verticalCenter:isWideScreen ? parent.top : parent.verticalCenter
                    anchors.verticalCenterOffset:isWideScreen ? 58 : 0

                    Q_ThemeImage{
                        id: icon_1
                        width: sourceSize.width
                        height: sourceSize.height
                        themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ?  defineModel.ev_ic_charging_p : btn_bottom.isFocused ? defineModel.ev_ic_charging_f  : defineModel.ev_ic_charging_n )
                        opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2
                        anchors.left: parent.left
                        anchors.leftMargin:isWideScreen ? (type_value_scheduledcharging.width - (icon_1.width + 15 + status_charging.width + 63 + icon_2.width + 15 + status_climate.width))/2
                                                        : (type_value_scheduledcharging.width - (icon_1.width +status_charging.width + 30 + icon_2.width +status_climate.width + 23))/2
                    }

                    QText {
                        id: status_charging
                        width:isWideScreen ? 105 : 80
                        font.pixelSize: 24
                        color: HomeThemeHelper.fifthTextPHEVColor
                        text:!AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                              : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)
                        opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_1.right
                        anchors.leftMargin: 15
                        anchors.verticalCenter: icon_1.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                    }

                    Q_ThemeImage{
                        id: icon_2
                        width: sourceSize.width
                        height: sourceSize.height
                        themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ?  defineModel.ev_ic_climate_01_p : btn_bottom.isFocused ? defineModel.ev_ic_climate_01_f  : defineModel.ev_ic_climate_01_n )
                        opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_1.right
                        anchors.leftMargin:isWideScreen ?  183 : 119
                    }

                    QText {
                        id: status_climate
                        width:isWideScreen ? 105 : 80
                        font.pixelSize: 24
                        color: HomeThemeHelper.fifthTextPHEVColor
                        text:!AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON): (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                              : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)
                        opacity: btn_bottom.isScheduledChargingAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_2.right
                        anchors.leftMargin: 15
                        anchors.verticalCenter: icon_2.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                    }

                    Connections
                    {
                        target: AppPHEVModel
                        onNextDepartDateChanged:
                        {
                            status_charging.text = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                                                                                   : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)})
                            status_climate.text  = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                                                                                   : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)})
                        }
                    }
                }
    }

    Item{
        id: btn_discharging
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth
        visible: typeValue === typeDischarging

            Q_ThemeImage{
                id: img_discharging
                anchors.left: parent.left
                anchors.leftMargin: type_value_Discharging.visible   ? ( isWideScreen ? (btn_discharging.width - (width + 15 + 347))/2 : (btn_discharging.width - (width + 30 + 239))/2) /*V2G and V2L on*/
                                                                     : ( isWideScreen ? (btn_discharging.width - (width + 15 + 347))/2 : 36)  /*V2G or V2L on*/
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 60
                themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ? icon_btn[isPRESSED_] : btn_bottom.isFocused ? icon_btn[isFOCUS_]  : icon_btn[isNORMAL_ ] )
            }

            QText{
                id: lable_discharging
                anchors.left: img_discharging.right
                anchors.leftMargin:  15
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: lable_btn_vertical_offset
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                color: HomeThemeHelper.firstTextPHEVColor
                text: ""
                width:  347//lable_btn_width
                visible: isWideScreen ? true : false
                onTextChanged: {
                    lable_discharging.wrapMode = Qt.binding(function() {return Text.NoWrap})
                    lable_discharging.font.pixelSize = 27
                    lable_discharging.maximumLineCount = 1
                    if(lable_discharging.contentWidth > lable_discharging.width)
                    {
                        lable_discharging.wrapMode = Qt.binding(function() {return Text.WordWrap})
                        lable_discharging.font.pixelSize = 18
                        lable_discharging.maximumLineCount = 2
                    }
                }
                Component.onCompleted: {lable_discharging.text = Qt.binding(function(){return lable_btn_text})}



            }

            Item {
                id: type_value_Discharging
                height:30
                width:  isWideScreen ? 254 : 239
                anchors.left: img_discharging.right
                anchors.leftMargin:isWideScreen ? 44 : 30
                anchors.verticalCenter:isWideScreen ? parent.top : parent.verticalCenter
                anchors.verticalCenterOffset:isWideScreen ? 58 : 0
                visible: (_V2G_SUPPORT) && (_V2L_SUPPORT)


                Q_ThemeImage {
                    id: text_V2G
                    height: 30
                    width: 60
                    themeSource: !btn_bottom.mouseEnable ? defineModel.ev_ic_v2x_d  : defineModel.ev_ic_v2x_n
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }

                Q_ThemeImage {
                    id: text_V2L
                    width: 60
                    height: 30
                    themeSource: !btn_bottom.mouseEnable ?  defineModel.ev_ic_v2l_d :  defineModel.ev_ic_v2l_n
                    anchors.left: text_V2G.right
                    anchors.leftMargin:isWideScreen ? 134 : 119
                    anchors.verticalCenter: text_V2G.verticalCenter
                }
            }

            Item{
                id: id_V2X_case2
                visible: !type_value_Discharging.visible
                width: isWideScreen ? 347 : (!_V2L_SUPPORT ? (60 + 9 + 65) : (60))
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset:isWideScreen ? 16 : 0
                anchors.left: img_discharging.right
                anchors.leftMargin: isWideScreen ? 15 :(_V2L_SUPPORT ? (402 - (36 + 60 + 60))/2 : (402 - (36 + 60 + 60 + 9 + 65))/2 )  //  402 is width of button
                Q_ThemeImage {
                    id: text_V2X_case2
                    height: sourceSize.height
                    width: sourceSize.width
                    themeSource: if(_V2L_SUPPORT)
                          {
                             defineModel.ev_ic_v2l_n// "V2L"
                          }else
                             defineModel.ev_ic_v2x_n// "V2G"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: if(_V2L_SUPPORT)
                                        {
                                          isWideScreen ?  (347 - 60)/2 : 0 //  347 is width of item include img v2x and text status
                                        }else
                                          isWideScreen ? (347 - (60 + 9 + 65))/2 : 0 //  347 is width of item include img v2x and text status
                }
            }

    }
    Component.onCompleted: {
        AppPHEVModel.updateNextDepartDate()
    }
}
