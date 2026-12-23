import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QItem{
    id: idBarLab
    width: 1262
    height: 54
    property alias icon: ev_ic_charger.source
    property alias speedLabel: txtSpeed.text
    property alias timeLabel: txtTime.text
    property alias arrowIcon: arrow_r.source
    property bool press_state: false
    Q_ThemeImage{
        id: ev_ic_charger
        anchors{
            left: parent.left
            leftMargin: 23
        }
    }
    QText{
        id: txtSpeed
        fontSize: 34
        color: "#ffffff"
        width: 367
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: ev_ic_charger.right
        anchors.leftMargin: 15
    }
    QText{
        id: txtTime
        width: 227
        anchors.right: parent.right
        anchors.rightMargin: 90
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        fontSize: 34
        color: idBarLab.press_state && AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_HMC ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_GREY
    }
    QItem{
        id: arrowIcon
        width: 59
        height: parent.height
        anchors{
            right: parent.right

        }
        Q_ThemeImage{
            id: arrow_r
            anchors{
                left: parent.left
                verticalCenter: parent.verticalCenter
            }
        }
    }
}
