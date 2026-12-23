import QtQuick 2.0
import APPENUMS 1.0
import "../"


Item{
    id: root
    property string label: ""
    x: 1280
    y: ConstantModel.MENU_BAR_HEIGHT

    width: 640
    height: ConstantModel.CONTENT_AREA_HEIGHT

    Q_ThemeImage{
        id: idTabLine
        width: sourceSize.width
        height: sourceSize.height
        themeSource: defineModel.co_bg_list_tabline
    }

    QText{
        id: idTxt
        anchors.left: parent.left
        anchors.leftMargin: 35
        text:""
        //anchors.right: parent.right
        //anchors.rightMargin: 27
        width: 572
        height: parent.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeight: 45
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        onTextChanged: {
            idTxt.font.pixelSize = 39
            if (idTxt.lineCount > 10){
                idTxt.font.pixelSize = 32
            }
        }
        Component.onCompleted:
        {
            idTxt.text = Qt.binding(function(){return root.label})
        }
    }
}

