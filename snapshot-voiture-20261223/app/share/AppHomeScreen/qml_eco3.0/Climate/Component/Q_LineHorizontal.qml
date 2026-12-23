import QtQuick 2.0

import "../../component/common"


Q_Item {
    id: root
    property var  icons: [defineModel.co_bg_list_line_l, defineModel.co_bg_list_line_m, defineModel.co_bg_list_line_r]

    height: leftImage.height

    Q_ThemeImage {
        id: leftImage
        anchors {
            top: parent.top
            left: parent.left
        }
        themeSource: icons[0]
        width: root.width - (leftImage.sourceSize.width + rightImage.sourceSize.width) > 0 ? leftImage.sourceSize.width : root.width / 2
    }

    Q_ThemeImage {
        id: midleImage
        anchors {
            top: parent.top
            left: leftImage.right
            right: rightImage.left
        }
        width: root.width - (leftImage.width + rightImage.width)
        themeSource: icons[1]
        fillMode: Image.TileHorizontally
    }

    Q_ThemeImage {
        id: rightImage
        anchors {
            top: parent.top
            right: parent.right
        }
        themeSource: icons[2]
        width: root.width - (leftImage.sourceSize.width + rightImage.sourceSize.width) > 0 ? leftImage.sourceSize.width : root.width / 2
    }
}
