import QtQuick 2.0
import "../../../../components/common"
import "../../../../components/common/phev"
import HMIEVENTS 1.0
import APPENUMS 1.0

QPHEvMenuCardnew {
    id: root

    /************************************ PROPERTIES ************************************/
    btnWidth: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?390:221
    btnHeight: 256
    number_image: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? "_01":"_02"

    title: isWideScreen ? TranslationsModel.STR_PHEV_ENERGY_FLOW : TranslationsModel.STR_PHEV_ENERGY_FLOW_OL

    Q_ThemeImage
    {
        id: low_image
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 124
        themeSource: defineModel.phev_ic_main_flow
    }
}
