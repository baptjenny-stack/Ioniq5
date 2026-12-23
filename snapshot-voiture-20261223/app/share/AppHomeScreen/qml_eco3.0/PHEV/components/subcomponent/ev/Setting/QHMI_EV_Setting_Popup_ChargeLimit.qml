import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

Item{
    width: 1260
    height: 432
    QText{
        id: label
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 42
        anchors.horizontalCenter: parent.horizontalCenter
        width: 966
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_FAST ? TranslationsModel.STR_EV_FAST
            : (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL ? TranslationsModel.STR_EV_NORMAL : "")
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }

    QEVBattery{
        id: batterry
        height: 126
        anchors.left: label.left
        anchors.leftMargin: 360
        anchors.top: label.verticalCenter
        anchors.topMargin: 38
        bgImg:defineModel.ev_ic_battery_p_bg
        batteryWidth: 219
        batCapacity: (AppPHEVModel.currentBatChgLvl * defineModel.BATTERY_RANGE_COUNT)/100
        batRedImg: "ev/ev_ic_battery_p_bar"
        batGreenImg: "ev/ev_ic_battery_p_bar"
    }

    QEVSTSliderBar {
        id: progress
        anchors.top: batterry.bottom
        anchors.topMargin: 32
        anchors.horizontalCenter: parent.horizontalCenter
        value: AppPHEVModel.currentBatChgLvl/10 - 5
        maximumValue: 5
        offsetValue: 5
        imgBg: defineModel.ev_etc_charging_progress_bg
        imgBar: defineModel.ev_etc_charging_progress_bar
        onUpdateValue:
        {
            AppPHEVModel.currentBatChgLvl = value*10 + 50
            if (AppPHEVModel.currentBatChgLvl < 50)
            {
                AppPHEVModel.currentBatChgLvl = 5*10
                value = 0
            }
            console.log("AppPHEVModel.currentBatChgLvl: ", value*10)

            if( AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_FAST ){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_FAST, value*10 + 50);
            }
            else if( AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL ){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_NORMAL, value*10 + 50);
            }
        }
    }

    QText{
        id: guide
        anchors.verticalCenter: progress.bottom
        anchors.verticalCenterOffset: 71
        anchors.horizontalCenter: parent.horizontalCenter
        width: 1176
        font.pixelSize: ConstantModel.FONT_SIZE_30
        color: ConstantModel.GENERAL_COLOR_GREY
        text: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_FAST ? TranslationsModel.STR_EV_FAST_CHARGING_HELP
             : (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL ? TranslationsModel.STR_EV_NORMAL_CHARGING_HELEP : "")
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: 36
    }
    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_FAST){
            AppPHEVModel.currentBatChgLvl = AppPHEVModel.batChgLvlFast
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_FAST, AppPHEVModel.currentBatChgLvl);
        }
        else if (AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL){
            AppPHEVModel.currentBatChgLvl = AppPHEVModel.batChgLvlNormal
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_LIMIT_NORMAL, AppPHEVModel.currentBatChgLvl);
        }
    }
}
