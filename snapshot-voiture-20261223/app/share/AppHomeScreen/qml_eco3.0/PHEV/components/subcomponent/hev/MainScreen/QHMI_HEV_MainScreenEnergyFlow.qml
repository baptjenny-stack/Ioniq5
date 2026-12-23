import "../../../../components/common"
import "../../../../components/common/hev"
import "../../../../components/common/ev"

import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0

QEvMenuCardnew{
    id: rootbtn
    width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 1259 : 619
    height: 522
    number_image: "_02"

    title: TranslationsModel.STR_PHEV_ENERGY_FLOW

    QHevEnergyFlowMainItem {
        id: energyImg
        anchors{
            top: parent.top
            left: parent.left
        }
        z: -1
    }
}

