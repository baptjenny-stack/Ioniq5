import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../../components/common"

Item {
    id: root
    height : 540
    width : DEVICE_WIDTH === 1920 ? 1545 : 905

    QText{
        id:txt_CO2
        anchors.left: parent.left
        anchors.leftMargin: 33
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 54
        width: 839
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: TranslationsModel.STR_EV_ECO_CO2_REDUCTION
    }

    Q_ThemeImage
    {
        id: eco_co2
        anchors.top: txt_CO2.top
        anchors.topMargin: 68
        anchors.left: txt_CO2.left
        themeSource: defineModel.ev_ic_eco_co2
    }

    Q_ThemeImage
    {
        id: eco_co2_arrow
        anchors.top: eco_co2.top
        anchors.topMargin: 58
        anchors.left: eco_co2.left
        anchors.leftMargin: 451
        themeSource: defineModel.ev_ic_eco_co2_arrow
    }

    QText
    {
        id: co2_reduction
        anchors.left: eco_co2_arrow.left
        anchors.leftMargin: 40
        anchors.verticalCenter: eco_co2_arrow.top
        anchors.verticalCenterOffset: 21
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: 250
        fontSize: ConstantModel.FONT_SIZE_57
        font.family: "HKMC_FONT_B"
        color: ConstantModel.GENERAL_COLOR_GREEN
        text:
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return (AppPHEVModel.CO2Rdc.toFixed(1)/1000).toFixed(1) + TranslationsModel.STR_EV_UNIT_KG.replace("##.#", "")
                }else
                {
                    return "-.-" + TranslationsModel.STR_EV_UNIT_KG.replace("##.#", "")
                }
            }else
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return (AppPHEVModel.CO2Rdc.toFixed(2)*2.2/1000).toFixed(1) + TranslationsModel.STR_EV_UNIT_LB.replace("##.#", "")
                }else
                {
                    return "-.-" + TranslationsModel.STR_EV_UNIT_LB.replace("##.#", "")
                }
            }
        }
    }

    QText
    {
        id: tripDistance
        anchors.left: co2_reduction.left
        anchors.verticalCenter: co2_reduction.verticalCenter
        anchors.verticalCenterOffset: 58
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        fontSize: ConstantModel.FONT_SIZE_33
        width: 243
        color: ConstantModel.GENERAL_COLOR_WHITE
        text:
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return "(" + AppPHEVModel.tripDistance + " " + TranslationsModel.STR_EV_UNIT_KM + ")"
                }else
                {
                    return "(---" + " " + TranslationsModel.STR_EV_UNIT_KM + ")"
                }
            }else
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return "(" + (AppPHEVModel.tripDistance*256.0/412.0).toFixed(0) + TranslationsModel.STR_EV_UNIT_MILE + ")"
                }else
                {
                    return "(---" + TranslationsModel.STR_EV_UNIT_MILE + ")"
                }
            }
        }
    }

    QText{
        id: co2_guide
        anchors.left: txt_CO2.left
        anchors.verticalCenter: tripDistance.verticalCenter
        anchors.verticalCenterOffset: 94 + 22
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        width: 839
        fontSize: ConstantModel.FONT_SIZE_33
        lineHeight: 45
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: ConstantModel.GENERAL_COLOR_GREY
        text:
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return TranslationsModel.STR_EV_DRIVING_CO2_GUIDE.replace("%s", ((AppPHEVModel.CO2Rdc.toFixed(1)/1000).toFixed(1) + TranslationsModel.STR_EV_UNIT_KG.replace("##.#", "")))
                }else
                {
                    return TranslationsModel.STR_EV_DRIVING_CO2_GUIDE.replace("%s", "-.-" + TranslationsModel.STR_EV_UNIT_KG.replace("##.#", ""))
                }
            }else
            {
                if(AppPHEVModel.tripDistance >= 1)
                {
                    return TranslationsModel.STR_EV_DRIVING_CO2_GUIDE.replace("%s", ((AppPHEVModel.CO2Rdc.toFixed(2)*2.2/1000).toFixed(1) + TranslationsModel.STR_EV_UNIT_LB.replace("##.#", "")))
                }else
                {
                    return TranslationsModel.STR_EV_DRIVING_CO2_GUIDE.replace("%s", "-.-" + TranslationsModel.STR_EV_UNIT_LB.replace("##.#", ""))
                }
            }
        }
    }

    Component.onCompleted:
    {
        if(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECODRIVING === AppHomeModel.currentScreen)
        {
            if(AppPHEVModel.isReloadCurrentIndex)
            {
                AppPHEVModel.isDeleteHistory = 0
            } else if (AppPHEVModel.isDeleteHistory ===1)
                AppPHEVModel.isDeleteHistory = 0
        }
        AppHomeModel.listOptMenu = Qt.binding(function(){return [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})

        if(HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN === AppHomeModel.currentScreen){
            AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                                 {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL+ " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                             ]})
        }

    }
}

