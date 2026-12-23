import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 351
    height: 348
    property int mode: appClimateModel.drModeDisp

    property var arrayListWind: [
        {isDisplayTop: false,   isDisplayMidden: true,      isDisplayBottom: false}, // 0x1
        {isDisplayTop: false,   isDisplayMidden: true,      isDisplayBottom: true},  // 0x2
        {isDisplayTop: false,   isDisplayMidden: false,     isDisplayBottom: true}, // 0x3
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: true},  // 0x4
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: false}, // 0x5
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: false}, // 0x6
        {isDisplayTop: true,    isDisplayMidden: true,      isDisplayBottom: false}, // 0x7
        {isDisplayTop: false,   isDisplayMidden: false,     isDisplayBottom: false}, // 0x8
        {isDisplayTop: true,    isDisplayMidden: true,      isDisplayBottom: true}, // 0x9
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: false}, // 0xA
        {isDisplayTop: true,    isDisplayMidden: true,      isDisplayBottom: false}, // 0xB
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: true}, // 0xC
        {isDisplayTop: true,    isDisplayMidden: true,      isDisplayBottom: true}, // 0xD
        {isDisplayTop: true,    isDisplayMidden: false,     isDisplayBottom: false}, // 0xE
    ]

    Q_ThemeImage {
        id:idTopBlower
        themeSource: defineModel.clm_bg_wind_t
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayTop
    }
    Q_ThemeImage {
        themeSource: defineModel.clm_bg_wind_m
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayMidden
    }
    Q_ThemeImage {
        themeSource: defineModel.clm_bg_wind_b
        visible: mode != 0 && mode != 15 && arrayListWind[mode - 1].isDisplayBottom
    }

}
