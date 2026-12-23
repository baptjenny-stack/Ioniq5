import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"

QEvMenuCard{
    id: root
    /************************************ PROPERTIES ************************************/
    width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 463:303
    height: 189
    title: TranslationsModel.STR_EV_ECO_DRIVING

    Item
    {
        id: idEcoImgBG
        anchors.top: parent.top
        anchors.topMargin: contentTopMargin+24
        anchors.horizontalCenter: parent.horizontalCenter
        width: 285
        height: 86
        Q_ThemeImage
        {
            id: co2_image
            anchors.left: parent.left
            anchors.leftMargin: 31
            themeSource: defineModel.ev_ic_co2
        }
        Q_ThemeImage
        {
            id: co2_arrow
            anchors.left: co2_image.right
            anchors.leftMargin: 15
            anchors.top: parent.top
            anchors.topMargin: 29
            themeSource: defineModel.ev_ic_co2_arrow
        }
        QText
        {
            id: co2_value
            anchors.left: co2_arrow.right
            anchors.leftMargin: 6
            anchors.verticalCenter: co2_arrow.top
            anchors.verticalCenterOffset: 12
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            fontSize: ConstantModel.FONT_SIZE_30
            color: ConstantModel.GENERAL_COLOR_WHITE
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
    }
}
