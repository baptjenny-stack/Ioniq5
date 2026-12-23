import QtQuick 2.3
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    isEnable: !AppHomeModel.sysPopupShowing
    property bool isNaviLoaded: AppHomeModel.isNaviBootCompleted

    Rectangle {
        anchors.fill: root
        color: ConstantModel.GENERAL_COLOR_BLACK
    }

    Item {
        id: contentArea
        anchors.fill: parent

        Q_ThemeImage {
            id: loadingImage
            width: 117
            height: 117
            visible: true
            anchors.centerIn: parent
            property int index: 0
            NumberAnimation on index{
                running: loadingImage.visible
                loops: Animation.Infinite
                duration : defineModel.img_loading.length * 100
                easing.type: Easing.Linear
                from: 0
                to: defineModel.img_loading.length - 1
            }
            themeSource: defineModel.img_loading[index]
        }
    }

    Component.onCompleted: {
        console.log("[3] log4dev: onCompleted")
        aliveScreenTimer.restart()
    }

    Timer {
        id: aliveScreenTimer
        interval: 10000
        repeat: false
        running: false
        onTriggered: {
            console.log("[3] log4dev: aliveScreenTimer")
//            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MAIN_LIST_ITEMCLICKED, AppHomeModel.naviWidget[0].itemID)
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
            AppHomeModel.isNaviBootCompleted = true
        }
    }

    Timer {
        id: outNaviLoading
        interval: 200
        repeat: false
        running: false
        onTriggered: {
            console.log("[3] Request show Navi Map")
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MAIN_LIST_ITEMCLICKED, AppHomeModel.naviWidget[0].itemID)
        }
    }

    onIsNaviLoadedChanged:
    {
        console.log("[3] Change status of Navi Map")
        aliveScreenTimer.stop()
        if(isNaviLoaded)
        {
            outNaviLoading.start()
        }
        else
        {
            console.log("[3] Cannot load Navi")
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_BACK_TO_PREV_SCREEN)
        }
    }
}
