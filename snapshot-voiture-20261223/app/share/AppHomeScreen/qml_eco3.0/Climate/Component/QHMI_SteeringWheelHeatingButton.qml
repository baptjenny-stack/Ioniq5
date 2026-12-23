import QtQuick 2.1
import "../../component/common"
import AppHome_Enum 1.0
import AppClimateEnum 1.0
import HMIEVENTS 1.0

QHMI_Button_new {
    id: root
    width: 129
    height: 129
    btnWidth: 129
    btnHeight: 129
    bgImage: [defineModel.clm_btn_bg_nor_02, defineModel.clm_btn_bg_push_02, defineModel.clm_btn_bg_nor_02, defineModel.clm_btn_bg_nor_02]
    property int steeringWheelHeat2StepSta: appClimateModel.steeringWheelHeat2StepSta
    property bool isWaitting200ms: false
    property bool isSendEvtDefault: true

    Q_ThemeImage {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 15
        themeSource: (steeringWheelHeat2StepSta == 1 || steeringWheelHeat2StepSta == 2) ? defineModel.clm_btn_led_red_on_02 : defineModel.clm_btn_led_off_04
    }

    Q_ThemeImage{
        id: heatIcon
        themeSource: defineModel.clm_ic_sw_heat_nor_02
    }

    onButtonPressed: {
        appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_STEERING_WHEEL_HEATING, 1)
        isWaitting200ms = true;
        isSendEvtDefault = false;
        timer200m.start()
    }
    onButtonRealeased: {
        if(!isWaitting200ms){
            if(!isSendEvtDefault){
                isSendEvtDefault = true;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_STEERING_WHEEL_HEATING, 0)
            }
        }
    }
    onButtonCanceled: {
        if(!isWaitting200ms){
            if(!isSendEvtDefault){
                isSendEvtDefault = true;
                appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_STEERING_WHEEL_HEATING, 0)
            }
        }
    }
    Timer {
        id: timer200m
        interval: 200
        running: false
        repeat: false
        onTriggered: {
            isWaitting200ms = false;
            if(state !== _PRESSED){
                if(!isSendEvtDefault){
                    isSendEvtDefault = true;
                    appClimateModel.setCANValueControl(AppClimateEnum.E_SETTING_STEERING_WHEEL_HEATING, 0)
                }
            }
        }
    }
}
