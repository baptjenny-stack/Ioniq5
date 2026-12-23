import "../components/common"
import "../components/common/ev"
import "../components/common/phev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

QSubScreenCenter{
    id: root
    y: ConstantModel.MENU_BAR_HEIGHT

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property bool isCharging: AppPHEVModel.batChgSts && AppPHEVModel.stdChgSts
    property bool isClimateOn: AppPHEVModel.climateSts && !AppPHEVModel.isClimateOnTimerActive
    property int distanceToEmpty: AppPHEVModel.totalDTE
    property int distanceEclectric: AppPHEVModel.DTE
    property int distanceGasoline:
    {
        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
        {
            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_MILE)
            {
                return AppPHEVModel.DTE > 0 ? AppPHEVModel.totalDTE - AppPHEVModel.DTE : AppPHEVModel.totalDTE
            }else
            {
                return AppPHEVModel.DTE > 0 ? Math.round(AppPHEVModel.totalDTE*412.0/256.0) -  Math.round(AppPHEVModel.DTE*412.0/256.0) : Math.round(AppPHEVModel.totalDTE*412.0/256.0)
            }
        }else
        {
            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_KM)
            {
                return AppPHEVModel.DTE > 0 ? AppPHEVModel.totalDTE - AppPHEVModel.DTE : AppPHEVModel.totalDTE
            }else
            {
                return  AppPHEVModel.DTE > 0 ? Math.round(AppPHEVModel.totalDTE*256.0/412.0) -  Math.round(AppPHEVModel.DTE*256.0/412.0) : Math.round(AppPHEVModel.totalDTE*256.0/412.0)
            }
        }
    }
    property bool dte_Calc: AppPHEVModel.dte_Calc

    property int distanceNormalStd: 70
    property int distanceNormalPort: 70

    screenTitle: TranslationsModel.STR_EV_ENERGY_INFORMATION
    //screenIco: defineModel.ico_ev_title_info

    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent

        Item{
            id: idEInfo
            x: 35
            y: 102
            width: 1204
            height: 170

            QPHEVEnergyInfoItem
            {
                id: totalRange
                infoItemWidth: 355
                itemWidth: 295
                itemLabel: TranslationsModel.STR_PHEV_RANGE
                iconVisible: false
                itemValueColor: ConstantModel.GENERAL_COLOR_WHITE
                itemValue:
                {
                    if(distanceToEmpty > 0)
                    {
                        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                        {
                            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_MILE)
                            {
                                return distanceToEmpty.toFixed(0)
                            }else
                            {
                                return (distanceToEmpty*412.0/256.0).toFixed(0)
                            }
                        }else
                        {
                            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_KM)
                            {
                                return distanceToEmpty.toFixed(0)
                            }else
                            {
                                return (distanceToEmpty*256.0/412.0).toFixed(0)
                            }
                        }
                    }
                    else
                    {
                        return "---"
                    }
                }
                itemUnit:
                {
                    if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                    {
                        return TranslationsModel.STR_EV_UNIT_KM
                    }else
                    {
                        return TranslationsModel.STR_EV_UNIT_MILE
                    }
                }
                unitMargin: 15
//                loadingVisible: dte_Calc
            }

            QPHEVEnergyInfoItem
            {
                id: electric
                infoItemWidth: 280
                itemWidth: 220
                itemLabelFontsize: ConstantModel.FONT_SIZE_32
                itemValueColor: HomeThemeHelper.selectedTextEVColor
                itemValueFontsize: ConstantModel.FONT_SIZE_40
                itemUnitFontsize: ConstantModel.FONT_SIZE_32
                unitVerticalMargin: 3
                anchors.left: totalRange.right
                itemLabel: TranslationsModel.STR_PHEV_ELECTRIC
                iconVisible: false
                itemValue:
                {
                    if(distanceEclectric > 0)
                    {
                        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                        {
                            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_MILE)
                            {
                                return distanceEclectric.toFixed(0)
                            }else
                            {
                                return (distanceEclectric*412.0/256.0).toFixed(0)
                            }
                        }else
                        {
                            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_KM)
                            {
                                return distanceEclectric.toFixed(0)
                            }else
                            {
                                return  (distanceEclectric*256.0/412.0).toFixed(0)
                            }
                        }
                    }else if(distanceEclectric <= 0 && distanceGasoline > 0)
                    {
                        return 0
                    }
                    else
                    {
                        return "---"
                    }
                }
                itemUnit:
                {
                    if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                    {
                        return TranslationsModel.STR_EV_UNIT_KM
                    }else
                    {
                        return TranslationsModel.STR_EV_UNIT_MILE
                    }
                }
                unitMargin: 15
//                loadingVisible: dte_Calc
            }

            QPHEVEnergyInfoItem
            {
                id: gasoline
                infoItemWidth: 280
                itemWidth: 220
                itemLabelFontsize: ConstantModel.FONT_SIZE_32
                itemValueColor: ConstantModel.GENERAL_COLOR_WHITE
                itemValueFontsize: ConstantModel.FONT_SIZE_40
                itemUnitFontsize: ConstantModel.FONT_SIZE_32
                unitVerticalMargin: 3
                anchors.left: electric.right
                itemLabel: TranslationsModel.STR_PHEV_GASOLINE
                iconVisible: false
                itemValue:
                {
                    if(distanceGasoline > 0)
                    {
                        return distanceGasoline.toFixed(0)
                    }
                    else
                    {
                        return "---"
                    }
                }
                itemUnit:
                {
                    if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                    {
                        return TranslationsModel.STR_EV_UNIT_KM
                    }else
                    {
                        return TranslationsModel.STR_EV_UNIT_MILE
                    }
                }
                unitMargin: 15
//                loadingVisible: dte_Calc
            }

            Q_ThemeImage
            {
                id: idLine
                anchors.left: gasoline.right
                themeSource: defineModel.phev_bg_list_line_h
            }

            QPHEVEnergyInfoItem
            {
                id: battery
                infoItemWidth: 286
                itemWidth: 226
                anchors.left: idLine.right
                itemLabel: TranslationsModel.STR_EV_BATTERY
                iconVisible: false
                itemValueColor: isCharging || AppPHEVModel.batLevel > 25 ? HomeThemeHelper.selectedTextEVColor : ConstantModel.GENERAL_COLOR_WHITE
                itemValue: AppPHEVModel.batLevel >= 0 ? AppPHEVModel.batLevel : "---"
                itemUnit: TranslationsModel.STR_EV_VARI_PERCENT.replace("[##]",'')
//                loadingVisible: false //TODO
                unitMargin: 15
            }
        }

        /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        Q_ThemeImage{
            id: idNormal
            themeSource: defineModel.phev_bg_box_info_02
            anchors.left: idEInfo.left
            anchors.top: idEInfo.bottom
            anchors.topMargin: 12
            visible: !isCharging
            QPHEVEnergyInfoChargingBarLab{
                id: idStand
                icon: defineModel.ico_ev_charger_02
                speedLabel: TranslationsModel.STR_EV_NORMAL_STAND
                timeLabel: getRealChgRemTimeLabel(AppPHEVModel.stdChgRemTime)
                anchors.top: parent.top
                anchors.left: parent.left
                press_state: idNormal.mousePressed || idNormal.mousePresseLong
            }
            QPHEVEnergyInfoChargingBarLab{
                icon: defineModel.ico_ev_charger_02
                speedLabel: TranslationsModel.STR_EV_NORMAL_PORTABLE
                timeLabel: getRealChgRemTimeLabel(AppPHEVModel.portChgRemTime)
                anchors.top: idStand.bottom
                anchors.left: parent.left
                press_state: idNormal.mousePressed || idNormal.mousePresseLong
            }
        }

        /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        Q_ThemeImage{
            id: idChgMode
            visible: isCharging
            themeSource: defineModel.phev_bg_box_info_01
            anchors.left: idEInfo.left
            anchors.top: idEInfo.bottom
            anchors.topMargin: 12
            QPHEVEnergyInfoChargingBarLab{
                icon: defineModel.ico_ev_charger_02
                speedLabel: TranslationsModel.STR_EV_NORMAL
                timeLabel: AppPHEVModel.realScChgRemTime > 0 || AppPHEVModel.batLevel >= 99.9 ? getRealChgRemTimeLabel(AppPHEVModel.realScChgRemTime)
                                                             : (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage ? TranslationsModel.STR_EV_HH_MM.replace("[HH]", "--").replace("[MM]", "--")
                                                                                                                    : "--:-- " + TranslationsModel.STR_EV_HOUR)
                anchors.top: parent.top
                anchors.left: parent.left
                press_state: idNormal.mousePressed || idNormal.mousePresseLong
            }
        }
        QText{
            id: idChargingTxt
            anchors.left: idChgMode.left
            anchors.verticalCenter: idChgMode.bottom
            anchors.verticalCenterOffset: 102
            width: 1262
            fontSize: 48
            horizontalAlignment: Text.AlignHCenter
            text: TranslationsModel.STR_EV_CHARGING
            visible: isCharging
        }

//        /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        QText{
            anchors.left: idEInfo.left
            anchors.verticalCenter:  parent.bottom
            anchors.verticalCenterOffset: -43
            fontSize: ConstantModel.FONT_SIZE_33
            color: ConstantModel.GENERAL_COLOR_GREY
            horizontalAlignment: Text.AlignHCenter
            width: idNormal.width
            text: isCharging ? getRealChgRemTimeLabelFull(AppPHEVModel.realScChgRemTime) : TranslationsModel.STR_EV_CHARGING_TIME_WARNING
        }

        QContainRightGuideText{
            id: guideText
            visible: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
            label: TranslationsModel.STR_PHEV_ENERGY_INFO_SS
        }
    }

    function getRealChgRemTimeLabelFull(time){
        var percent = 100
        if( time === 0 && AppPHEVModel.batLevel < 99.9) {
            if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
            {
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg("--").arg("--").replace("$s", "%").replace("$s", "").replace("$s", "")
            }
            return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg("--:--").replace("$s", "%").replace("$s", " " + TranslationsModel.STR_EV_HOUR)
        }
        if( time < 60 ){
            if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
            {
                 return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_M.arg(percent).arg(time).replace("$s", "%").replace("$s", "")
            }
           return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg(time + " min").replace("$s", "%").replace("$s", "")
        }

        if( 0 === time % 60 ){
            if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
            {
                return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg(Math.floor(time/60)).arg("").replace("$s", "%").replace("$s", "").replace("$s ", "").replace(TranslationsModel.STR_EV_MIN, "").replace("$s", "")
            }
        }

        if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
        {
            return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED_H_M.arg(percent).arg(Math.floor(time/60)).arg(time%60).replace("$s", "%").replace("$s", "").replace("$s", "")
        }

        return TranslationsModel.STR_EV_VARI_CHARGING_COMPLETED.arg(percent).arg(Math.floor(time/60) + ":" + (time%60 >= 10 ? time%60 : "0" + time%60)).replace("$s", "%").replace("$s", " " + TranslationsModel.STR_EV_HOUR)
    }

    function getRealChgRemTimeLabel(time){
        if( time < 60 ){
            return time + " " + TranslationsModel.STR_EV_MIN
        }
        if( 0 === time % 60 ){
            if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
            {
                return TranslationsModel.STR_EV_HH_MM.replace("[HH]", Math.floor(time/60)).replace(" [MM] ", "").replace(TranslationsModel.STR_EV_MIN, "").replace("[MM]", "")
            }
        }
        if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage || APPENUMS.E_LANGUAGE_CN_TC === AppPHEVModel.curLanguage)
        {
            return TranslationsModel.STR_EV_HH_MM.replace("[HH]", Math.floor(time/60)).replace("[MM]", time%60)
        }

        return Math.floor(time/60)+ ":" + (time%60 >= 10 ? time%60 : "0" + time%60) + " " + TranslationsModel.STR_EV_HOUR
    }

    Component.onCompleted: {
        animation.startAnimation()
        console.log("Screen_PHEV_EnergyInfo_Main.qml onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
                    {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                ]})
    }
}
