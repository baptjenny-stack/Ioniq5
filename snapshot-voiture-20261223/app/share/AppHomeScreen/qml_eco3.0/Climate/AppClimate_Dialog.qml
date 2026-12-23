import QtQuick 2.1
import "Component"

Rectangle {
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    width: (AppHomeModel.isWideScr)? 1920 : 1280
    height: 630
    color: !isDay? "#000000"  : "#FFFFFF"
    y: ConstantModel.STATUS_BAR_HEIGHT
    QHMI_DiagDisp {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 180
        selfDiagDisp: appClimateModel.seftDiagDisp
    }
}
