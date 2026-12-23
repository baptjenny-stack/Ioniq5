import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import AppClimateEnum       1.0

import "../components/common"
import "../components/common/ev"


QSubScreenCenter{
    id: root
    y: ConstantModel.MENU_BAR_HEIGHT
    screenTitle:  TranslationsModel.STR_EV_SOLAR_ROOF_INFOR
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH


    /*when display KWh,   it should be rounded off from the second decimal place and displayed to the first decimal place.
    The Range of displaying as follows from 1,000.0 ~ 8,000.0 KWh
    Ex , if value is 1,000,790Wh , it should be displayed 1,000.8 KWh,
    it shoud have comma when Sdc_TtlChrgPwrDis value more than 999
    - if unit is Wh, we should only integer .
    - if unit is KWh, we should round off the second decimal*/

    function numberWithCommas(x) {
        return x.toString().replace(/(\d)(?=(\d{3})+(?!\d))/g, '$1,');
    }

    function getValueSolarRoofDislay(data){
         var temp
        if(data >= Math.pow(10,6)){
            temp = (data/1000).toFixed(1)
            return temp
        }else
            return data
    }

    /*The value of signal Sdc_TtlChrgPwrDis should be displayed as integer and it shows from 0 to 8,000,000. and if value is above 999,999Wh, unit should be changed to KWh.
    unit is Wh when value is from 0 to 999,999
    unit is KWh when value is from 1,000,000 to 8,000,000.*/
    function getUnitSolarRoofDislay(data){
        if(data >= Math.pow(10,6)){
            return "kWh"
        }else
            return TranslationsModel.STR_EV_WH
    }

    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
         anchors.left: parent.left
         anchors.top: parent.top
         anchors.topMargin: 90

     }

    Item{
       id: contentArea
       anchors.fill: parent


       Q_ThemeImage{
           id: solor_root
           height: 197
           width: 179
           themeSource: defineModel.ev_ic_solar_roof
           anchors.left: parent.left
           anchors.leftMargin:( parent.width - (width + title.width))/2
           anchors.top: parent.top
           anchors.topMargin: 206
       }

       QText{
           id: title
           text: TranslationsModel.STR_EV_SOLAR_TOTAL_CUMULATIVE_POWER_GENERATION
           font.pixelSize: 39
           color: HomeThemeHelper.normalTextEVColor
           width: contentWidth
           anchors.left: solor_root.right
           anchors.leftMargin: 50
           anchors.top: solor_root.top
           anchors.topMargin: 53
       }


      Item{
          id: value
          height: percent.height
          width: (percent.contentWidth + unit.contentWidth)
          anchors.horizontalCenter: title.horizontalCenter
          anchors.verticalCenter: title.verticalCenter
          anchors.verticalCenterOffset: 70
          //when  Sdc_TtlChrgPwrDis  was 0xFFFFFF ( invalid value ),HU only shows --- without unit
          QText{
              id: percent
              font.pixelSize: 57
              text: (AppPHEVModel.solaTotalAccumulated !== 0xFFFFFF) ? (numberWithCommas( getValueSolarRoofDislay(AppPHEVModel.solaTotalAccumulated) )) : "---"
              color: HomeThemeHelper.ecoFourTextEVColor
              width: contentWidth
              anchors.left: parent.left
              horizontalAlignment: Text.AlignRight
          }

          QText{
              id: unit
              text: (AppPHEVModel.solaTotalAccumulated !== 0xFFFFFF)? getUnitSolarRoofDislay(AppPHEVModel.solaTotalAccumulated) : ""
              font.pixelSize: 57
              color: HomeThemeHelper.ecoFourTextEVColor
              width: contentWidth
              anchors.verticalCenter: percent.verticalCenter
              anchors.left: percent.right
              anchors.leftMargin: 21
          }
      }


      QText{
          id: bottom_text
          text: TranslationsModel.STR_EV_SOLAR_COMMENT
          font.pixelSize: 39
          color: HomeThemeHelper.normalTextEVColor
          width: isWideScreen ? 1800 : 1000
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignHCenter
          anchors.left: parent.left
          anchors.leftMargin: (parent.width - width)/2
          anchors.top: parent.top
          anchors.topMargin: 440
      }

    }

    Connections{
        target: AppPHEVModel
        /*when Sdc_OptSta != 1 ==> go to Main Screen*/
        onSolaInstallSigChanged:{
            if(AppPHEVModel.solaInstallSig !== 1){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
            }
        }
    }

    Component.onCompleted: {
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
                                        {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                     ]})

        /*EV > Manual > Sdc_OptSta (0x0) > Back > Solar roof information screen still remains*/
        if(AppPHEVModel.solaInstallSig !== 1){
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
        }
    }
}
