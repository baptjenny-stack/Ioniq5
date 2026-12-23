import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

QItem{
    id: root

    property int indexeditMode: -1
    property int tmp: -1


    //property bool isStopTimer: AppSettingModel.isPopupApp
    property bool isBtnVisible: true

    property bool pickerType: false  //false : big type // true: small type

    readonly property int _NUMBER0: 0
    readonly property int _NUMBER1: 1
    readonly property int _NUMBER2: 2

    // model for the TimePicker
    property var model
    // previous value AmPm
    property int preClockHour: model.clockHour

    function onclockTimeFormatChanged() {
        if(AppPHEVModel.isTimeFormat12) {
            model.clockHour = model.clockHour % 12
        } else {
            model.clockHour = model.clockHour + 12
        }
        calendarCalcHour(0)
    }

    function onDayLightSaveTimeChanged() {
        if(model.clockDayLightSaveTime) {
            calendarCalcHour(1)
        } else {
            calendarCalcHour(-1)
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    QHMI_NumChange_ECO_3 {
        id: hour
        _buttonUp.icons:pickerType ? [defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                   : [defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
        _buttonDown.icons:pickerType ?[defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                     :[defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
        _buttonMid: pickerType ?defineModel.ev_bg_box_78_n
                                    :defineModel.ev_bg_box_105_n
        anchors.left: parent.left
        unit: TranslationsModel.STR_EV_HOUR
        unitColor: HomeThemeHelper.normalTextEVColor
        value: model.isSet && model.clockHour < 31 && model.clockMin < 63? ((model.clockFormat12|| (model.clockHour > 9))? model.clockHour : "0" + model.clockHour) : "--"
        editMode: indexeditMode === 3
        btnUpVisible: isBtnVisible
        btnDownVisible: isBtnVisible
        numChangeType: pickerType
        onButtonPressed: {
            indexeditMode=-1
        }
        onButtonUpClicked: {
            console.log(">>>>>>>>>>>>>  4 1")
            indexeditMode=-1
            model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcHour(1) : calendarCalcHour(0)
        }
        onButtonDnClicked: {
            console.log(">>>>>>>>>>>>>  4 2")
            indexeditMode=-1
            model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcHour(-1) : calendarCalcHour(0)
        }

        onButtonUpPressedAndHold: {
            console.log(">>>>>>>>>>>>>  4 3")
            indexeditMode=-1
        }

        onButtonDnPressedAndHold: {
            console.log(">>>>>>>>>>>>>  4 4")
            indexeditMode=-1
        }
        onButtonCanceled: {
            console.log(">>>>>>>>>>>>>  4 5")
        }
    }

    Q_ThemeImage {
        id: imgColon
        themeSource: AppPHEVModel.curLanguage === APPENUMS.E_LANGUAGE_FN ? defineModel.ev_ic_dot : defineModel.set_ic_colon
        width: sourceSize.width
        height: sourceSize.height
        anchors {
            left: hour.right
            verticalCenter: hour.verticalCenter
        }
    }

    Row {
        id: rowMinute_timeFormat
        spacing: 12
        anchors {
            left: hour.right
            leftMargin: 30
        }
        QHMI_NumChange_ECO_3 {
            id: minute
            _buttonUp.icons:pickerType ? [defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                        :[defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
            _buttonDown.icons:pickerType ?[defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                         :[defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
            _buttonMid:pickerType ?defineModel.ev_bg_box_78_n
                                        :defineModel.ev_bg_box_105_n
            unit: TranslationsModel.STR_EV_MIN
            unitColor: HomeThemeHelper.normalTextEVColor
            value: model.isSet && model.clockHour < 31 && model.clockMin < 63 ? (model.clockMin < 10?"0"+model.clockMin:model.clockMin) : "--"
            editMode: indexeditMode === 4
            btnUpVisible: isBtnVisible
            btnDownVisible: isBtnVisible
            numChangeType: pickerType

            onButtonPressed: {
                indexeditMode=-1
            }
            onButtonUpClicked: {
                console.log(">>>>>>>>>>>>>  5 1")
                indexeditMode=-1
                model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcMin(10) : calendarCalcMin(0)
            }
            onButtonDnClicked: {
                console.log(">>>>>>>>>>>>>  5 2")
                indexeditMode=-1
                model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcMin(-10) : calendarCalcMin(0)
            }

            onButtonUpPressedAndHold: {
                console.log(">>>>>>>>>>>>>  5 3")
                indexeditMode=-1
            }

            onButtonDnPressedAndHold: {
                console.log(">>>>>>>>>>>>>  5 4")
                indexeditMode=-1
            }
            onButtonCanceled: {
                console.log(">>>>>>>>>>>>>  5 5")
            }
        }
        QHMI_NumChange_ECO_3 {
            id: amPM
            _buttonUp.icons:pickerType ? [defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                       : [defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
            _buttonDown.icons:pickerType ?[defineModel.ev_btn_time_h60_n,defineModel.ev_btn_time_h60_f,defineModel.ev_btn_time_h60_p,defineModel.ev_btn_time_h60_d]
                                         :[defineModel.ev_btn_time_h75_n,defineModel.ev_btn_time_h75_f,defineModel.ev_btn_time_h75_p,defineModel.ev_btn_time_h75_d]
            _buttonMid:pickerType ?defineModel.ev_bg_box_78_n
                                        :defineModel.ev_bg_box_105_n
            editMode: indexeditMode === 5
            visible: model.clockFormat12
            value: model.isSet && model.clockHour < 31 && model.clockMin < 63 ? ((model.clockAmPm)? TranslationsModel.STR_EV_AM : TranslationsModel.STR_EV_PM) : "--"
            valueColor: HomeThemeHelper.firstTextPHEVColor
            unit: ""
            btnUpEnable: true //value === TranslationsModel.STR_EV_PM
            btnDownEnable: true //value === TranslationsModel.STR_EV_AM
            numChangeType: pickerType
            btnUpVisible: /*isBtnVisible*/ true
            btnDownVisible: /*isBtnVisible*/ true
//            onButtonPressed: {
//                indexeditMode=-1
//            }
            onButtonUpClicked: {
                indexeditMode=-1
                model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcAmPm(1) : calendarCalcAmPm(0)
            }
            onButtonDnClicked: {
                indexeditMode=-1
                model.isSet && model.clockHour < 31 && model.clockMin < 63? calendarCalcAmPm(-1) : calendarCalcAmPm(0)
            }
            //            onButtonUpPressedAndHold: {calendarCalcAmPm(1)}
            //            onButtonDnPressedAndHold: {calendarCalcAmPm(-1)}
        }
    }

    ListModel
    {
        id: _listItem
    }

    function getTypeTime(number)
    {
        if(_listItem.count > 0)
        {
            return _listItem.get(number)._TYPE_TIME;
        }
        else return ""
    }

    function getString(number)
    {
        if(_listItem.count > 0)
        {
            return _listItem.get(number)._LABEL;
        }
        else return ""
    }

    function calendarCalcHour(ex){
        if(0 === ex)
        {
            //set default value
            model.isSet = true
            if(AppPHEVModel.isTimeFormat12)
            {
                model.clockHour = 12
            }else
            {
                model.clockHour = 0
            }
            model.clockMin = 0
            model.clockAmPm = true
            return;
        }

        console.log("calendarCalcHour ex = " + ex)
        model.isSet = true
        preClockHour = model.clockHour
        model.clockHour = model.clockHour + ex
        if(!model.clockFormat12) {
            if(model.clockHour > 23) {
                model.clockHour = 0
            }
            if(model.clockHour < 0) {
                model.clockHour = 23
            }
        } else {
            if(model.clockHour > 12) {
                model.clockHour = 1
            }
            if((model.clockHour === 12 && preClockHour === 11) || (model.clockHour === 11 && preClockHour === 12)) {
                calendarCalcAmPm(1)
            }
            if(model.clockHour < 1) {
                model.clockHour = 12
            }
        }
    }

    function calendarCalcMin(ex){
        if(0 === ex)
        {
            //set default value
            model.isSet = true
            if(AppPHEVModel.isTimeFormat12)
            {
                model.clockHour = 12
            }else
            {
                model.clockHour = 0
            }
            model.clockMin = 0
            model.clockAmPm = true
            return;
        }
        model.isSet = true
        model.clockMin = model.clockMin + ex
        if(model.clockMin > 59)
            model.clockMin = 0
        if(model.clockMin < 0)
            model.clockMin = 50
    }

    function calendarCalcAmPm(ex){
        if(0 === ex)
        {
            //set default value
            model.isSet = true
            model.clockHour = 12
            model.clockMin = 0
            model.clockAmPm = 1
            return;
        }
        model.isSet = true
        model.clockAmPm = !model.clockAmPm
    }

}


