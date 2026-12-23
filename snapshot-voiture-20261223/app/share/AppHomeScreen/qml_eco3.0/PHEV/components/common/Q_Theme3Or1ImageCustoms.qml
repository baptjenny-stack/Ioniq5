import QtQuick 2.2

Item{
    id: root
    property string imagePattern: "ev/ev_charging_bar_b"
    property string soureceSingleImage: ""
    property bool hideLeft: false
    property bool hideRight: false
    width:3
    height: use3image ? left_image.height : single_image.height
    property bool use3image: false
    property int widthMin: hideLeft && hideRight ? 0 :
                           hideLeft ? right_image.width :
                           hideRight ? left_image.width :
                           left_image.width + right_image.width
    property bool isVisibleMidImages : width <= widthMin ? true : false

    Q_ThemeImage{
        id: left_image
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern,"_l")
        visible: !hideLeft && use3image
    }

    Q_ThemeImage{
        id: middle_image
        anchors.left: left_image.right
        width: root.width - left_image.width - right_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: (!hideLeft && !hideRight) && use3image && !isVisibleMidImages
    }

    Q_ThemeImage{
        id: middle_image_left
        anchors.right: right_image.left
        width:root.width - right_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: hideLeft && use3image && !isVisibleMidImages
    }

    Q_ThemeImage{
        id: middle_image_right
        anchors.left: left_image.right
        width: root.width - left_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: hideRight && use3image && !isVisibleMidImages
    }

    Q_ThemeImage {
        id: right_image
        anchors.right: isVisibleMidImages ? left_image.left : parent.right
        anchors.rightMargin: isVisibleMidImages ? -widthMin : 0
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_r")
        visible: !hideRight && use3image
    }

    Q_ThemeImage {
        id: single_image
        visible: !use3image
        anchors.left: parent.left
        width: root.width
        height: sourceSize.height
        themeSource: soureceSingleImage
    }

    function getImageFullPath(briefURL, position){
        var imgPath = ConstantModel.IMAGE_PROVIDER + briefURL + position + ".png"
        return imgPath
    }
}
