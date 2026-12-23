import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../common"
import "../../../common/ev"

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
        mod.append({name:  TranslationsModel.STR_EV_USE})
        mod.append({name:  TranslationsModel.SET_EV_DO_NOT_USE})
    }

    QEVListViewRadioButton{
        id: lsv
        anchors.left: parent.left
        anchors.leftMargin: 0
        btnWidth1: curr_popup.width
        leftImages1:[defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_p]
        middleImages1:[defineModel.co_btn_bg_list_m_s, defineModel.co_btn_bg_list_m_s, defineModel.co_btn_bg_list_m_p]
        rightImages1:[defineModel.co_btn_bg_list_r_s, defineModel.co_btn_bg_list_r_s, defineModel.co_btn_bg_list_r_p]

        leftdistanceimage: 93
        model: mod
        itemSelected: AppPHEVModel.currentRadioList
        onSignalItemSelected:{
            AppPHEVModel.currentRadioList = index
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_ONLY_LOCATION, index === 0);
        }
        onCurrentIndexChanged: {
            AppPHEVModel.currentRadioList = lsv.currentIndex
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_ONLY_LOCATION, lsv.currentIndex === 0);
        }
    }

    QText{
        id: guide
        anchors.verticalCenter: lsv.bottom
        anchors.verticalCenterOffset: 108
        anchors.horizontalCenter: parent.horizontalCenter
        width: 1176
        font.pixelSize: ConstantModel.FONT_SIZE_30
        color: ConstantModel.GENERAL_COLOR_GREY
        text: TranslationsModel.STR_EV_LIMITATION_CHARGING_TEMP_DEFINED_LOCATION
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 36
    }

    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        createModel()
        AppPHEVModel.currentRadioList= AppPHEVModel.scheLocUsed ? 0 : 1
        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATCHA_ONLY_LOCATION, AppPHEVModel.currentRadioList === 0);
    }
}
