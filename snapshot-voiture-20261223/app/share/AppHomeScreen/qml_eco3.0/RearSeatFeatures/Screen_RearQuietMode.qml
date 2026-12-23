import QtQuick 2.3
import QtGraphicalEffects 1.0
import QtQuick.Controls 1.2

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root1
    anchors.leftMargin: (AppHomeModel.usingRHD) ? (640): (0)
    y : 0
    width: AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT

    property bool isFullMode: AppHomeModel.isWideScr && AppHomeModel.isFullMode

    Component.onCompleted: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + TranslationsModel.STR_HOME_QUIET_MODE, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,    label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true, isEnabled: true}]})
        right_left_animation.startAnimation()
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    QMenuBarSubmenu{
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_HOME_QUIET_MODE
        editVisible: false
        menuIconSource: defineModel.re_ic_title_quietmode
    }

    QMainScreenAnimation {
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }

    Item {
        id: contentArea
        anchors.fill: parent
        opacity: 1
//        Item {
//            id: headerMenu
//            y: ConstantModel.MENU_BAR_Y
//            width: parent.width
//            height: ConstantModel.MENU_BAR_HEIGHT
//        }
//        Item {
//            width: (isFullMode ? 915 : 595)
//            height: 486
//            x: 36
//            y: 207
//            QRearComponent {
//                isVisbleQuietMode: true
//                title: "STR_HOME_QUIET_MODE"
//                sourceImg: defineModel.re_ic_quiet_mode
//                qdescription: ""
//            }
//        }

        Item { //Button "Talk now"
            id: btnBottomArea
            width: 1280 //parent.width
            height: 108
            anchors.bottom: parent.bottom

            QEnlargedHorizontalButton {
                id: addBtn
                x: 330 //parent.width / 2 - btnWidth / 2
                y: (parent.height - btnHeight) / 2
                width: 620
                height: 78
                btnWidth: 620
                btnHeight: 78
                labelFont: "HKMC_FONT_R"
                icons: ["", "", ""]
                leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
                middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
                rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
                label: TranslationsModel.STR_HOME_QUIET_MODE
                txtColor: HomeThemeHelper.normalTextColor
                labelSize: ConstantModel.FONT_SIZE_39

                mouseWidthLeftMultiple: 1.1
                mouseWidthRightMultiple: 1.1
                mouseHeightTopMultiple: 1.5
                mouseHeightBottomMultiple: 1.5

                isBeepSound: false //Use other Beep like below EVT_HOME_SOUND_BEEP_QUITEMODE_PLAY

                onButtonClicked: {
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_QUITEMODE_PLAY)
                    AppHomeEngine.onClickQuietMode()
                }

                Q_ThemeImage {
                    id: quite_status
                    themeSource: AppRearSeatModel.isQuietMode ? defineModel.rear_ic_beep_on : defineModel.rear_ic_beep_off
                    anchors.verticalCenter: addBtn.verticalCenter
                    width: sourceSize.width
                    height: sourceSize.height
                    anchors.left: parent.left
                    anchors.leftMargin: 36
                }
            }
        }

        Q_ThemeImage {
            id: quite_mode_img
            themeSource: defineModel.re_ic_quiet
            width: sourceSize.width
            height: sourceSize.height
//            anchors.horizontalCenter: addBtn.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 231
            anchors.left: parent.left
            anchors.leftMargin: 523
//            anchors.verticalCenter: btnBottomArea.verticalCenter
        }

        QText { //Description
            id: idText

            anchors.left: btnBottomArea.left
            anchors.leftMargin: 75
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: idText.lineCount == 3 ? 536 : 533

            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 39
            color: HomeThemeHelper.normalTextColor
            text: TranslationsModel.STR_RSF_QUIET_MODE_CONTENT
            wrapMode: Text.WordWrap
            width: /*isFullMode ? */1130// : 1130
//            x: isFullMode ? 1002 : 682
            lineHeightMode: Text.FixedHeight
            lineHeight: 45
        }

        Q_ThemeImage{
            id: re_quietmode_img
            themeSource: defineModel.re_img_quietmode
            width: sourceSize.width
            height: sourceSize.height
            x: 1280
            y: 180
        }
        Q_ThemeImage {
            id: tabLine
            z: re_quietmode_img.z+1
            themeSource: defineModel.co_bg_list_tabline
            anchors {
                bottom: parent.bottom
                topMargin: 0
                left: parent.left; leftMargin: 1280
            }
        }
    }
}
