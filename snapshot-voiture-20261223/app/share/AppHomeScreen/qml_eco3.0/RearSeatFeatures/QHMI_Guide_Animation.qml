import QtQuick 2.0
import "../component/common"

Q_ThemeImage {
    id: loadingImg
    width: sourceSize.width
    height: sourceSize.height


    property int index: 0
    NumberAnimation on index{
        running: loadingImg.visible
        loops: Animation.Infinite
        duration : defineModel.bubble01_sq.length * 100
        easing.type: Easing.Linear
        from: 0
        to: defineModel.bubble01_sq.length - 1
    }
    themeSource: defineModel.bubble01_sq[index]
}
