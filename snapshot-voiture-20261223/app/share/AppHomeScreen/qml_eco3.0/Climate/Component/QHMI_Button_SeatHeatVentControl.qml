import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import AppHome_Enum 1.0
import "../../component/common"

Item {
    id: root
    width: 171
    height: 90
    property int level: 0
    property int seatOption: 0
    property bool isHeatSeat: true // Heat or Seat button
    property bool isLeftImage: true // Left or right
    property string sourcelvOnImg: isHeatSeat ? defineModel.clm_btn_led_02_red_on : defineModel.clm_btn_led_02_blue_on
    property string sourcelvOffImg: defineModel.clm_btn_led_02_off
    property string iconButton: isHeatSeat ? (isLeftImage ? defineModel.clm_ic_seat_controls_03_nor : defineModel.clm_ic_seat_controls_r_03_nor) :
                                             (isLeftImage ? defineModel.clm_ic_seat_controls_01_nor : defineModel.clm_ic_seat_controls_r_01_nor)
    property bool is2Step: ((seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_VEN_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_VEN_2))

    signal heatVentButtonClicked(var dataRes)


    visible: isHeatSeat ? ((seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_3) ||
                                             (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_VEN_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_VEN_3))
                                          : ((seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_VEN_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_VEN_3) ||
                                             (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_VEN_2) || (seatOption === AppHome_Enum.E_REAT_SEAT_OPTION_HEAT_VEN_3))

    QHMI_Button_new
    {
        anchors.fill: parent
        property bool isDay: AppHomeModel.dayLightSuffix === "#GUI_DAY"
        btnWidth: 171
        btnHeight: 90
        leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, "", "", ""]
        middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, "", "", ""]
        rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, "", "", ""]

        onButtonClicked: {
            var res
            if(isHeatSeat){
                switch(level){
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH:
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_MID:
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_LOW:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_OFF:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_LOW:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_OFF
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_MID:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_HEAT_LOW
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH:
                    if(is2Step) {
                        res = AppHome_Enum.REAT_SEAT_CONTROL_HEAT_LOW
                    }
                    else {
                        res = AppHome_Enum.REAT_SEAT_CONTROL_HEAT_MID
                    }
                    break
                }
            }else {
                switch(level){
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH:
                    if(is2Step) {
                        res = AppHome_Enum.REAT_SEAT_CONTROL_VENT_LOW
                    }
                    else {
                        res = AppHome_Enum.REAT_SEAT_CONTROL_VENT_MID
                    }
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_MID:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_VENT_LOW
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_VENT_LOW:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_OFF
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_OFF:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH
                    break
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_LOW:
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_MID:
                case AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH:
                    res = AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH
                    break
                }
            }
            heatVentButtonClicked(res)
        }
    }

    Q_ThemeImage {
        id: img
        themeSource: root.iconButton
        width: sourceSize.width
        height: sourceSize.height
        x: 75
        y: 15
    }

    Item {
        id: ledIndicator
        width: 36
        height: 90
        anchors{
            top: parent.top
            left: parent.left
            leftMargin: 21
        }

        Q_ThemeImage {
            id: top
            width: sourceSize.width
            height: sourceSize.height
            y: is2Step ? 47 : 57
            themeSource: isHeatSeat ? (level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH || level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_MID || level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_LOW ? sourcelvOnImg : sourcelvOffImg)
                                    : (level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH || level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_MID || level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_LOW ? sourcelvOnImg : sourcelvOffImg)
        }

        Q_ThemeImage {
            id: mid
            visible: !is2Step
            width: sourceSize.width
            height: sourceSize.height
            y: 36
            themeSource: isHeatSeat ? (level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH || level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_MID ? sourcelvOnImg : sourcelvOffImg)
                                    : (level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH || level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_MID ? sourcelvOnImg : sourcelvOffImg)
        }

        Q_ThemeImage {
            id: bottom
            width: sourceSize.width
            height: sourceSize.height
            y: is2Step ? 26 : 15
            themeSource: isHeatSeat ? (level === AppHome_Enum.REAT_SEAT_CONTROL_HEAT_HIGH ? sourcelvOnImg : sourcelvOffImg)
                                    : (level === AppHome_Enum.REAT_SEAT_CONTROL_VENT_HIGH ? sourcelvOnImg : sourcelvOffImg)
        }
    }
}
