import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0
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
    property int smartVentDisp: appClimateModel.smartVentDisp
    property int datcOption1Ads: appClimateModel.datcOption1Ads
    property int autoDefSystemStatus: appClimateModel.autoDefSystemStatus
    property bool isAdsOff: smartVentDisp <= 0 && datcOption1Ads == 0x1 && autoDefSystemStatus == 0
    property bool isAutoDisp: fasle
    property bool isSmartVent: appClimateModel.smartVentDisp == 1
    property bool isClimateOff: !(isSmartVent) && ((appClimateModel.mainBlower == 0 ) || (appClimateModel.datcOpSts == 0) || (appClimateModel.datcOpSts == 2))
    property bool valueBLOWER_AUTO: level == 10
    property bool isFront: true
    property int stateOfAutoBlrower: 0
    property bool isTxtAutoShow : (isAutoDisp && (level > 1) &&  (!valueBLOWER_AUTO))
    property bool isShowTextTop: isTxtAutoShow || displayAutoStep || (isAdsOff || isSmartVent)
    property string stateAutoBlwText: stateOfAutoBlrower == 2 ? "Low" :
                                      stateOfAutoBlrower == 3 ? "Medium" :
                                      stateOfAutoBlrower == 4 ? "High" : ""
    property int autoStep: 0
    property bool displayAutoStep: (stateOfAutoBlrower >= 2 && stateOfAutoBlrower <= 4) && (appClimateModel.getMultiAutoTextDisplay != 0)
    //condition show button:
    property bool show1Text2line: (level != 0) && (isTxtAutoShow || displayAutoStep) && (isAdsOff)
    property bool show1Text1line: isSmartVent || ((level != 0) &&  ((isTxtAutoShow || displayAutoStep) || (isAdsOff)))

    signal btnClicked()

    Loader{
        id: loader_btn_blower
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        sourceComponent:
        {
            if(show1Text2line){
                return btn_front_blowerTxt2
            }else if(show1Text1line){
                return btn_front_blowerTxt1
            }
            else{
                return btn_front_blower
            }
        }
    }

    Component {
        id: btn_front_blower
        Item {
            width: root.width
            height: root.height

            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", "", "", "", ""]
                middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
                rightImages: ["","", "", "", ""]
                onButtonClicked: {
                    btnClicked()
                }
            }

            Item {
                id: item
                width: blowerLevel.visible ? (ic_fan.width + blowerLevel.width+9) : (!blowerAuto.visible ? ic_fan.width : (ic_fan.width + blowerAuto.width+18))
                height: 90
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter

                Q_ThemeImage {
                    id: ic_fan
                    width: 33
                    height: 33
                    themeSource: defineModel.clm_btn_fan_n
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    id: blowerLevel
                    anchors {
                        verticalCenter: ic_fan.verticalCenter
                        left: ic_fan.right
                        leftMargin: 9
                    }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: level - 1
                    visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto.visible
                }

                Text {
                    id: blowerAuto
                    anchors {
                        verticalCenter: ic_fan.verticalCenter
                        left: ic_fan.right
                        leftMargin: 26
                    }
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                    visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                }
            }

        }

    }

    Component {
        id: btn_front_blowerTxt1
        Item {
            width: root.width
            height: root.height
            //Button handle
            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", "", "", "", ""]
                middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
                rightImages: ["","", "", "", ""]
                onButtonClicked: {
                    btnClicked()
                }
            }
            //content of button:
            Item {
                id: item01
                width: blowerLevel1.visible ? (ic_fan1.width + blowerLevel1.width+9) : (!blowerAuto1.visible ? ic_fan1.width : (ic_fan1.width + blowerAuto1.width+18))
                height: 90
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                //icon Fan
                Q_ThemeImage {
                    id: ic_fan1
                    width: 33
                    height: 33
                    themeSource: defineModel.clm_btn_fan_n
                    anchors {
                        verticalCenter: parent.bottom
                        verticalCenterOffset: -32
                    }
                }

                //1 text on top of blower level:
                Item{
                    id: textOnTop1
                    width: idAdsText01.visible ? idAdsText01.width : autoState1.width
                    height: idAdsText01.visible ? idAdsText01.height : autoState1.height
                    anchors{
                        verticalCenter: parent.top
                        verticalCenterOffset: 27
                        horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        id: autoState1
                        anchors{
                            horizontalCenter: parent.horizontalCenter
                            verticalCenter: parent.verticalCenter
                        }
                        text: displayAutoStep ? stateAutoBlwText : "AUTO"
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        visible: (isTxtAutoShow || displayAutoStep) && !isSmartVent
                    }
                    Text { // ADS Text(AUTO OFF)
                        id: idAdsText01
                        text: isSmartVent ? TranslationsModel.STR_CLIMATE_SMART_VENT : TranslationsModel.STR_CLIMATE_ADSOFF
                        anchors{
                            horizontalCenter: parent.horizontalCenter
                            verticalCenter: parent.verticalCenter
                        }
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                        visible: (isAdsOff || isSmartVent)
                    }
                }
                //Blower level number:
                Text {
                    id: blowerLevel1
                    anchors{
                        verticalCenter: ic_fan1.verticalCenter
                        left: ic_fan1.right
                        leftMargin: 9
                    }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: level - 1
                    visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto1.visible
                }
                //Text show OFF/AUTO
                Text {
                    id: blowerAuto1
                    anchors {
                        verticalCenter: ic_fan1.verticalCenter
                        left: ic_fan1.right
                        leftMargin: 26
                    }
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                    visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                }
            }

        }

    }

    Component {
        id: btn_front_blowerTxt2

        Item {
            width: root.width
            height: root.height
            //button handle:
            QHMI_Button {
                mountEnable: mntEnable
                btnHeight: root.height
                btnWidth: root.width
                icons: ["", "", ""]
                leftImages: ["", "", "", "", ""]
                middleImages: [defineModel.clm_btn_bottom_ + "n.png", defineModel.clm_btn_bottom_ + "p.png", "", "", ""]
                rightImages: ["","", "", "", ""]
                onButtonClicked: {
                    btnClicked()
                }
            }
            //content of button:
            Item {
                id: item02
                width: blowerLevel2.visible ? (ic_fan2.width + blowerLevel2.width+9) : (!blowerAuto2.visible ? ic_fan2.width : (ic_fan2.width + blowerAuto2.width+18))
                height: 90
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                //Icon Fan
                Q_ThemeImage {
                    id: ic_fan2
                    width: 33
                    height: 33
                    themeSource: defineModel.clm_btn_fan_n
                    anchors {
                        verticalCenter: parent.bottom
                        verticalCenterOffset: -32
                    }
                }

                //2 text on top
                Item{
                    id: textOnTop2
                    width: idAdsText02.width + 11 + autoState2.width
                    height: autoState2.height
                    anchors{
                        verticalCenter: parent.top
                        verticalCenterOffset: 27
                        horizontalCenter: parent.horizontalCenter
                    }

                    Q_ThemeImage {
                        id: clm_blower_divide
                        anchors {
                            horizontalCenter: textOnTop2.horizontalCenter
                            verticalCenter: textOnTop2.verticalCenter
                        }
                        themeSource: "image://AppHomeScreen/climate/clm_btn_line.png"
                    }

                    Text {
                        id: autoState2
                        anchors{
                            right: clm_blower_divide.left
                            rightMargin: 5
                            verticalCenter: parent.verticalCenter
                        }
                        text: displayAutoStep ? stateAutoBlwText : "AUTO"
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    }

                    Text { // ADS Text(AUTO OFF)
                        id: idAdsText02
                        text: isSmartVent ? TranslationsModel.STR_CLIMATE_SMART_VENT : TranslationsModel.STR_CLIMATE_ADSOFF
                        anchors {
                            left: clm_blower_divide.right
                            leftMargin: 4
                            verticalCenter: parent.verticalCenter
                        }
                        font.family: "HKMC_FONT_R"
                        font.pixelSize: 21
                        color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    }

                }
                //Text of blower level:
                Text {
                    id: blowerLevel2
                    anchors {
                        verticalCenter: ic_fan2.verticalCenter
                        left: ic_fan2.right
                        leftMargin: 9
                    }
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: level - 1
                    visible: !valueBLOWER_AUTO && level >= 2 && !blowerAuto2.visible
                }
                //Text show OFF/AUTO
                Text {
                    id: blowerAuto2
                    anchors {
                        verticalCenter: ic_fan2.verticalCenter
                        left: ic_fan2.right
                        leftMargin: 26
                    }
                    font.pixelSize: 39
                    font.family: "HKMC_FONT_R"
                    color: isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR
                    text: onButton ? (((level == 1 && isAutoDisp && isFront) || valueBLOWER_AUTO) ? TranslationsModel.STR_CLIMATE_AUTO : TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF ): TranslationsModel.STR_CLIMATE_LOCK_REAR_CLIMATE_BUTTON_OFF
                    visible: level == 0 || (level == 1 && isAutoDisp && isFront) || isClimateOff || valueBLOWER_AUTO
                }
            }

        }
    }
}
