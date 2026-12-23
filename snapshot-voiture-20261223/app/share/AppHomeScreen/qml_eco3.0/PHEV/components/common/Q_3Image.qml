import QtQuick 2.2

Item{
    id: root
    property string imagePattern: "ev/ev_charging_bar_b"
    property bool hideLeft: false
    property bool hideRight: false
    width:3
    height: left_image.height

    Q_ThemeImage{
        id: left_image
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern,"_l")
        visible: !hideLeft
    }

    Q_ThemeImage{
        id: middle_image
        anchors.left: left_image.right
        width: root.width - left_image.width - right_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: (!hideLeft && !hideRight)
    }

    Q_ThemeImage{
        id: middle_image_left
        anchors.right: right_image.left
        width:root.width - right_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: hideLeft
    }

    Q_ThemeImage{
        id: middle_image_right
        anchors.left: left_image.right
        width: root.width - left_image.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_m")
        visible: hideRight
    }

    Q_ThemeImage {
        id: right_image
        anchors.right: parent.right
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_r")
        visible: !hideRight
    }

    function getImageFullPath(briefURL, position){
        var imgPath = ConstantModel.IMAGE_PROVIDER + briefURL + position + ".png"
        return imgPath
    }
}
