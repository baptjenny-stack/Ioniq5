import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: root

    /************ Properties  ************/
    x:              0
    width:          AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?ConstantModel.SCREEN_FULL_WIDTH:ConstantModel.SCREEN_NORMAL_WIDTH
    height:         ConstantModel.MENU_BAR_HEIGHT

    property alias title: titleID.text

    /************ UI ************/
    Q_ThemeImage{
        id: imgBgr
        width: parent.width
        height: ConstantModel.MENU_BAR_HEIGHT
        fillMode: Image.TileHorizontally
        themeSource: defineModel.bg_title
    }

    QText{
        id: titleID
        anchors.centerIn: parent
        font.family: "HKMC_FONT_B"
        font.pixelSize: 42
        color: HomeThemeHelper.firstTextPHEVColor
    }
}
