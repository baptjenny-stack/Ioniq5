import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QEvButtonBoxnew {
    id: root

    property alias title: idTitle.text
    property int contentTopMargin: 57//28+27+2

    /************************************ PROPERTIES ************************************/
    btnWidth: root.width
    btnHeight: root.height

    /************************************ UI ************************************/
    // Title text
    QText{
        id: idTitle
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.top: parent.top
        anchors.topMargin: 13.5
        visible: lineCount === 1
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        width: btnWidth - 2 * 24
        fontSize: ConstantModel.FONT_SIZE_39
        color: root.enabled ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_DISABLE
    }
    // HKGENVW-27660, HKGENVW-28681
    QText{
        id: idTitle2
        visible: !idTitle.visible
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.top: parent.top
        anchors.topMargin: 13.5
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        width: btnWidth - 2 * 24
        fontSize:ConstantModel.FONT_SIZE_32
        color: root.enabled ? ConstantModel.GENERAL_COLOR_WHITE : ConstantModel.GENERAL_COLOR_DISABLE
        text: idTitle.text
        lineHeight: ConstantModel.FONT_SIZE_30
    }
    Component.onCompleted: {

    }
}
