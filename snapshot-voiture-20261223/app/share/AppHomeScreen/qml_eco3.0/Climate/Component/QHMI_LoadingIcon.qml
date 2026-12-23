import QtQuick 2.1
import "../../PHEV/components"
import "../../PHEV/components/common"
import "../../PHEV/components/common/ev"
import AppHome_Enum 1.0
import "../../component/common"

Item {
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    id: root
    y: 90
    width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?ConstantModel.SCREEN_FULL_WIDTH:ConstantModel.SCREEN_NORMAL_WIDTH
    height: ConstantModel.SCREEN_HEIGHT //20170617001_Add Begin: hide status bar when popup is showing
    Rectangle{
        anchors.fill: parent
        color: !isDay?  ConstantModel.GENERAL_COLOR_BLACK: "#FFFFFF"
        opacity: 0.7
        MouseArea {
            anchors.fill: parent
        }
    }

    Item {
        id: rec_parent
        anchors.centerIn: parent
        width: 678
        height: 204
        Q_ThemeImage {
            id: id_Left
            anchors.top: parent.top
            themeSource: defineModel.co_bg_popup_mini_t
        }
        Q_ThemeImage {
            anchors.top: id_Left.bottom
            anchors.bottom: id_Right.top
            themeSource: defineModel.co_bg_popup_mini_m
        }
        Q_ThemeImage {
            id: id_Right
            anchors.bottom: parent.bottom
            themeSource: defineModel.co_bg_popup_mini_b
        }
        Image {
            id: icon_loading
            anchors {
                top: rec_parent.top
                topMargin: 67
                left: rec_parent.left
                leftMargin: 305
            }
            property int index: 0
            NumberAnimation on index{
                running: icon_loading.visible
                loops: Animation.Infinite
                duration : defineModel.loading_s.length * 100
                easing.type: Easing.Linear
                from: 0
                to: defineModel.loading_s.length - 1
            }
            source: defineModel.loading_s
        }
    }
}
