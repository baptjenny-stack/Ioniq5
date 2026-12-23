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
    property int iconSeatStatus: 0

    Q_ThemeImage{
        id: seatIcon
        themeSource: (iconSeatStatus === 1 || iconSeatStatus === 3) ? defineModel.clm_ic_seat_nor :
                     (iconSeatStatus === 2 || iconSeatStatus === 4) ? defineModel.clm_ic_seat_heat_nor :
                     (iconSeatStatus === 5 || iconSeatStatus === 7) ? defineModel.clm_ic_seat_vent_nor : ""
    }

    onButtonRealeased: {
        appClimateModel.reqShowSeatHeatVentSysPopup()
    }
}
