import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"

QEvMenuCard {
    id: root
    /************************************ PROPERTIES ************************************/
    width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 939 : 619
    height: 324

    title: TranslationsModel.STR_EV_ENERGY_INFORMATION

    QEVBattery{
        id: idBattery
        anchors.left: parent.left
        anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?147:128
        anchors.top: parent.top
        anchors.topMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?contentTopMargin+46:contentTopMargin+19
        width: 204
        height: 102
        batCapacity: AppPHEVModel.batCapacity
        isLowBattery: AppPHEVModel.lowFuelWrn === 1 || AppPHEVModel.lowFuelWrn === 2 || AppPHEVModel.lowFuelWrn === 3
        isCharging: AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
    }

    QText{
        id: idBtPercentValue
//        anchors.right: parent.right
//        anchors.rightMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 622:136
        anchors.left: parent.left
        anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 147 : 347
        anchors.verticalCenter: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?idBattery.bottom:idBattery.top
        anchors.verticalCenterOffset: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?47:47
        width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?139:136
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        fontSize: ConstantModel.FONT_SIZE_66
        font.family: "HKMC_FONT_B"
        clip: true
        color: ConstantModel.GENERAL_COLOR_GREEN
        text: AppPHEVModel.batLevel >= 0 ? AppPHEVModel.batLevel : "---"
    }

    QText{
        id: idBtPercentSym
        anchors.left: idBtPercentValue.right
        anchors.leftMargin: 8
        anchors.verticalCenter: idBtPercentValue.verticalCenter
        anchors.verticalCenterOffset: AppPHEVModel.batLevel >= 0 ? 11 : 0
        width: 26
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSize: ConstantModel.FONT_SIZE_36
        font.family: "HKMC_FONT_B"
        color: ConstantModel.GENERAL_COLOR_GREEN
        text: "%"
    }

    QText{
        id: idTxt
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?(contentTopMargin+86):(contentTopMargin+152)
        anchors.left: parent.left
        anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 431:128
        lineHeightMode: Text.FixedHeight
        lineHeight: 39
        width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?499:427
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        fontSize: ConstantModel.FONT_SIZE_36
        font.family: "HKMC_FONT_R"
        color: "#ffffff"
        text: TranslationsModel.STR_EV_STATE_OF_CHARGE_LIMIT
        wrapMode: Text.WordWrap
    }

    Item{
        id: idFast
        anchors.horizontalCenter: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? undefined : parent.horizontalCenter
        anchors.left:isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? parent.right : undefined
        anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? -(516): undefined
        anchors.top: parent.bottom
        anchors.topMargin:  isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?-(147):-(94)
        width: idFastChargingImg.width + idFastChargingTxt.width + 11
        Q_ThemeImage{
            id: idFastChargingImg
            anchors.left: parent.left
            anchors.top: parent.top
            themeSource: ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_charger_s_01.png"
        }

        QText{
            id: idFastChargingTxt
            anchors.verticalCenter: idFastChargingImg.top
            anchors.verticalCenterOffset: 23
            anchors.left: idFastChargingImg.right
            anchors.leftMargin: 11
            width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?487:undefined
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            fontSize: ConstantModel.FONT_SIZE_36
            font.family: "HKMC_FONT_R"
            text: AppPHEVModel.batChgLvlFast === -1 ? TranslationsModel.STR_EV_FAST+" ---%" : TranslationsModel.STR_EV_FAST+" "+AppPHEVModel.batChgLvlFast+"%"
        }
    }

    Item{
        id: idNormal
        anchors.left:idFast.left
        anchors.verticalCenter: idFast.verticalCenter
        anchors.verticalCenterOffset: 42
        width: idNormalChargingImg.width + idNormalChargingTxt.width + 11
        Q_ThemeImage{
            id: idNormalChargingImg
            anchors.left: parent.left
            anchors.top: parent.top
            themeSource: ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_charger_s_02.png"
        }

        QText{
            id: idNormalChargingTxt
            anchors.verticalCenter: idNormalChargingImg.top
            anchors.verticalCenterOffset: 23
            anchors.left: idNormalChargingImg.right
            anchors.leftMargin: 11
            width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?487:undefined
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            fontSize: ConstantModel.FONT_SIZE_36
            font.family: "HKMC_FONT_R"
            text: AppPHEVModel.batChgLvlNormal === -1 ? TranslationsModel.STR_EV_NORMAL+" ---%" : TranslationsModel.STR_EV_NORMAL+" "+AppPHEVModel.batChgLvlNormal+"%"
        }
    }

}
