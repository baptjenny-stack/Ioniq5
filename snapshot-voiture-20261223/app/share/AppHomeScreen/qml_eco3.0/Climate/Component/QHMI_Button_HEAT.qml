import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import "../../component/common"

Item {
    id: root
    width: 230
    height: 90
    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int level: 1
    property bool mntEnable: false
    property bool onButton: false
    signal btnClicked()
    QHMI_Button {
        mountEnable: mntEnable
        isAuto: onButton
        btnHeight: root.height
        btnWidth: root.width
        icons: ["", "", ""]
        sourceToggle_p: "image://AppHomeScreen/climate/clm_btn_led_on.png"
        sourceToggle_n: "image://AppHomeScreen/climate/clm_btn_led_off.png"
        isVisibleToggle: true
        leftImages: ["", "", "", "", ""]
        middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
        rightImages: ["", "", "", "", ""]
        onButtonClicked: {
            btnClicked()
        }
    }
    Item {
        id: item
        width: ic_heat.width + heatText.width + 17
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        Q_ThemeImage {
            id: ic_heat
            themeSource: onButton? defineModel.clm_btn_heat_s : defineModel.clm_btn_heat_n
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: heatText
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: ic_heat.right
            anchors.leftMargin: 17
            horizontalAlignment:  Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 39
            font.family: "HKMC_FONT_R"
            color: onButton? HomeThemeHelper.selectedTextClimateHeatButtonColor : HomeThemeHelper.normalTextClimateHeatButtonColor
            text:TranslationsModel.STR_CLIMATE_HEAT
        }
    }
}
