import QtQuick 2.0
import "../../../component/common"

Q_ThemeImage {
    id: loadingImg

    property bool animate: true // TRUE is the animation should be running
    property int index: 0
    NumberAnimation on index{
        running: loadingImg.visible
        loops: Animation.Infinite
        duration : defineModel.img_loading.length * 100
        easing.type: Easing.Linear
        from: 0
        to: defineModel.img_loading.length - 1
    }
    themeSource: defineModel.img_loading[index]

    onVisibleChanged: {
        if(loadingImg.visible) loadingAni.start()
        else loadingAni.stop()
    }
}
