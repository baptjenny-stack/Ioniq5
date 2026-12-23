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
    width: AppHomeModel.isWideScr && AppHomeModel.isFullMode ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT

    property bool isFullMode: AppHomeModel.isWideScr && AppHomeModel.isFullMode
    property bool isType1: AppRearSeatModel.isType1
    property bool isTalkNow: AppRearSeatModel.isTalkNow
    property int _value: AppRearSeatModel.volumValue
    property bool isDisableButton: (AppRearSeatModel.statusVoice | AppRearSeatModel.hasCallRSF) && AppRearSeatModel.isTalkNow
    property bool enableTouch: AppRearSeatModel.flagChangeStatusButton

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
        title: TranslationsModel.STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK
        editVisible: false
        menuIconSource: defineModel.re_ic_title_reartalk
    }

    Component.onCompleted: {
        console.log("[3] AppHomeModel.buyerType" +  AppHomeModel.buyerType)
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + TranslationsModel.STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK, isItemSelect: false, isEnabled: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,    label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true, isEnabled: true}]})
        right_left_animation.startAnimation()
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

        Item {
            id: headerMenu
            y: ConstantModel.MENU_BAR_Y
            width: parent.width
            height: ConstantModel.MENU_BAR_HEIGHT
        }

        Q_ThemeImage {
            id: idIconTalk
            y: 231
            anchors.horizontalCenter: parent.horizontalCenter
            width: 234
            height: 234
            themeSource: defineModel.rear_ic_message
            visible: !isType1
            Q_ThemeImage {
                id: _idBubble
                x: 18
                y: 33
                themeSource: defineModel.bubble01_sq_13
                visible: !isType1 && isTalkNow
            }
            QHMI_Guide_Animation {
                x: 18
                y: 33
                visible: !isTalkNow && !isType1
            }
//            AnimatedImage {
//                anchors.centerIn:_idBubble
//                width: 117
//                height: 78
//                source: AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? "/app/share/images/hmc/rear/bubble02_sq_ani.gif" : "/app/share/images/kmc/rear/bubble02_sq_ani.gif"
//                paused: isTalkNow
//                visible: !isType1 && !isTalkNow
//            }
        }

        Q_ThemeImage { //Icon voice
            x: isFullMode ? 358 : 96
            y: 443
            width: 90
            height: 86
            themeSource: AppRearSeatModel.isMute ? "image://AppHomeScreen/phone/bt_ic_mic_mute_n.png" : defineModel.re_ic_voice
            visible: isType1
        }

        Q_STSliderBar {
            id: displayHeight
            x: isFullMode ? 479 : 217
            y: 378 //452 - 74
            width: 966
            height: 143 //69 + 74
            value: AppRearSeatModel.volumValue
            maximumValue: 20
            minimumValue: 1
            isNegative: false
            imgBg: defineModel.re_etc_progress_bg
            imgBar: defineModel.re_etc_progress_bar
            allowVisibleZero1: false
            visible: isType1
            onUpdateValue: {
                AppRearSeatModel.volumValue = value
                _value = value
            }
            onRequestReleased: {
                console.log("[3][Rear Seat Features] onRequestReleased: " + _value)
                AppHomeEngine.onUpdateVolumeData(_value)
            }
        }

        QText { //Notification
            id: idText
            anchors.verticalCenter: isType1 ? headerMenu.bottom : idIconTalk.bottom
            anchors.verticalCenterOffset: isType1 ? (isFullMode ? 103 : 126) : 72
            font.pixelSize: ConstantModel.FONT_SIZE_39
            color: HomeThemeHelper.normalTextColor
            text: TranslationsModel.STR_RSF_DRIVER_TALK_TYPE1_DESC1
            wrapMode: Text.Wrap
            width: isFullMode ? 1848 : 1130
            x: isFullMode ? 36 : 75
            horizontalAlignment: Text.AlignHCenter
            lineHeightMode: Text.FixedHeight
            lineHeight: 45
        }

        Item { //Button "Talk now"
            id: btnBottomArea
            width: parent.width
            height: 108
            anchors.bottom: parent.bottom

            QEnlargedHorizontalButton {
                id: addBtn
                x: parent.width / 2 - btnWidth / 2
                y: (parent.height - btnHeight) / 2
                btnWidth: isFullMode ? 934 : 620
                btnHeight: 78
                labelFont: "HKMC_FONT_R"
                icons: ["", "", ""]
                leftImages: isDisableButton ? [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_n] : [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
                middleImages: isDisableButton ? [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_n] : [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
                rightImages: isDisableButton ? [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_n] : [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
                label: isTalkNow ? TranslationsModel.STR_RSF_TALK_NOW : TranslationsModel.STR_RSF_DRIVER_TALK_TYPE_END
                txtColor: isDisableButton ? HomeThemeHelper.disableTextColor : HomeThemeHelper.normalTextColor
                labelSize: ConstantModel.FONT_SIZE_39
                isBeepSound: false
                mouseEnable: (enableTouch || isDisableButton) && ((!AppRearSeatModel.audioDriverTalkEnable && label === TranslationsModel.STR_RSF_TALK_NOW) || (AppRearSeatModel.audioDriverTalkEnable && label === TranslationsModel.STR_RSF_DRIVER_TALK_TYPE_END))

                mouseWidthLeftMultiple: 1.1
                mouseWidthRightMultiple: 1.1
                mouseHeightTopMultiple: 1.5
                mouseHeightBottomMultiple: 1.5

                onButtonClicked: {
                    if(!isDisableButton && enableTouch){
                        AppRearSeatModel.onClickTalkNow()
                    }
                }
            }
        }
    }

    onIsTalkNowChanged: {
        if (addBtn.btnPressed)
        {
            console.log("onIsTalkNowChanged while pressing button.")
            addBtn.cancelPress();
        }
    }
}
