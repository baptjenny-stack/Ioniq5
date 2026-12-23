import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import "../../component/common"


QHMI_Button //Button "A/C"
{
    width: 230
    height: 90
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    btnWidth: 230
    btnHeight: 90
    icons: ["", "", ""]
    sourceToggle_p: "image://AppHomeScreen/climate/clm_btn_led_on.png"
    sourceToggle_n: "image://AppHomeScreen/climate/clm_btn_led_off.png"
    leftImages: ["", "", "", "", ""]
    middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
    rightImages: ["", "", "", "", ""]
    label: TranslationsModel.STR_CLIMATE_SYNC
    txtColor: isAuto? HomeThemeHelper.selectedTextClimateButtonColor : HomeThemeHelper.normalTextClimateButtonColor
    labelSize: 39
    isVisibleToggle: true

    /************Funtion *************/
    function finishCurrentAction() {
        if(appClimateModel.currentAction == AppClimateEnum.E_USER_ACTION_SAVE_SETTINGS_MICOM) {
            if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_OK) {
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_LOADING_CLIMATE)
            }
            else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_RESULT_FAIL) {
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_LOADING_CLIMATE)
                if(appClimateModel.isShowPopupError()) {
                    //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_CAN_CLIMATE)
                }
            }
            else if(appClimateModel.currentActionResult === AppClimateEnum.E_ACTION_LOADING) {
                if(appClimateModel.isShowPopupError()) {
                    //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_LOADING_CLIMATE)
                }
            }
        }
    }

    Connections{
        target: appClimateModel
        onCurrentActionCompleted:{
            //finishCurrentAction()
        }
    }
}

