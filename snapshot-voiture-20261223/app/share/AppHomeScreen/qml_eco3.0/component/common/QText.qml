import QtQuick 2.0
import AppHome_Enum 1.0

Text {
    id: txt
    color: HomeThemeHelper.normalTextColor
    font.pixelSize: 39
    font.family: textBold ? "HKMC_FONT_B" : "HKMC_FONT_R"
    property bool  textBold: false
//    Component.onDestruction: {
//        txt.destroy()
//    }
}

