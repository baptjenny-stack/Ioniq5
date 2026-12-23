import QtQuick 2.0
import "../"
import "../ev"
import HMIEVENTS 1.0
import APPENUMS 1.0

QEvButtonBox {
    id: root

    property alias title: idTitle.text
    property alias txtHAlig: idTitle.horizontalAlignment
    property alias txtFontSize: idTitle.fontSize

    /************************************ PROPERTIES ************************************/
    btnWidth: root.width
    btnHeight: root.height

    /************************************ UI ************************************/
    // Title text
    QText{
        id: idTitle
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 30
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: btnWidth - 2 * 24
        fontSize: ConstantModel.FONT_SIZE_33
        color: ConstantModel.GENERAL_COLOR_WHITE
    }

    QCustomImage{
        anchors.top: parent.top
        anchors.topMargin:  30+27
        width: parent.width
        height: 2
        imagePath: "ev/ev_bg_list_line"
    }
}

