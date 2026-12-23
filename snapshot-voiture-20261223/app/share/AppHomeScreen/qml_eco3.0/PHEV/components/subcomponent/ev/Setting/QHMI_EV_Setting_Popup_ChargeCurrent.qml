import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

Item{
    id: curr_popup
    width: 1260
    height: 432
    ListModel {
        id: mod
    }

    function createModel()
    {
        mod.clear()
        mod.append({name:  TranslationsModel.STR_EV_MAXIMUM})
        mod.append({name:  TranslationsModel.STR_EV_DECELERATION})
        mod.append({name: TranslationsModel.STR_EV_LOW})
    }

    QEVListViewRadioButton{
        id: lsv
        anchors.left: parent.left
        anchors.leftMargin: 0
        btnWidth1: curr_popup.width
        leftImages1:[defineModel.co_btn_bg_list_s_108_s, defineModel.co_btn_bg_list_s_108_s, defineModel.co_btn_bg_list_s_108_p]
        leftdistanceimage: 93
        model: mod
        itemSelected: AppPHEVModel.currentRadioList
        onSignalItemSelected:{
            AppPHEVModel.currentRadioList = index
            if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_STATION){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_STATION, index);
            }
            else if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_PORTABLE, index);
            }
            else{
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_LOCATION, index);
            }
        }
    }

    QText{
        id: guide
        anchors.verticalCenter: lsv.bottom
        anchors.verticalCenterOffset: 54
        anchors.horizontalCenter: parent.horizontalCenter
        width: 1176
        font.pixelSize: ConstantModel.FONT_SIZE_30
        color: ConstantModel.GENERAL_COLOR_GREY
        text: AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_STATION ? TranslationsModel.STR_EV_CHARGING_PROBLEM_WARNING
            :(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE ? TranslationsModel.STR_EV_INCREASING_CHARGING_WARNING : TranslationsModel.STR_EV_LOCATION_CHARGING_WARNING)
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: 36
    }
    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        createModel()
        lsv.resetFocus()
        if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_STATION){
            AppPHEVModel.currentRadioList= AppPHEVModel.BatChgLvl
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_STATION, AppPHEVModel.currentRadioList)
        }
        else if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_NORMAL_PORTABLE){
            AppPHEVModel.currentRadioList = AppPHEVModel.BatAsstPwrLvl
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_PORTABLE, AppPHEVModel.currentRadioList)
        }
        else{
            AppPHEVModel.currentRadioList= AppPHEVModel.BatChgLvlCurrLoc
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_CURRENT_LOCATION, AppPHEVModel.currentRadioList)
        }
    }
}
