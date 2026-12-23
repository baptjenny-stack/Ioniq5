import QtQuick 2.0
import "../../../component/common"


Item {
    id: root
    property string imagePattern: ""
    property string soureceSingleImage: ""
    height: use3image ? left_image.height : single_image.height
    property bool use3image: false
    property int widthMin: left_image.width + right_image.width
    property bool isVisibleMidImages : width <= widthMin ? true : false
    Q_ThemeImage{
        id: left_image
        visible: use3image
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePattern+"_l.png"
    }

    Q_ThemeImage{
        id: middle_repeat
        visible: use3image && !isVisibleMidImages
        anchors.left: left_image.right
        width: parent.width - left_image.width - right_image.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePattern+"_m.png"
    }

    Q_ThemeImage {
        id: right_image
        visible: use3image
        anchors.right: isVisibleMidImages ? left_image.left : parent.right
        anchors.rightMargin: isVisibleMidImages ? -widthMin : 0
        width: sourceSize.width
        height: sourceSize.height
        themeSource: ConstantModel.IMAGE_PROVIDER+imagePattern+"_r.png"
    }

    Q_ThemeImage {
        id: single_image
        visible: !use3image
        anchors.left: parent.left
        width: root.width
        height: sourceSize.height
        themeSource: soureceSingleImage
    }
}

