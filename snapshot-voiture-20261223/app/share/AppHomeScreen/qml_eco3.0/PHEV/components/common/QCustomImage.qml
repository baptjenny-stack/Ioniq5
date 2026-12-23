import QtQuick 2.0
import "../../../component/common"


Item {
    property string imagePath: ""
    height: left_image.height
    Q_ThemeImage{
        id: left_image
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_l.png"
    }

    Q_ThemeImage{
        id: middle_repeat
        anchors.left: left_image.right
        width: parent.width - left_image.width - right_image.width
        height: sourceSize.height
        fillMode: Image.TileHorizontally
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_m.png"
    }

    Q_ThemeImage {
        id: right_image
        anchors.right: parent.right
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_r.png"
    }
}

