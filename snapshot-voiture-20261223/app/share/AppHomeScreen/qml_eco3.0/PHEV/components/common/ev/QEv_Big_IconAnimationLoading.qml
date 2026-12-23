import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../"

Q_ThemeImage {
    id: loadingImg    
    property int index: 0
    NumberAnimation on index{
        id: loadingAni
        running: loadingImg.visible
        loops: Animation.Infinite
        duration : defineModel.loading_s.length * 100
        easing.type: Easing.Linear
        from: 0
        to: defineModel.loading_s.length - 1
    }
    themeSource: defineModel.loading_s[index]
}
