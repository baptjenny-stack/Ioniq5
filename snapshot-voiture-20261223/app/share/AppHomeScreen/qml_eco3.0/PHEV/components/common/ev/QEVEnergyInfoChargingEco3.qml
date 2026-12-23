import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QItem{
    id: idBarPer
    width: 464
    height: 54
    property int perNumber
    property int distanceNumber
    property bool press_state: false
    Q_ThemeImage{
        id: ev_ic_energy_s
        themeSource: defineModel.ico_ev_energy_s
        anchors.left: parent.left
    }
    QItem {
        width: 390
        height: parent.height
        anchors.left: ev_ic_energy_s.right
        anchors.leftMargin: 20
        QText{
            id: txtPercent
            fontSize: 27
            color: idBarPer.press_state && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY
            text: perNumber === -1 ? "---%" : perNumber + "%"
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 17
        }
        QText{
            id: txtRange
            anchors.left: txtPercent.right
            anchors.leftMargin: 12
            anchors.verticalCenter: txtPercent.verticalCenter
            fontSize: 27
            color: idBarPer.press_state && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY
            text: "(" + TranslationsModel.STR_PHEV_ABOUT_RANGE
        }
        QText{
            id: txtDistance
            fontSize: 27
            color: idBarPer.press_state && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY
            text:
            {
                if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                {
                    return distanceNumber.toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_KM + ")"
                }else
                {
                    return (distanceNumber*256.0/412.0).toFixed(0) + " " + TranslationsModel.STR_EV_UNIT_MILE + ")"
                }
            }
            anchors.left: txtRange.right
            anchors.leftMargin: 12
            anchors.verticalCenter: txtPercent.verticalCenter
        }
    }
    Q_ThemeImage{
        id: ev_etc_bg
        anchors.left: ev_ic_energy_s.right
        anchors.leftMargin: 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        themeSource: defineModel.ico_ev_etc_bg
    }
    Q_ThemeImage{
        id: ev_etc_bar_l
        anchors.left: ev_etc_bg.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        themeSource: defineModel.ev_etc_bar_l
    }
    Q_ThemeImage{
        id: ev_etc_bar_m
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        anchors.left: ev_etc_bg.left
        anchors.leftMargin: ev_etc_bar_l.width
        width: (perNumber*ev_etc_bg.width/100) > 4 ? perNumber*ev_etc_bg.width/100 - 4 : 0
        fillMode: Image.TileHorizontally
        themeSource: defineModel.ev_etc_bar_m
    }
    Q_ThemeImage{
        id: ev_etc_bar_r
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        anchors.left: ev_etc_bg.left
        anchors.leftMargin: ev_etc_bar_l.width + ev_etc_bar_m.width
        themeSource: defineModel.ev_etc_bar_r
    }
}
