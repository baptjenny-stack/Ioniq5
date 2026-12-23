import QtQuick 2.2

Item{
    id: root
    property string imagePattern: "ev/ev_etc_eco_driving_graph"
    width: bot_image.width

    Q_ThemeImage{
        id: bot_image
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern,"_b")
    }

    Q_ThemeImage{
        id: middle_image
        anchors.left: parent.left
        anchors.bottom: bot_image.top
        width: sourceSize.width
        height: root.height - bot_image.height - top_image.height
        themeSource: getImageFullPath(imagePattern, "_m")
    }

    Q_ThemeImage {
        id: top_image
        anchors.left: parent.left
        anchors.top: parent.top
        width: sourceSize.width
        height: sourceSize.height
        themeSource: getImageFullPath(imagePattern, "_t")
    }

    function getImageFullPath(briefURL, position){
        var imgPath = ConstantModel.IMAGE_PROVIDER + briefURL + position + ".png"
        return imgPath
    }
}
