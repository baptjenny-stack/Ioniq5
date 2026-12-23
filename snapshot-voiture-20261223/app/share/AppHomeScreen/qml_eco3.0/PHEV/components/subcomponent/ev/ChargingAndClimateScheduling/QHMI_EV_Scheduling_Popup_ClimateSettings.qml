import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../common"
import "../../../common/ev"

Item{

    QHMI_NumChange_ECO_3{
        id: idTempSet
        anchors.left: parent.left
        anchors.leftMargin: 70
        anchors.top: parent.top
        anchors.topMargin: 70
        width: 259

        _buttonUp.icons: [defineModel.ev_btn_temp_n,defineModel.ev_btn_temp_f,defineModel.ev_btn_temp_p,defineModel.ev_btn_temp_d]
        _buttonDown.icons: [defineModel.ev_btn_temp_n,defineModel.ev_btn_temp_f,defineModel.ev_btn_temp_p,defineModel.ev_btn_temp_d]
        _buttonMid:  defineModel.ev_bg_temp_box_n
        _buttonMidProperty.height: 105
        _buttonMidProperty.width: 259


        value: AppPHEVModel.climateScheUnitStr === "℃" ? AppPHEVModel.tmpClimateScheVal.toFixed(1)+AppPHEVModel.climateScheUnitStr
                                                       : AppPHEVModel.tmpClimateScheVal.toFixed(0) + AppPHEVModel.climateScheUnitStr
        btnUpEnable: Math.floor(AppPHEVModel.tmpClimateScheVal) < AppPHEVModel.maxClimateScheVal
        btnDownEnable: Math.ceil(AppPHEVModel.tmpClimateScheVal) > AppPHEVModel.minClimateScheVal
        onButtonDnClicked: {
            AppPHEVModel.climateScheUnitStr === "℃" ? AppPHEVModel.tmpClimateScheVal = AppPHEVModel.tmpClimateScheVal - 0.5 :AppPHEVModel.tmpClimateScheVal = AppPHEVModel.tmpClimateScheVal - 1
            if( Math.ceil(AppPHEVModel.tmpClimateScheVal) < AppPHEVModel.minClimateScheVal ) AppPHEVModel.tmpClimateScheVal = AppPHEVModel.minClimateScheVal;
            if( Math.floor(AppPHEVModel.tmpClimateScheVal) > AppPHEVModel.maxClimateScheVal ) AppPHEVModel.tmpClimateScheVal = AppPHEVModel.maxClimateScheVal;
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CLIMATE_SCHEDULE, AppPHEVModel.tmpClimateScheVal)
        }
        onButtonUpClicked: {
            AppPHEVModel.climateScheUnitStr === "℃" ? AppPHEVModel.tmpClimateScheVal = AppPHEVModel.tmpClimateScheVal + 0.5 :AppPHEVModel.tmpClimateScheVal = AppPHEVModel.tmpClimateScheVal + 1
            if( Math.ceil(AppPHEVModel.tmpClimateScheVal) < AppPHEVModel.minClimateScheVal ) AppPHEVModel.tmpClimateScheVal = AppPHEVModel.minClimateScheVal;
            if( Math.floor(AppPHEVModel.tmpClimateScheVal) > AppPHEVModel.maxClimateScheVal ) AppPHEVModel.tmpClimateScheVal = AppPHEVModel.maxClimateScheVal;
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CLIMATE_SCHEDULE, AppPHEVModel.tmpClimateScheVal)
        }
    }

    QButton{
        id: idDefrost
        anchors.left: idTempSet.right
        anchors.leftMargin: 37
        anchors.verticalCenter: idTempSet.verticalCenter
        width: 165
        height: 119

        icons: [defineModel.ev_btn_climate_n,defineModel.ev_btn_climate_f,defineModel.ev_btn_climate_p,defineModel.ev_btn_climate_d]

        onReleased: {
            AppPHEVModel.tmpClimateDefrost = !AppPHEVModel.tmpClimateDefrost
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_DEFROST, AppPHEVModel.tmpClimateDefrost)
        }


        Q_ThemeImage {
            id: ic_climate_1
            height: sourceSize.height
            width: sourceSize.width
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 25
            themeSource: AppPHEVModel.tmpClimateDefrost ? defineModel.ev_etc_auto_on : defineModel.ev_etc_auto_off
        }

        Q_ThemeImage {
            id: ic_climate_2
            width: 80
            height: 65
            anchors.right: idDefrost.right
            anchors.rightMargin: 26
            anchors.verticalCenter: parent.verticalCenter
            themeSource: (idDefrost.mousePressed | idDefrost.mousePresseLong) ? defineModel.ev_ic_defog_p : defineModel.ev_ic_defog_n
        }

    }

    Q_ThemeImage{
        id: idSeparator
        anchors.left: idDefrost.right
        anchors.leftMargin: 67
        anchors.verticalCenter: idDefrost.verticalCenter
        width: 2
        themeSource: defineModel.ev_etc_divider
    }

    QText{
        anchors.right: parent.right
        anchors.rightMargin: 48
        width: 532
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: HomeThemeHelper.normalTextEVColor
        lineHeight: 42
        lineHeightMode: Text.FixedHeight
        text: TranslationsModel.STR_EV_SCHEDULED_CLIMATE_HELP
        anchors.verticalCenter: idSeparator.verticalCenter
    }

    Connections
    {
        target: AppPHEVModel
        onMinClimateScheValChanged:
        {
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_DEFROST, AppPHEVModel.tmpClimateDefrost)
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CLIMATE_SCHEDULE, AppPHEVModel.tmpClimateScheVal)
        }
    }

    Component.onCompleted:
    {
        AppPHEVModel.clearTempSettings()
        AppPHEVModel.tmpClimateScheVal = AppPHEVModel.isClmScheValid ? AppPHEVModel.climateScheVal : (AppPHEVModel.climateScheUnitStr === "℃" ? 24 : AppPHEVModel.check_m_tempDispSts()=== 1? 76: 75)
        AppPHEVModel.tmpClimateDefrost = AppPHEVModel.climateDefrost
        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_DEFROST, AppPHEVModel.tmpClimateDefrost)
        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_CLIMATE_SCHEDULE, AppPHEVModel.tmpClimateScheVal)
    }
}
