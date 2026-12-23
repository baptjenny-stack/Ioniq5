import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/phev"

QPHEvMenuCardnew {
    id: root

    /************************************ PROPERTIES ************************************/
    btnWidth: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?485:323
    btnHeight: 522
    number_image: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? "_01":"_02"

    title: TranslationsModel.STR_EV_ENERGY_INFORMATION

    /************************************ UI ************************************/
    Item
    {
        id: percent
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: isWideScreen ? 223 : 221
        width: idBtPercentValue.width + idBtPercentSym.width
        QText{
            id: idBtPercentValue
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            fontSize: isWideScreen ? ConstantModel.FONT_SIZE_100 : ConstantModel.FONT_SIZE_80
            color: idBattery.isCharging || AppPHEVModel.batLevel > 25 ? HomeThemeHelper.selectedTextEVColor: ConstantModel.GENERAL_COLOR_WHITE
            text: AppPHEVModel.batLevel >= 0 ? AppPHEVModel.batLevel : "---"
        }

        QText{
            id: idBtPercentSym
            anchors.left: idBtPercentValue.right
            anchors.leftMargin: isWideScreen ? 26 : 17
            anchors.verticalCenter: idBtPercentValue.verticalCenter
            anchors.verticalCenterOffset: isWideScreen ? 11 : 9
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            fontSize: isWideScreen ? ConstantModel.FONT_SIZE_60 : ConstantModel.FONT_SIZE_48
            color: idBattery.isCharging || AppPHEVModel.batLevel > 25 ? HomeThemeHelper.selectedTextEVColor : ConstantModel.GENERAL_COLOR_WHITE
            text: "%"
        }
    }

    QPHEVBattery{
        id: idBattery
        anchors.left: parent.left
        anchors.leftMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?158:76
        anchors.top: percent.verticalCenter
        anchors.topMargin: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?158:160
        width: 172
        height: 82
        batCapacity: AppPHEVModel.batCapacity
        isLowBattery: AppPHEVModel.lowFuelWrn === 1 || AppPHEVModel.lowFuelWrn === 2 || AppPHEVModel.lowFuelWrn === 3
        isCharging: AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
    }
}
