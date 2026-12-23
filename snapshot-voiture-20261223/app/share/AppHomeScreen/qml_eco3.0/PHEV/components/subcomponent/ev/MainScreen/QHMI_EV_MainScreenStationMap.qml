import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"

QEvButtonBox {
    id: root

    /************************************ PROPERTIES ************************************/
    btnWidth: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?939:619
    btnHeight: 324
    enabled: AppPHEVModel.naviExist

    /************************************ UI ************************************/
    Component{
        id: not_available
//        property alias visibleLoading: iconLoading.visible
        Item
        {
            width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?939:619
            height: 324
            QText
            {
                anchors
                {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
                fontSize: ConstantModel.FONT_SIZE_36
                horizontalAlignment: Text.AlignHCenter
                width: parent.width - 48
                text: TranslationsModel.STR_EV_NAVI_NOT_AVAILABLE
            }
        }
    }

    Loader {
        id : navi
        anchors.fill: parent
        z: -10
        //width: parent.width
        //height: parent.height
        sourceComponent: (AppPHEVModel.naviExist && typeof NaviWidgetComponent !== 'undefined') ? NaviWidgetComponent : undefined
        visible: AppPHEVModel.naviExist && AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN && AppHomeModel.isNaviBootCompleted
    }

    Loader {
        id : loadingLoader
        anchors.centerIn: parent
        sourceComponent: not_available
        visible: !navi.visible
    }

    onReleased: {
        console.log("[3]logNavi: " + AppPHEVModel.naviExist)
        if(AppPHEVModel.naviExist){
            //                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_DRIVING_RANGE)
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI)
        }
    }

    Connections
    {
        target: AppPHEVModel
        onCurLanguageChanged:
        {
            loadingLoader.sourceComponent = null
            loadingLoader.sourceComponent = not_available
        }
    }
}

