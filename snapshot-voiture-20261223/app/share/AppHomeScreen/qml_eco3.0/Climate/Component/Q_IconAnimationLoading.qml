import QtQuick 2.0
import "../../component/common"

Q_ThemeImage {
    id: loadingImg
    property int index: 0
     NumberAnimation on index{
         running: loadingImg.visible
         loops: Animation.Infinite
         duration : defineModel.loading_s.length * 100
         easing.type: Easing.Linear
         from: 0
         to: defineModel.loading_s.length - 1
     }
     themeSource: defineModel.loading_s[index]
}
