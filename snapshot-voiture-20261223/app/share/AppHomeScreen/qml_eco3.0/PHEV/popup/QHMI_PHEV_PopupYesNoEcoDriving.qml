import QtQuick          2.0
import HMIEVENTS        1.0
import APPENUMS             1.0
import "../components"
import "../components/common"
import "../components/common/ev"

QRootScreen{
    id: root
    y: 90
    width: (((AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr)) && !AppHomeModel.isShowingSSOSD)? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: ConstantModel.SCREEN_HEIGHT //20170617001_Add Begin: hide status bar when popup is showing
    opacity: AppHomeModel.sysPopupShowing ? 0 : 1
    MouseArea{
        anchors.fill: parent
    }
    Rectangle{
        width: AppHomeModel.isShowingSSOSD ? ConstantModel.SCREEN_WIDE_WIDTH : parent.width
        height: parent.height
        color: ConstantModel.GENERAL_COLOR_BLACK
        opacity: 0.7
    }

    property int indexHandle: 0

    QPopupAnimationItem{
        id: rec_parent
        //color: "transparent"
        anchors.centerIn: parent
        width: 1260
        height: 342 - 45
        Rectangle{
            id: rect
            width: parent.width
            color: "transparent"
            Q_ThemeImage{
                id: top_image
                width: sourceSize.width
                height: sourceSize.height
                themeSource: defineModel.co_bg_popup_max_t
            }

            Q_ThemeImage{
                id: mid_image
                fillMode: Image.TileVertically
                verticalAlignment: Image.AlignTop
                anchors.top: top_image.bottom
                width: sourceSize.width
                height: rec_parent.height - top_image.height - bot_image.height
                themeSource: defineModel.co_bg_popup_max_m
            }

            Q_ThemeImage {
                id: bot_image
                anchors.top: mid_image.bottom
                width: sourceSize.width
                height: sourceSize.height
                themeSource: defineModel.co_bg_popup_max_b
            }

        }
        Q_ThemeImage{
            anchors.horizontalCenter: rec_parent.horizontalCenter
            y: 27
            themeSource: defineModel.co_ic_question

        }
        QText{
            id: textInfo
            horizontalAlignment: Text.Center
            anchors.centerIn: parent
            font.pixelSize: 39
            color: defineModel.TextColorNormal
            wrapMode: Text.WordWrap
            width: 410 +409 + 69
            verticalAlignment: Text.AlignVCenter
            text:
            {
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_DELETE_HISTORY)
                {
                    if(AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_PHEV)
                    {
                        return TranslationsModel.STR_PHEV_DELETE_SELECTED_ITEM
                    }
                    return TranslationsModel.STR_EV_DELETE_LIST_Q
                }else if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_FUEL_ECONOMY_RESET_GRAPH)
                {
                    if(AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_PHEV)
                    {
                        return TranslationsModel.STR_PHEV_RESET_GRAPH
                    }else if(AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_HEV)
                    {
                        return TranslationsModel.STR_HEV_RESET_GRAPH
                    }
                    return ""
                }

            }
        }
        Item{
            //color: "#4e4e4e"
            width: (1260 - 12 - 12 - 12)/2
            height: 78
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.bottom: rec_parent.bottom
            anchors.bottomMargin: 12
            QEvButtonBox {
                id: buttonYes
                width: parent.width
                height: parent.height
                labelSize: 36
                //                    labelColor: ConstantModel.GENERAL_COLOR_BRIGHT_GREY
                label: TranslationsModel.STR_HOME_YES
                imagePattern: "general/co_btn_bottom"
                onReleased: {
                    root.indexHandle = 1
                    rec_parent.startCloseAnimation()
                }
            }
        }
        Item{
            //color: "#4e4e4e"
            width: (1260 - 12 - 12 - 12)/2
            height: 78
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.bottom: rec_parent.bottom
            anchors.bottomMargin: 12
            QEvButtonBox{
                id: buttonNo
                btnWidth : parent.width
                btnHeight: parent.height
                labelSize: 36
                label: TranslationsModel.STR_HOME_NO
                imagePattern: "general/co_btn_bottom"
                onReleased: {
                    root.indexHandle = 2
                    rec_parent.startCloseAnimation()
                }

            }
        }

        onClosePopupFinish:
        {
            if(1 == root.indexHandle)
            {
                if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_SETTING_DELETE_HISTORY)
                {
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_RESET_DRIVING_HISTORY;
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_HIDEYESNOECODRIVING)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                    AppPHEVModel.isDeleteHistory = 1
                }else if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_FUEL_ECONOMY_RESET_GRAPH)
                {
                    AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_FUEL_ECONOMY_RESET_GRAPH
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_HIDEYESNOECODRIVING)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
                }
            }else if(2 == root.indexHandle)
            {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_HIDEYESNOECODRIVING)
            }
        }
    }

    Timer {
        id: timer
        interval: 20
        running: false
        onTriggered: {
            rec_parent.startOpenAnimation()
        }
    }

    Component.onCompleted:
    {
        timer.start()
    }
}

