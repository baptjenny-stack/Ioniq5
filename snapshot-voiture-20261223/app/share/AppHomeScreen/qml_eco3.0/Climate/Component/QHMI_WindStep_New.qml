import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 300
    height: 90

    /**PROPERTIES**/
    property int windValue: 5
    property int frontBlwAutoDisp: appClimateModel.frontBlwAutoDisp
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    // property int level: 1
    property int smartVentDisp: appClimateModel.smartVentDisp
    property int datcOption1Ads: appClimateModel.datcOption1Ads
    property int autoDefSystemStatus: appClimateModel.autoDefSystemStatus
    property bool isAdsOff: smartVentDisp <= 0 && datcOption1Ads == 0x1 && autoDefSystemStatus == 0
    property bool isAutoDisp: frontBlwAutoDisp == 2
    property bool isSmartVent: appClimateModel.smartVentDisp == 1
    property bool valueBLOWER_AUTO: windValue == 10
    property bool isFront: true
    property int stateOfAutoBlrower: 0
    property string stateAutoBlwText: stateOfAutoBlrower == 2 ? "Low" :
                                      stateOfAutoBlrower == 3 ? "Medium" :
                                      stateOfAutoBlrower == 4 ? "High" : ""

    Item {
        id: item
        width: blowerLevel.visible ?(ic_fan.width + blowerLevel.width+26) : (!blowerAuto.visible ? ic_fan.width : (ic_fan.width + blowerAuto.width+26))
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        Q_ThemeImage {
            id: ic_fan
            width: 33
            height: 33
            themeSource: defineModel.clm_btn_fan_n
            anchors.verticalCenter: idAdsText1.visible || autoState.visible  ? parent.bottom : parent.verticalCenter
            anchors.verticalCenterOffset: idAdsText1.visible || autoState.visible  ? -31 : 0
        }

        Item{
            id:blowerDivider
            width: 2
            height: 20
            anchors{
                verticalCenter: ic_fan.top
                verticalCenterOffset: -18
                horizontalCenter: parent.horizontalCenter
            }
            Q_ThemeImage {
                id: clm_blower_divide
                themeSource: "image://AppHomeScreen/climate/clm_btn_line.png"
            }
            visible: autoState.visible && idAdsText1.visible
        }

        Text {
            id: autoState
            property bool isTxtAutoShow : (isAutoDisp && (windValue > 1) && !blowerAuto.visible) ? true : false
            text: (stateOfAutoBlrower >= 2 && stateOfAutoBlrower <= 4) ? stateAutoBlwText : "AUTO"
            anchors{
                verticalCenter: ic_fan.top
                verticalCenterOffset: -18
                right: idAdsText1.visible ? blowerDivider.left : parent.right
                rightMargin: idAdsText1.visible ? 12 : (parent.width - autoState.width)/2
            }
            font.family: "HKMC_FONT_R"
            font.pixelSize: 21
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: isTxtAutoShow || ((stateOfAutoBlrower >= 2 && stateOfAutoBlrower <= 4) && appClimateModel.getMultiAutoTextDisplay != 0)
        }
        Text { // ADS Text(AUTO OFF)
            id: idAdsText1
            text: isSmartVent ? TranslationsModel.STR_CLIMATE_SMART_VENT : TranslationsModel.STR_CLIMATE_ADSOFF
            //  x: autoState.visible? (autoState.x + autoState.width + 9) : 0
            anchors{
                verticalCenter: autoState.verticalCenter
                left: autoState.visible ? blowerDivider.right : parent.left
                leftMargin: autoState.visible ? 11 : (parent.width - idAdsText1.width)/2
            }
            font.family: "HKMC_FONT_R"
            font.pixelSize: 21
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            visible: (isAdsOff || isSmartVent)
        }

        Text {
            id: blowerLevel
            anchors.verticalCenter: ic_fan.verticalCenter
            anchors.left: ic_fan.right
            anchors.leftMargin: 26
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 42
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            text: windValue - 1
            visible: windValue != 10 && windValue >= 2 && !blowerAuto.visible
        }

        Text {
            id: blowerAuto
            anchors.verticalCenter: ic_fan.verticalCenter
            anchors.left: ic_fan.right
            anchors.leftMargin: 26
            font.pixelSize: 42
            font.family: "HKMC_FONT_R"
            color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
            text: ((windValue == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
            visible: windValue == 0 || (windValue == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO
        }
    }
}
