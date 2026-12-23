import QtQuick 2.0
import HMIEVENTS 1.0
import AppClimateEnum       1.0
import AppHome_Enum 1.0
import "../../component/common"

Item {
    id: root
    width: 1280
    height: 90
    //Items enable:
    property bool isDriverOnly: appClimateModel.driverOnly === 1
    property bool isHeat: appClimateModel.heat == 1
    property bool isFrontAuto:appClimateModel.displayAuto == 1
    property bool isFrontAC: appClimateModel.displayAC == 1
    property bool isCO2: appClimateModel.co2Warning == 1
    //Items visible:
    property bool visibleAuto : isClimateOn
    property bool visibleAC   : isClimateOn
    property bool visibleHeat : (isClimateOn && AppHomeModel.ecoType === AppHome_Enum.E_ECO_EV_TYPE) && appClimateModel.heatSupport
    property bool visibleDriverOnly : (isClimateOn && AppHomeModel.ecoType === AppHome_Enum.E_ECO_EV_TYPE) && appClimateModel.driverOnlySupport
    property bool visibleCo2: ((variant_Temp === 01 || variant_Temp === 03) && isClimateOn)

    property int widthButton: 1280
    property var arrayButton:[visibleAuto,visibleAC,visibleHeat,visibleDriverOnly, visibleCo2]
    property int numberButton: 0

    function countButton(){
        numberButton = 0;
        for(var i = 0; i< arrayButton.length; i++ ){
            if(arrayButton[i] === true){
                numberButton++;
            }
        }
        if(numberButton != 0)
            widthButton = 1280/numberButton;
        else
            widthButton = 1280
    }

    onArrayButtonChanged: {
        countButton();
    }

    Image{
        id: bottom_line
        visible:true
        source: "image://AppHomeScreen/climate/clm_bottom_line.png"
    }

    Row {
        id: itemArea
        width: numberButton > 0 ? (totalWidth + spacing*(numberButton-1)) : parent.width
        height: parent.height
        LayoutMirroring.enabled: variant_RHD
        spacing: (root.width -  totalWidth) / (numberButton+1)
        anchors.centerIn: parent
        property int totalWidth: btnAuto.width + btnAC.width + btnHEAT.width + btnDrvOnly.width + btnCo2.width

        Item{
            id: btnAuto
            width: visibleAuto ? widthButton : 0
            height: 90
            clip: true
            //anchors.bottom: parent.bottom
            //anchors.left: parent.left
            Text {
                anchors.centerIn: parent
                text: TranslationsModel.STR_CLIMATE_AUTO
                color: isDay? "#000000"  : "#FFFFFF"
                font.pixelSize:  39
                opacity: isFrontAuto ? 1 : 0.2
            }
        }
        Item{
            id:btnDrvOnly
            width: isDriverOnly ? widthButton : 0
            height: 90
            clip: true
            //anchors.bottom: parent.bottom
            //anchors.left: btnAuto04.right
            Rectangle {
                width: ic_DrOnly.width + drOlText.width + 18
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter

                Q_ThemeImage {
                    id: ic_DrOnly
                    width: 38
                    height: 38
                    themeSource: isDriverOnly ? defineModel.clm_bottom_ico_fan01_n : defineModel.clm_bottom_ico_fan01_d
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                }
                Text {
                    id: drOlText
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: ic_DrOnly.right
                    anchors.leftMargin: 14
                    horizontalAlignment:  Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 36
                    font.family: "HKMC_FONT_R"
                    color: isDay? "#000000"  : "#FFFFFF"
                    text:TranslationsModel.STR_CLIMATE_DRIVERONLY
                    opacity: isDriverOnly ? 1 : 0.2
                }
            }

        }
        Item{
            id:btnAC
             clip: true
            width: visibleAC ? widthButton : 0
            height: 90
            //anchors.bottom: parent.bottom
            //anchors.left: btnDrvOnly.right
            Text {
                anchors.centerIn: parent
                text: TranslationsModel.STR_CLIMATE_AC
                color: isDay? "#000000"  : "#FFFFFF"
                font.pixelSize:  39
                opacity: isFrontAC ? 1 : 0.2
            }
        }
        Item{
            id:btnHEAT
            clip: true
            width: visibleHeat ? widthButton : 0
            height: 90
            //anchors.bottom: parent.bottom
            //anchors.left: btnAC.right
            Rectangle {
                id: item
                width: ic_heat.width + heatText.width + 18
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter

                Q_ThemeImage {
                    id: ic_heat
                    width: 33
                    height: 33
                    themeSource: isHeat ? defineModel.clm_btn_heat_n : defineModel.clm_btn_heat_d
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                }
                Text {
                    id: heatText
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: ic_heat.right
                    anchors.leftMargin: 18
                    horizontalAlignment:  Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 36
                    font.family: "HKMC_FONT_R"
                    color: isDay? "#000000"  : "#FFFFFF"
                    text:TranslationsModel.STR_CLIMATE_HEAT
                    opacity: isHeat ? 1 : 0.2
                }
            }
        }
        Item{
            id:btnCo2
            clip: true
            width: visibleCo2 ? widthButton : 0
            height: 90
            //anchors.bottom: parent.bottom
            //anchors.left: btnHEAT.right
            Q_ThemeImage {
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: 150
                themeSource: isCO2 ? defineModel.clm_bottom_ico_co2_n : defineModel.clm_bottom_ico_co2_d
            }
        }
    }
}


