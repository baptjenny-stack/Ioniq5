import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../"
Item{
    id: root
    property int width_animation: 1280
    property bool ischarging: true
    property string path_image: ischarging ? "image://AppHomeScreen/ev/flow/charge/ev_etc_charge_flow" : "image://AppHomeScreen/ev/flow/discharge/ev_etc_discharge_flow"
    width: width_animation
    height: loadingImg.height

    Q_ThemeImage {
        id: loadingImg
        width: width_animation
        property int index: 0
        NumberAnimation on index{
            id: loadingAni
            running: loadingImg.visible
            loops: Animation.Infinite
            duration : defineModel.ev_etc_charge_flow_list.length * 100
            easing.type: Easing.Linear
            from: 0
            to: defineModel.ev_etc_charge_flow_list.length - 1
        }
        themeSource: ischarging ? defineModel.ev_etc_charge_flow_list[index] : defineModel.ev_etc_discharge_flow_list[index]
    }
}
