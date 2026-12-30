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
        visible: false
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
        visible: false
        themeSource: defineModel.home_ic_battery_cover.replace("@", getImgType())
        height: sourceSize.height
        width: sourceSize.width
    }

     Rectangle {
         x: 187
         y: 265
         width: 202
         height: 89
         radius: 12
         color: checkDayGui ? "#E7EAED" : "#3A3F44"
         opacity: 0.92
         Rectangle {
             anchors.horizontalCenter: parent.horizontalCenter
             y: 42
             width: parent.width - 24
             height: 1
             color: checkDayGui ? "#C9CED3" : "#4A5056"
         }
     }
     QText{
         id: bat_label
         text: TranslationsModel.STR_EV_BATTERY + AppHomeModel.textUpdate
         verticalAlignment: Text.AlignVCenter
         horizontalAlignment: Text.AlignHCenter
         font.pixelSize: 24
         width: 128
         color:  HomeThemeHelper.normalTextEVColor
         font.family: "HKMC_FONT_B"
         anchors.verticalCenter: parent.top
         anchors.verticalCenterOffset: 286
         anchors.left: parent.left
         anchors.leftMargin: 223
     }

     QText{
         id: bat_value
         text: typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.display_Batlevel >= 0 ? AppPHEVModel.display_Batlevel : "---") : ""
         verticalAlignment: Text.AlignVCenter
         horizontalAlignment: Text.AlignRight
         font.pixelSize: 36
         width: contentWidth
         anchors.verticalCenter: parent.top
         anchors.verticalCenterOffset: 332
         anchors.left: parent.left
         anchors.leftMargin: 223 + (128 - bat_value.contentWidth - bat_unit.contentWidth)/2
         color:  HomeThemeHelper.firstTextPHEVColor
         font.family: "HKMC_FONT_B"
     }

     QText{
         id: bat_unit
         text: "%"
         font.pixelSize: 36
         color:  HomeThemeHelper.firstTextPHEVColor
         font.family: "HKMC_FONT_B"
         anchors.verticalCenter: bat_value.verticalCenter
         anchors.left: bat_value.right
     }
     Rectangle {
         x: 429
         y: 265
         width: 202
         height: 89
         radius: 12
         color: checkDayGui ? "#E7EAED" : "#3A3F44"
         opacity: 0.92
         Rectangle {
             anchors.horizontalCenter: parent.horizontalCenter
             y: 42
             width: parent.width - 24
             height: 1
             color: checkDayGui ? "#C9CED3" : "#4A5056"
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
         anchors.verticalCenterOffset: 286
         anchors.left: parent.left
         anchors.leftMargin: 465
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
         anchors.verticalCenterOffset: 332
         anchors.left: parent.left
         anchors.leftMargin:465 + (128 - range_value.contentWidth - range_unit.contentWidth)/2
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

     // ---- ficelle trappe de charge : pastille eclair + cable vers le flanc (meme fonction que la tuile) ----
     property bool wDoorKnown: false
     property bool wDoorBusy: false
     property int  wDoorState: 0
     property bool wServiceOk: false
     readonly property bool wDoorOpen: wDoorKnown && wDoorState === 1
     readonly property bool wDoorEnabled: wServiceOk && !wDoorBusy

     function wDoorRefresh() {
         var xhr = new XMLHttpRequest()
         xhr.onreadystatechange = function() {
             if (xhr.readyState !== XMLHttpRequest.DONE) return
             if (xhr.status !== 200) { wServiceOk = false; return }
             wServiceOk = true
             try {
                 var d = JSON.parse(xhr.responseText)
                 wDoorState = (typeof d.door_state === "number") ? d.door_state : 0
                 wDoorKnown = d.door_known === true
                 wDoorBusy = d.door_busy === true
             } catch (e) {}
         }
         xhr.open("GET", "http://127.0.0.1:8088/status")
         xhr.send()
     }
     function wDoorToggle() {
         if (!wDoorEnabled) return
         var xhr = new XMLHttpRequest()
         xhr.onreadystatechange = function() {}
         xhr.open("POST", "http://127.0.0.1:8088" + (wDoorOpen ? "/chargedoor/close" : "/chargedoor/open"))
         xhr.send()
     }
     Component.onCompleted: wDoorRefresh()
     Timer { interval: 5000; running: true; repeat: true; onTriggered: wDoorRefresh() }

     Canvas {
         id: wFicelle
         x: 10
         y: -100
         width: 120
         height: 160
         antialiasing: true
         property bool wOk: root.wServiceOk
         property bool wOpen: root.wDoorOpen
         onWOkChanged: requestPaint()
         onWOpenChanged: requestPaint()
         onPaint: {
             var ctx = getContext("2d")
             ctx.clearRect(0, 0, width, height)
             ctx.strokeStyle = wOk ? (checkDayGui ? "#3E4850" : "#C9CED3")
                                          : (checkDayGui ? "#9AA5AD" : "#5A636B")
             ctx.lineWidth = 4
             ctx.lineCap = "round"
             ctx.beginPath()
             ctx.moveTo(30, 18)
             ctx.quadraticCurveTo(30, 96, 68, 146)
             ctx.stroke()
             ctx.fillStyle = wOk ? (checkDayGui ? "#3E4850" : "#C9CED3")
                                        : (checkDayGui ? "#9AA5AD" : "#5A636B")
             ctx.fillRect(58, 138, 22, 14)
         }
     }
     Item {
         id: wPlug
         x: 12
         y: -138
         width: 56
         height: 56
         Rectangle {
             anchors.fill: parent
             radius: 28
             color: checkDayGui ? "#E7EAED" : "#3A3F44"
             opacity: wServiceOk ? 0.92 : 0.45
             border.color: wOpen ? "#2AA66A" : (checkDayGui ? "#C9CED3" : "#4A5056")
             border.width: wDoorOpen ? 2 : 1
         }
         Canvas {
             id: wEclair
             anchors.centerIn: parent
             width: 26
             height: 34
             property bool wOk: root.wServiceOk
             property bool wOpen: root.wDoorOpen
             onWOkChanged: requestPaint()
             onWOpenChanged: requestPaint()
             onPaint: {
                 var ctx = getContext("2d")
                 ctx.clearRect(0, 0, width, height)
                 ctx.fillStyle = !wOk ? (checkDayGui ? "#9AA5AD" : "#5A636B")
                               : wOpen ? "#2AA66A" : (checkDayGui ? "#3A4550" : "#E8ECEF")
                 ctx.beginPath()
                 ctx.moveTo(15, 3)
                 ctx.lineTo(7, 19)
                 ctx.lineTo(13, 19)
                 ctx.lineTo(11, 31)
                 ctx.lineTo(22, 14)
                 ctx.lineTo(15.5, 14)
                 ctx.closePath()
                 ctx.fill()
             }
         }
         MouseArea {
             anchors.fill: parent
             onClicked: wDoorToggle()
         }
     }

}


