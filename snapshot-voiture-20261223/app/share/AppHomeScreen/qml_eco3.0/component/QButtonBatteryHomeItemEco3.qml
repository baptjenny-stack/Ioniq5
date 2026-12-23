import QtQuick 2.0
import "common"
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import QtGraphicalEffects 1.0
import "../"

QButton {
    id: root

    /************************************ PROPERTIES ************************************/
    width: img_battery_bg_nor_war.width
    height: img_battery_bg_nor_war.height
    usingBeepSound: true
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property bool  isNor:  typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.lowBatteryWarnType === APPENUMS.E_GREEN_BATTERY) : false
    property string unit:typeof AppPHEVModel != 'undefined' ?  ((((AppPHEVModel.unitWidget !== APPENUMS.E_UNIT_MILE) && (AppPHEVModel.unitWidget !== APPENUMS.E_UNIT_YARD)) ? TranslationsModel.STR_EV_UNIT_KM : TranslationsModel.STR_EV_UNIT_MILE) + AppHomeModel.textUpdate)
                                                             : ""
    property real rangeWidgetConvert: typeof AppPHEVModel != 'undefined' ? (((AppPHEVModel.unitWidget !== APPENUMS.E_UNIT_MILE) && (AppPHEVModel.unitWidget !== APPENUMS.E_UNIT_YARD)) ? AppPHEVModel.display_DTE : (AppPHEVModel.display_DTE / (412.0/256.0)))
                                                                          : 0  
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
        themeSource: isNor ? defineModel.home_ic_battery_bg_nor.replace("@", getImgType()) : defineModel.home_ic_battery_bg_war.replace("@", getImgType())
        height: sourceSize.height
        width: sourceSize.width
    }

     QBatteryHomeItemEco3{
         id: img_battery
         anchors.top: parent.top
         anchors.topMargin: 172
         anchors.left: parent.left
         anchors.leftMargin: 213
         isLowBatery: !isNor
     }

     Q_ThemeImage {
        id: img_battery_cover
        themeSource: defineModel.home_ic_battery_cover.replace("@", getImgType())
        height: sourceSize.height
        width: sourceSize.width
    }

     Item{
         width: 183
         height: 83
         anchors.left: parent.left
         anchors.leftMargin: 240
         anchors.top: parent.top
         anchors.topMargin: 92
         DropShadow{
             anchors.fill: title_battery
             visible: title_battery.visible
             radius: 2
             samples: 5
             color: "#000000"
             source: title_battery
             spread: 0.16
             opacity: 0.55
             horizontalOffset: 0
             verticalOffset: 2/*x*tan25degree*/
         }

         QText{
             id: title_battery
             text: TranslationsModel.STR_EV_BATTERY + AppHomeModel.textUpdate
             font.pixelSize: 21
             width: 183
             color: isNor ? (checkDayGui ? "#ffffff" : "#b6c1c8") : "#ff6600"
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
             opacity: 0.55
             horizontalOffset: 0
             verticalOffset: 2/*x*tan25degree*/
         }

         QText{
             id: value_battery
             text: typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.display_Batlevel >= 0 ? AppPHEVModel.display_Batlevel : "---") : ""
             verticalAlignment: Text.AlignVCenter
             horizontalAlignment: Text.AlignRight
             font.pixelSize: 63
             lineHeightMode: Text.FixedHeight
             lineHeight: this.font.pixelSize
             color:  isNor ? (checkDayGui ? "#ffffff" : "#b6c1c8") : "#ff6600"
             font.family: "HKMC_FONT_B"
             anchors.verticalCenter: parent.top
             anchors.verticalCenterOffset: 58
             anchors.left: parent.left
             anchors.leftMargin: (150 - value_battery.width)/2
         }

         Q_ThemeImage {
             id: img_battery_unit
             themeSource: isNor ? defineModel.home_ic_battery_unit_nor : defineModel.home_ic_battery_unit_war
             height: sourceSize.height
             width: sourceSize.width
             anchors.top: value_battery.top
             anchors.left: value_battery.right
             anchors.leftMargin: 1
         }
     }
     QText{
         id: range_label
         text: TranslationsModel.STR_EV_RANGE + AppHomeModel.textUpdate
         verticalAlignment: Text.AlignVCenter
         horizontalAlignment: Text.AlignHCenter
         font.pixelSize: 24
         width: 128
         color:  HomeThemeHelper.normalTextEVColor
         font.family: "HKMC_FONT_B"
         anchors.verticalCenter: parent.top
         anchors.verticalCenterOffset: 267
         anchors.left: parent.left
         anchors.leftMargin: 663
     }

     QText{
         id: range_value
         text: typeof AppPHEVModel != 'undefined' ?  (((root.rangeWidgetConvert > 0) && !AppPHEVModel.dte_Calc  && (AppPHEVModel.dteOffDisp !== 1)) ? root.rangeWidgetConvert.toFixed(0) : "---")
                                                   : ""
         verticalAlignment: Text.AlignVCenter
         horizontalAlignment: Text.AlignRight
         font.pixelSize: 36
         width: contentWidth
         anchors.verticalCenter: parent.top
         anchors.verticalCenterOffset: 313
         anchors.left: parent.left
         anchors.leftMargin:663 + (128 - range_value.contentWidth - range_unit.contentWidth)/2
         color:  HomeThemeHelper.firstTextPHEVColor
         font.family: "HKMC_FONT_B"
     }

     QText{
         id: range_unit
         text: typeof AppPHEVModel != 'undefined' ? (((AppPHEVModel.vcuReady === 1) && (root.rangeWidgetConvert > 0) && !AppPHEVModel.dte_Calc  && (AppPHEVModel.dteOffDisp !== 1))? unit : "")
                                                   : ""
         verticalAlignment: Text.AlignVCenter
         horizontalAlignment: Text.AlignLeft
         font.pixelSize: 36
         width: contentWidth
         color:  HomeThemeHelper.firstTextPHEVColor
         font.family: "HKMC_FONT_B"
         anchors.verticalCenter: range_value.verticalCenter
         anchors.left: range_value.right
     }

}


