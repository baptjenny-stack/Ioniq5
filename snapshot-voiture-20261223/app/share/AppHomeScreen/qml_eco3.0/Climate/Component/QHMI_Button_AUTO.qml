import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import "../../component/common"

QHMI_Button //Button "Auto"
{
    width: 230
    height: 90
    property bool isDay: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    btnWidth: 230
    btnHeight: 90
    icons: ["", "", ""]
    sourceToggle_p: "image://AppHomeScreen/climate/clm_btn_led_on.png"
    sourceToggle_n: "image://AppHomeScreen/climate/clm_btn_led_off.png"
    leftImages: ["", "", "", "", ""]
    middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
    rightImages: ["", "", "", "", ""]
    label: TranslationsModel.STR_CLIMATE_AUTO
    txtColor: isAuto? HomeThemeHelper.selectedTextClimateButtonColor : HomeThemeHelper.normalTextClimateButtonColor
    labelSize: 39
    isVisibleToggle: true
    isAutoBtn : true
    multiAutoBlower: appClimateModel.getMultiAutoBlower
    levelAutoBlower: appClimateModel.getAutoStep
}
