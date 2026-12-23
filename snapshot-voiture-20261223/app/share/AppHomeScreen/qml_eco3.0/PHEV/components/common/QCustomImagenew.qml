import QtQuick 2.0
import "../../../component/common"


Item {
    property string imagePath: ""
    height: left_image.height
    Q_ThemeImage{
        id: left_image
        anchors.left: parent.left
        width: parent.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+".png"
    }
}

