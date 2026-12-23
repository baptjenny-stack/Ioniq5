import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: root

    /************ Properties  ************/
    x:              0
    width:          DEVICE_WIDTH
    height:         ConstantModel.MENU_BAR_HEIGHT

    property alias title: titleID.text
    property string menuIconSource: Define.home_ic_settings

    /************ UI ************/
    Q_ThemeImage{
        id: imgBgr
        width: parent.width
        height: ConstantModel.MENU_BAR_HEIGHT
        fillMode: Image.TileHorizontally
        themeSource: defineModel.bg_title
    }

    Q_ThemeImage{
        id: titleIcon
        width: ConstantModel.TITLE_ICON_WIDTH
        height: ConstantModel.TITLE_ICON_HEIGHT
        anchors.left: parent.left; anchors.leftMargin: 33
        anchors.verticalCenter: parent.verticalCenter
        themeSource: menuIconSource
    }

    QText{
        id: titleID
        anchors.left: titleIcon.right; anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        font.family: "HKMC_FONT_B"
        font.pixelSize: 42
    }
}

