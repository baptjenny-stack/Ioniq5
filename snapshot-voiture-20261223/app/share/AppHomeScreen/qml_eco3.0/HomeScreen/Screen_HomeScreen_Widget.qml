import QtQuick 2.3
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    property bool _isWideScr: AppHomeModel.isWideScr
    isEnable: !AppHomeModel.sysPopupShowing

    Item {
        id: naviWidget
        width: 618
        height: 603
        x: 12
        y: 102
        Q_ThemeImage {
            id: bg
            themeSource: defineModel.home_bg_map
        }
        QText{
            id: textNaviNotSupport
            visible: AppHomeModel.naviWidget[0].sourceInput === "" ? true : false
            font.pixelSize: 39
            text: TranslationsModel.STR_HOME_WIDGET_NAVI_NOT_SUPPORT
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            color: HomeThemeHelper.normalTextColor
        }
        QWidgetItem {
            id: widgetDelegate
            property bool atPressState: false
            isVisibleBG: false
            showLoading: !textNaviNotSupport.visible
            iconBtn: (naviWidget.pressed && naviWidget.containsMouse && (naviWidget.index === index)) ? defineModel.widget_bg_widget_p : ""
            sourceComponent: AppHomeModel.naviWidget[0].sourceInput
            isWidgetLoaded: AppHomeModel.isNaviBootCompleted
            isNaviWidget: true
            width: naviWidget.width - 4
            height: naviWidget.height - 4
            parent: naviWidget
            anchors.centerIn: parent
            pluginOpacity: (AppHomeModel.visibleOSDCall && callOSD.showCallOSD()) ? 0 : 1
            naviWidgetPress: gridAreaNavi.pressed && gridAreaNavi.containsMouse && widgetDelegate.atPressState
            MouseArea {
                id: gridAreaNavi
                anchors.fill: parent
                hoverEnabled: true
                preventStealing : false
                propagateComposedEvents: true
                onPressed: {
                    widgetDelegate.atPressState = true
                }

                onPositionChanged: {
                    if(!containsMouse && widgetDelegate.atPressState)
                    {
                        widgetDelegate.atPressState = false
                    }
                }

                onReleased: {
                    if(widgetDelegate.atPressState && AppHomeModel.naviWidget[0].sourceInput !== "")
                    {
                        if(AppHomeModel.page2Count() > 0){
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MAIN_LIST_ITEMCLICKED, AppHomeModel.naviWidget[0].itemID)
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        }
                        widgetDelegate.atPressState = false
                    }
                }
            }
        }
    }

    QWidgetItem {
        id: secondWidget
        property bool atPressState: true
        iconBtn: (gridAreaWidgets.pressed && gridAreaWidgets.containsMouse && secondWidget.atPressState) ? defineModel.widget_bg_widget_p                                                                                             : ""
        isPressState: gridAreaWidgets.pressed && gridAreaWidgets.containsMouse && secondWidget.atPressState && AppHomeModel.listWidget[0].label === "MediaPlugin"
        sourceComponent: AppHomeModel.listWidget[0].sourceInput
        width: 627
        height: 405
        x: 642
        y: 102
        pluginOpacity: (AppHomeModel.visibleOSDCall && callWidget.showCallOSD() && callWidgetAtSecondWidget() === 0) ? 0 : 1
        MouseArea {
            id: gridAreaWidgets
            anchors.fill: parent
            hoverEnabled: true
            preventStealing : false
            propagateComposedEvents: AppHomeModel.listWidget[0].label === "DriverTalkPlugin" ||
                                                                      "TorquePlugin" ||
                                                                      "TurboPlugin" ||
                                                                      "PowerPlugin" ||
                                                                      "GForcePlugin" ? false : true
            onPressed: {
                timerLongPress2.start()
                secondWidget.atPressState = true
                AppHomeModel.homePage0CurrentIdx = 0
            }
//            onPressAndHold: {
//                if(secondWidget.atPressState) {
//                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                }
//            }

            onCanceled: {
                timerLongPress2.stop()
            }

            onExited: {
                timerLongPress2.stop()
            }

            function onLongPress(){
                if(secondWidget.atPressState) {
                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                timerLongPress2.stop()
            }

            Timer {
                id: timerLongPress2
                interval: 650
                running: false
                repeat: false
                onTriggered: {
                    gridAreaWidgets.onLongPress()
                }
            }
            onReleased: {
                timerLongPress2.stop()
                if(secondWidget.atPressState) {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MAIN_LIST_ITEMCLICKED, AppHomeModel.listWidget[0].itemID)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                secondWidget.atPressState = false
            }
            onPositionChanged: {
                if(!containsMouse && secondWidget.atPressState) {
                    secondWidget.atPressState = false
                }
            }
        }
    }

    QWidgetItem {
        id: thirdWidget
        property bool atPressState: true
        iconBtn: (mouseArea2.pressed && mouseArea2.containsMouse && thirdWidget.atPressState) ? defineModel.widget_bg_widget_p                                                                                             : ""
        isPressState: mouseArea2.pressed && mouseArea2.containsMouse && thirdWidget.atPressState && AppHomeModel.listWidget[1].label  === "MediaPlugin"
        sourceComponent: AppHomeModel.listWidget[1].sourceInput
        x: 1281
        y: 102
        pluginOpacity: (AppHomeModel.visibleOSDCall && callWidget.showCallOSD() && callWidgetAtSecondWidget() !== 0) ? 0 : 1
        visible: AppHomeModel.isWideScr
        MouseArea {
            id: mouseArea2
            anchors.fill: parent
            hoverEnabled: true
            preventStealing : false
            propagateComposedEvents: AppHomeModel.listWidget[1].label  === "DriverTalkPlugin" ||
                                                                      "TorquePlugin" ||
                                                                      "TurboPlugin" ||
                                                                      "PowerPlugin" ||
                                                                      "GForcePlugin" ? false : true
            onPressed: {
                timerLongPress1.start()
                thirdWidget.atPressState = true
                AppHomeModel.homePage0CurrentIdx = 1
            }
//            onPressAndHold: {
//                if(thirdWidget.atPressState) {
//                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
//                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
//                }
//            }
            onCanceled: {
                timerLongPress1.stop()
            }

            onExited: {
                timerLongPress1.stop()
            }

            function onLongPress(){
                if(thirdWidget.atPressState) {
                    QML_Handler.qmlChangeTopMsg(HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                timerLongPress1.stop()
            }

            Timer {
                id: timerLongPress1
                interval: 650
                running: false
                repeat: false
                onTriggered: {
                    mouseArea2.onLongPress()
                }
            }
            onReleased: {
                timerLongPress1.stop()
                if(thirdWidget.atPressState) {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_MAIN_LIST_ITEMCLICKED, AppHomeModel.listWidget[1].itemID)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                }
                thirdWidget.atPressState = false
            }
            onPositionChanged: {
                if(!containsMouse && thirdWidget.atPressState) {
                    thirdWidget.atPressState = false
                }
            }
        }
    }

    Item {
        id: callWidget
        width: 597
        height: 375
        x: _isWideScr? (callWidgetAtSecondWidget() === 0? secondWidget.x : thirdWidget.x)
                     : secondWidget.x
        y: _isWideScr? (callWidgetAtSecondWidget() === 0? secondWidget.y : thirdWidget.y)
                     : secondWidget.y
        visible: (AppHomeModel.visibleOSDCall && callWidget.showCallOSD())? true : false
//        opacity: (AppHomeModel.visibleOSDCall && callWidget.showCallOSD())?  1 : 0
        z: callWidget.visible ? 100 : -1

        Loader {
            anchors.fill: parent
            sourceComponent: CallPlugin
        }
        function showCallOSD(){
            for(var i = 0; i < AppHomeModel.listWidget.length; i++)
            {
                if((AppHomeModel.listWidget[i].label === "BTAudioPlugin")
                        || (AppHomeModel.listWidget[i].label === "MediaPlugin")
                        || (AppHomeModel.listWidget[i].label === "DMBPlugin")
                        || (AppHomeModel.listWidget[i].label === "RadioPlugin")
                        || (AppHomeModel.listWidget[i].label === "SXMRadioPlugin")
                        || (AppHomeModel.listWidget[i].label === "AVOffPlugin")
                        || (AppHomeModel.listWidget[i].label === "VoiceMemoPlugin"))
                {
                    return true
                }
            }
            return false
        }
    }

    function callWidgetAtSecondWidget()
    {
        var pos = 0
        for(var i = 0; i < AppHomeModel.listWidget.length; i++)
        {
            if((AppHomeModel.listWidget[i].label === "BTAudioPlugin")
                    || (AppHomeModel.listWidget[i].label === "MediaPlugin")
                    || (AppHomeModel.listWidget[i].label === "DMBPlugin")
                    || (AppHomeModel.listWidget[i].label === "RadioPlugin")
                    || (AppHomeModel.listWidget[i].label === "SXMRadioPlugin")
                    || (AppHomeModel.listWidget[i].label === "AVOffPlugin")
                    || (AppHomeModel.listWidget[i].label === "VoiceMemoPlugin"))
            {
                console.log("[3] ++++++++++++++++++" + i)
                pos = i
            }
        }
        return pos
    }

    Connections {
        target: AppHomeModel
        onWidgetAVChanged : {
            callWidget.x = _isWideScr? (callWidgetAtSecondWidget() === 0? secondWidget.x : thirdWidget.x)
                                     : secondWidget.x
        }
        onListWidgetChanged:{
            if(!forUpdate)
                return
            callWidget.x = _isWideScr? (callWidgetAtSecondWidget() === 0? secondWidget.x : thirdWidget.x)
                                     : secondWidget.x
        }
    }

    Component.onCompleted: {
        console.log("[3] Completed load Widget.")
    }
}

