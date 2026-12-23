import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QItem{
    id: idBarLab
    width: 1204
    height: 86
    property alias icon: ev_ic_charger.source
    property alias speedLabel: txtSpeed.text
    property alias timeLabel: txtTime.text
    property bool press_state: false
    Q_ThemeImage{
        id: ev_ic_charger
        anchors{
            left: parent.left
            leftMargin: 55
            top: parent.top
            topMargin: 17
        }
    }
    QText{
        id: txtSpeed
        fontSize: ConstantModel.FONT_SIZE_36
        color: ConstantModel.GENERAL_COLOR_848484
        width: 367
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: ev_ic_charger.right
        anchors.leftMargin: 27
    }
    QText{
        id: txtTime
        width: 240
        anchors.right: parent.right
        anchors.rightMargin: 70
        anchors.verticalCenter: txtSpeed.verticalCenter
        horizontalAlignment: Text.AlignRight
        fontSize: ConstantModel.FONT_SIZE_36
        color: idBarLab.press_state && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY
    }
}
