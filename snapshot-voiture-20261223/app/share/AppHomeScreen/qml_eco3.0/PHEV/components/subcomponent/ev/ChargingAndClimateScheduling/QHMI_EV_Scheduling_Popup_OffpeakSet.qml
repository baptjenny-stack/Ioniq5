import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../common"
import "../../../common/ev"

Item{
    property var begOffPeakTime: AppPHEVModel.tmpBegOffPeak
    property var endOffPeakTime: AppPHEVModel.tmpEndOffPeak
    property bool isTimeFormat12: AppPHEVModel.isTimeFormat12

    QText {
        id: start
        anchors.left: parent.left
        anchors.leftMargin: isTimeFormat12 ? 50 : 156
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 15
        verticalAlignment: Text.AlignLeft
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: ConstantModel.FONT_SIZE_30
        color: HomeThemeHelper.firstTextPHEVColor 
        font.family: "HKMC_FONT_R"
        text: TranslationsModel.STR_EV_START
    }

    QTimePicker_ECO3{
        id: idOffpeakBeg
        anchors.left: start.left
        anchors.top: start.verticalCenter
        anchors.topMargin: 36
        width: isTimeFormat12 ? 519 : 348
        height: 212
        pickerType: true //false : big type // true: small type
        model: begOffPeakTime
    }
    Q_ThemeImage{
        id: idDash
        themeSource: defineModel.ico_ev_dash
        anchors.left: idOffpeakBeg.right
        anchors.leftMargin: isTimeFormat12 ? 13 : 78
        anchors.verticalCenter: idOffpeakBeg.verticalCenter
    }

    QText {
        id: end
        anchors.left: idDash.right
        anchors.leftMargin: isTimeFormat12 ? 13 : 87
        anchors.verticalCenter: start.verticalCenter
        verticalAlignment: Text.AlignLeft
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: ConstantModel.FONT_SIZE_30
        color: HomeThemeHelper.firstTextPHEVColor 
        font.family: "HKMC_FONT_R"
        text: TranslationsModel.STR_EV_END
    }

    QTimePicker_ECO3{
        id: idOffpeakEnd
        anchors.left: end.left
        anchors.top: idOffpeakBeg.top
        width: isTimeFormat12 ? 519 : 348
        height: 212
        pickerType: true  //false : big type // true: small type
        model: endOffPeakTime
    }
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////
    QEvRadioButton{
        id: idRadioBtn
        anchors.top: parent.top
        anchors.topMargin:  280
        anchors.left: parent.left
        radioBtnWidth: 1260
        radioBtnHeight: 75
        spacing: 0
        btnModel: [{"btnText":TranslationsModel.STR_EV_OFF_PEAK_TIME_PRIORITY},{"btnText":TranslationsModel.STR_EV_OFF_PEAK_TIME_ONLY}]
        onSelectedIndexChanged: AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CHARGING_MODE, selectedIndex)
    }
    Component.onCompleted:
    {
        console.log("test AppPHEVModel.chargingMode " + AppPHEVModel.chargingMode)
        AppPHEVModel.clearTempSettings()
        if(begOffPeakTime.clockHour === 31 || begOffPeakTime.clockMin >= 63 || endOffPeakTime.clockHour === 31 || endOffPeakTime.clockMin >= 63 || !begOffPeakTime.isSet || !endOffPeakTime.isSet)
        {
            begOffPeakTime.clockHour = 31
            endOffPeakTime.clockHour = 31
            idRadioBtn.selectedIndex = 0
        }else
        {
            AppPHEVModel.chargingMode == 1 ? idRadioBtn.selectedIndex = 1 : idRadioBtn.selectedIndex = 0
        }

        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CHARGING_MODE, idRadioBtn.selectedIndex)
        AppPHEVModel.currentRadioList = Qt.binding(function(){ return idRadioBtn.selectedIndex })
    }
}
