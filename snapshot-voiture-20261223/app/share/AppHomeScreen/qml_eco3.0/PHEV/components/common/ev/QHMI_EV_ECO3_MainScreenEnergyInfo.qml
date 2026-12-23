import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import AppHome_Enum 1.0
import QtGraphicalEffects 1.0
import "../"

QButtonExtend {
    id: root

    /************************************ PROPERTIES ************************************/
    width: 497
    height: 245
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property bool  isNor: true
    property bool isHMC: AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC

    // function
    function getImgType(){
        var imgType = ""
        if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SEDAN){
            imgType = "sedan"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_HATCH){
            imgType = "hatch"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SUV){
            imgType = "suv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_MPV){
            imgType = "mpv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_WAGON){
            imgType = "wagon"
        }else{
            imgType = ""
        }
        return imgType
    }

     Q_ThemeImage {
        id: img_battery_bg_nor_war
        themeSource:isNor ? defineModel.ev_ic_battery_bg_nor.replace("@", getImgType()) : defineModel.ev_ic_battery_bg_war.replace("@", getImgType())
        height: sourceSize.height
        width: sourceSize.width
    }

     QBatteryItemEco3{
         id: img_battery
         x:105
         y:99
     }


     Q_ThemeImage {
        id: img_battery_cover
        themeSource: defineModel.ev_ic_battery_cover.replace("@", getImgType())
        height: sourceSize.height
        width: sourceSize.width
    }
     Item{
         width: 147
         height: 82
         anchors.left: parent.left
         anchors.leftMargin: 117
         anchors.top: parent.top
         anchors.topMargin: 45
         DropShadow{
             anchors.fill: title_battery
             visible: title_battery.visible
             radius: 2
             samples: 5
             color: "#000000"
             source: title_battery
             spread: 0.16
             opacity: 0.35
             horizontalOffset: 0
             verticalOffset: 2/*2*tan25degree*/
         }

         QText{
             id: title_battery
             text: TranslationsModel.STR_EV_BATTERY
             font.pixelSize: 21
             width: 147
             color: getColor()
             horizontalAlignment: Text.AlignHCenter
             verticalAlignment: Text.AlignVCenter
             anchors.verticalCenter: parent.top
             anchors.verticalCenterOffset: 9
             anchors.left: parent.left
         }

         DropShadow {
             anchors.fill: value_battery
             visible: value_battery.visible
             radius: 2
             samples: 5
             color: "#000000"
             source: value_battery
             spread: 0.16
             opacity: 0.35
             horizontalOffset: 0
             verticalOffset: 2/*2*tan25degree*/
         }

         QText{
             id: value_battery
             text: AppPHEVModel.display_Batlevel >= 0 ? AppPHEVModel.display_Batlevel : "---"
             verticalAlignment: Text.AlignVCenter
             horizontalAlignment: Text.AlignRight
             font.pixelSize: 63
             color:  getColor()
             font.family: "HKMC_FONT_B"
             anchors.verticalCenter: parent.top
             anchors.verticalCenterOffset: 54
             anchors.left: parent.left
             anchors.leftMargin: (120 - value_battery.width )/2
         }

         Q_ThemeImage {
             id: img_battery_unit
             themeSource:isNor ? defineModel.ev_etc_battery_unit_nor : defineModel.ev_etc_battery_unit_war
             height: sourceSize.height
             width: sourceSize.width
             anchors.top: value_battery.top
             anchors.left: value_battery.right
             anchors.topMargin: 3
         }
     }
    function getColor(){
        return isNor ? (checkDayGui ? "#ffffff" : "#b6c1c8")
                     : "#ff6600"
    }


}
