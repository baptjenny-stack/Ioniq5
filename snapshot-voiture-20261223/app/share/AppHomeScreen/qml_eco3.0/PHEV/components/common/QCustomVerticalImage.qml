import QtQuick 2.0
import "../../../component/common"


Item {
    property string imagePath: ""
    width: bottom_image.width
    Q_ThemeImage{
        id: bottom_image
        anchors.bottom: parent.bottom
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_b.png"
        visible: parent.height > sourceSize.height
    }

    Q_ThemeImage{
        id: middle_repeat
        anchors.bottom: bottom_image.top
        height: parent.height - bottom_image.height - top_image.height
        fillMode: Image.TileVertically
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_m.png"
        visible: parent.height > sourceSize.height + bottom_image.height
    }

    Q_ThemeImage {
        id: top_image
        anchors.bottom: middle_repeat.top
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePath+"_t.png"
        visible: parent.height > sourceSize.height + bottom_image.height
    }
}

