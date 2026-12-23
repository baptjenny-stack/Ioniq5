import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../"

Q_ThemeImage {
    id: loadingImg

    property int index: 0
    property var sourceImg: defineModel.ic_loading
    NumberAnimation on index{
        id: loadingAni
        running: loadingImg.visible
        loops: Animation.Infinite
        duration : sourceImg.length * 33
        easing.type: Easing.Linear
        from: 0
        to: sourceImg.length - 1
    }
    themeSource: sourceImg[index]

    onVisibleChanged: {
        if(loadingImg.visible) loadingAni.start()
        else loadingAni.stop()
    }
}
