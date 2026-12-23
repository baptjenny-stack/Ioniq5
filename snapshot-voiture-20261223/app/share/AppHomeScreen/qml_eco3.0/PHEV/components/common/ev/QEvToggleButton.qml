import QtQuick 2.0
import "../"


QEvButtonBox{
    property bool mStatus: false // TRUE if the value binding to toggle button is true
    property alias title: idTxt.text
    imagePattern: "ev/ev_btn_bg_h58"
    btnWidth: 13+449+24+90
    btnHeight: 58

    Q_ThemeImage{
        id: idStatus
        anchors.left: parent.left
        anchors.leftMargin: 13
        themeSource: mStatus?(ConstantModel.IMAGE_PROVIDER+"ev/ev_etc_s_on.png"):(ConstantModel.IMAGE_PROVIDER+"ev/ev_etc_s_off.png")
        anchors.verticalCenter: parent.verticalCenter
    }
    QText{
        id: idTxt
        width: 523
        anchors.right: parent.right
        anchors.rightMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 33
    }
}
