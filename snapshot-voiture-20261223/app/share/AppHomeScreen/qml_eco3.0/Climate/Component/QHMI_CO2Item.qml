import QtQuick 2.0
import HMIEVENTS 1.0

import "../../component/common"

QHMI_Button {
    id: root
    btnWidth: root.width
    btnHeight: root.height
    icons: ["", "", ""]
    leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p, "", "", ""]
    middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p, "", "", ""]
    rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p, "", "", ""]
    Q_ThemeImage{
        id: car_co2
        width: 96
        height: 48
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: "image://AppHomeScreen/climate/clm_ic_co2.png"
    }
}
