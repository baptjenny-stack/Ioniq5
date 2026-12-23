import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import "../../component/common"

Item {
    id: root1
    width: 230
    height: 90
    /**PROPERTIES**/
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property bool mntEnable: false
    property bool onButton: false
    property double txtOfset: 39
    signal btnClicked()
    QHMI_Button {
        id: root
        mountEnable: mntEnable
        btnHeight: root1.height
        btnWidth: root1.width
        isAuto: onButton
        sourceToggle_p: "image://AppHomeScreen/climate/clm_btn_led_on.png"
        sourceToggle_n: "image://AppHomeScreen/climate/clm_btn_led_off.png"
        icons: ["", "", ""]
        leftImages: ["", "", "", "", ""]
        middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
        rightImages: ["", "", "", "", ""]
        onButtonClicked: {
            btnClicked()
        }
        isVisibleToggle: true
    }
    Item {
        id: item
        width: image.width + driveronly.contentWidth + 13
        height: parent.height
        anchors.horizontalCenter: parent.horizontalCenter
        Q_ThemeImage {
            id: image
            themeSource: onButton? defineModel.clm_btn_fan_s : defineModel.clm_btn_fan_n
            width: 33
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: driveronly.left
            anchors.rightMargin: 13

        }
        Text {
            id: driveronly
            anchors{
                left: image.right
                leftMargin: 13
                right: item.right
                verticalCenter: parent.verticalCenter
            }
            horizontalAlignment:  Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: onButton? HomeThemeHelper.selectedTextClimateButtonColor : HomeThemeHelper.normalTextClimateButtonColor
            text:TranslationsModel.STR_CLIMATE_DRIVERONLY
            font.pixelSize: 27
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 27
        }
    }
    Component.onCompleted: {
        if(image.width + driveronly.contentWidth+ 12 > root1.width - 20){
            txtOfset = 49
            item.width = root1.width - 20
            item.width = image.width + driveronly.contentWidth+ 12
        }
        else{
            item.width = image.width + driveronly.contentWidth+ 12
        }
    }
}
