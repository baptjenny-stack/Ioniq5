import QtQuick 2.0
import "../"
import "../phev"

import HMIEVENTS 1.0
import APPENUMS 1.0

QPHEvButtonBoxnew {
    id: root

    property alias title: idTitle.text

    /************************************ PROPERTIES ************************************/
    btnWidth: root.width
    btnHeight: root.height

    /************************************ UI ************************************/
    // Title text
    QText{
        id: idTitle
        anchors.left: parent.left
        anchors.leftMargin: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 15 : 10
        anchors.top: parent.top
        anchors.topMargin: isWideScreen ? 35.5 : 42
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? btnWidth - 30 : btnWidth - 20
        fontSize: isWideScreen ? ConstantModel.FONT_SIZE_39 : ConstantModel.FONT_SIZE_30
        color: ConstantModel.GENERAL_COLOR_WHITE
    }
}
