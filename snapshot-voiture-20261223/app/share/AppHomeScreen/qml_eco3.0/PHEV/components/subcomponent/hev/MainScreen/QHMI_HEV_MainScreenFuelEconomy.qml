import "../../../../components/common"
import "../../../../components/common/hev"
import "../../../../components/common/ev"

import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0

QEvMenuCardnew{
    id: rootbtn
    width: 619
    height: 522
    title: TranslationsModel.STR_HOME_FUEL_ECONOMY
    number_image: "_01"

    property string fuelUnit: AppPHEVModel.unitFuelHEV
    property string elecUnit: "kW"

    QText{
        id: txt_average
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        text: TranslationsModel.STR_PHEV_ECO_AVERAGE
        anchors{
            verticalCenter: parent.top
            verticalCenterOffset: 106
            left: parent.left
            leftMargin: 46
        }
        font.pixelSize: 33
        width: 527
    }

    QText{
        id: txt_average_Value
        text:  !AppHomeModel.ignStatus ? "--.-": (AppPHEVModel.avgFCL < 0) ? "--.-" : ((AppPHEVModel.avgFCL < 100) ? (AppPHEVModel.avgFCL).toFixed(1): (AppPHEVModel.avgFCL).toFixed(0))
        anchors{
            verticalCenter: txt_average.verticalCenter
            verticalCenterOffset: 94
            right: txt_average_Unit.left
            rightMargin: 18
        }
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 90
        width: contentWidth
    }

    QText{
        id: txt_average_Unit
        visible: AppHomeModel.ignStatus ? true : false
        text: fuelUnit
        anchors{
            verticalCenter: txt_average_Value.verticalCenter
            verticalCenterOffset: 19
            left: parent.right
            leftMargin: -200
        }
        font.pixelSize: 39
    }

    QText{
        id: txt_elec_use
        text: TranslationsModel.STR_PHEV_ELECTRIC_MOTOR_USE
        anchors{
            verticalCenter: txt_average_Unit.verticalCenter
            verticalCenterOffset: 117
            left: txt_average.left
        }
        font.pixelSize: 33
        width: 527
    }

    QText{
        id: txt_elec_Value
        text: !AppHomeModel.ignStatus ? "--.-": (AppPHEVModel.avgMGPwr < 0) ? "--.-" : AppPHEVModel.avgMGPwr.toFixed(1)
        anchors{
            verticalCenter: txt_elec_use.verticalCenter
            verticalCenterOffset: 94
            right: txt_elec_Unit.left
            rightMargin: 18
        }
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 90
        color: HomeThemeHelper.selectedTextEVColor
        width: contentWidth
    }

    QText{
        id: txt_elec_Unit
        text: elecUnit
        anchors{
            verticalCenter: txt_elec_Value.verticalCenter
            verticalCenterOffset: 19
            left: txt_average_Unit.left
        }
        horizontalAlignment: Text.AlignLeft
        font.pixelSize: 39
        color: HomeThemeHelper.selectedTextEVColor
    }
}

