import HMIEVENTS 1.0
import QtQuick 2.0

QHorizontalListButton{
    leftImages:[defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_p]
    middleImages:[defineModel.co_btn_bg_list_m_s, defineModel.co_btn_bg_list_m_s, defineModel.co_btn_bg_list_m_p]
    rightImages:[defineModel.co_btn_bg_list_r_s, defineModel.co_btn_bg_list_r_s, defineModel.co_btn_bg_list_r_p]

    id: rootDelegate
    btnWidth: 1280
    height: 108
    property bool isSelected: false
    property string dlgLabel: ""
    isSelectedRoot: isSelected
    Q_ThemeImage{
        id: idDirection
        anchors.left:parent.left
        anchors.leftMargin: 30
        anchors.verticalCenter: parent.verticalCenter
        themeSource: ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_arr_"+(direction < 10 ? "0"+direction : direction)+".png"
    }
    QText{
        id: idDistance
        anchors.left:idDirection.right
        anchors.leftMargin: 9
        anchors.verticalCenter: parent.verticalCenter
        text: distance+" km"
        width: 156
        horizontalAlignment: Text.AlignRight
    }
    Q_ThemeImage{
        id: idChargingIC
        anchors.left: idDistance.right
        anchors.leftMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        themeSource: defineModel.ico_ev_charging
    }
    QText{
        id: idName
        anchors.right: parent.right
        anchors.left: idChargingIC.right
        anchors.rightMargin: 33
        anchors.leftMargin: 33
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 30
        text: station_name
    }
    QText{
        anchors.left: idName.left
        anchors.right: idName.right
        anchors.verticalCenter: idName.verticalCenter
        anchors.verticalCenterOffset: 48
        text: station_address
        fontSize: 33
        color:ConstantModel.GENERAL_COLOR_GREYodel.GENERAL_COLOR_GREY
    }
}

