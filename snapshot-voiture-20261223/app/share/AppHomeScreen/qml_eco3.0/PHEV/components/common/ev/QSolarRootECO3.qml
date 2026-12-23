import QtQuick 2.0
import "../"

Item {
    height: 99
    width: id_img_solar_root.width
    property int lvSolaRoot: 3
    readonly property int lv1: 1
    readonly property int lv2: 2
    readonly property int lv3: 3

    Q_ThemeImage{
        id: id_img_solar_root
        height: 90
        width: 282
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        themeSource:{
            switch(lvSolaRoot){
            case lv1: return defineModel.ev_solar_roof_01
            case lv2: return defineModel.ev_solar_roof_02
            case lv3: return defineModel.ev_solar_roof_03
            default : return defineModel.ev_solar_roof_00
            }
        }
    }



}
