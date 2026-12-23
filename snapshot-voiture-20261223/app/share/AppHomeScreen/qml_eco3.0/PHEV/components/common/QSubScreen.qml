import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

QRootScreen{
    id: root
    focus: isOnTop
    y: ConstantModel.MENU_BAR_Y
    width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?ConstantModel.SCREEN_FULL_WIDTH:ConstantModel.SCREEN_NORMAL_WIDTH
    height: ConstantModel.CONTENT_WITH_MENUBAR_AREA_HEIGHT

    property bool isWideScreen: AppHomeModel.isFullMode
    property alias screenTitle: headerMenu.title
    property alias screenIco: headerMenu.menuIconSource


    /******************************************  FUNCTION ****************************************/


    /******************************************  UI **********************************************/
    Rectangle{
        anchors.fill: parent
        color: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? ConstantModel.GENERAL_COLOR_BLACK : ConstantModel.GENERAL_COLOR_BLACK_HMC
    }

    QMenuBarSubmenu{
        id: headerMenu
        title: TranslationsModel.STR_SCHEDULING_MAIN_TITLE
        menuIconSource: defineModel.ico_title_setting
    }
}

