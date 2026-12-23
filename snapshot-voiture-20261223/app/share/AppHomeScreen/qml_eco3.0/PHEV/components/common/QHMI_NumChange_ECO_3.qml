

import QtQuick 2.0
import APPENUMS 1.0
import "./ev"

Item {
    id: itemParent

    height:numChangeType ? 212 : 291
    width: 159
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property alias value: value_setting.text
    property alias valueColor: value_setting.color
    property alias unit: unit_setting.text
    property alias unitColor: unit_setting.color
    property bool componentEnable: true
    property bool isLarge: false
    property bool numFocus: false
    property bool editMode: false
    property bool numChangeType: false    // false : big | true: small
    property alias btnUpVisible: buttonUp.visible
    property alias btnDownVisible: buttonDown.visible
    property alias btnUpEnable: buttonUp.enabled
    property alias btnDownEnable: buttonDown.enabled
    property bool isAmPmNumChange: false
    property alias _buttonUp: buttonUp
    property alias _buttonDown: buttonDown
    property string _buttonMid: ""
    property alias _buttonMidProperty: btnMid
    property var  icon_arrow_up: [defineModel.ev_ic_set_arrow_up_n,defineModel.ev_ic_set_arrow_up_n,"",defineModel.ev_ic_set_arrow_up_d]
    property var  icon_arrow_down: [defineModel.ev_ic_set_arrow_down_n,defineModel.ev_ic_set_arrow_down_n,"",defineModel.ev_ic_set_arrow_down_d]

    signal buttonUpClicked()
    signal buttonDnClicked()
    signal buttonUpPressedAndHold()
    signal buttonDnPressedAndHold()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonReleased()

    property int _NORMAL: 0
    property int _PRESSED: 1
    property int _FOCUSED: 2
    property int _DISABLE: 3


    function setChildEnableState(_state){
        buttonUp.enabled = _state
        buttonDown.enabled = _state
    }

    QButton{
        id: buttonUp
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height:numChangeType ? 60 : 75
        havePressAndHold: true
        onEnabledChanged: {
            if(!buttonUp.enabled) {
                buttonUp.mousePresseLong = false
                buttonUp.mousePressed = false
                timerUp.stop()
            }
        }
        onCanceled: {
            console.log("onCanceled")
            timerUp.stop()
        }
        onReleased: {
             if (buttonUp.enabled) buttonUpClicked()
            timerUp.stop()
        }
        onPressAndHold: {
            if (!isAmPmNumChange && !timerUp.running) timerUp.start()
        }



        Timer {
            id: timerUp
            interval: 100; running: false; repeat: true
            onTriggered: {
                if (buttonUp.enabled && (buttonUp.mousePressed || buttonUp.mousePresseLong) ) {
                    buttonUpClicked()
                }
            }
        }


        Q_ThemeImage {
            id: arrow_up
            themeSource: buttonUp.enabled ? (( buttonUp.mousePressed || buttonUp.mousePresseLong) ? icon_arrow_up[_PRESSED] : icon_arrow_up[_NORMAL])
                                                                                                                                                            : icon_arrow_up[_DISABLE]
            height: sourceSize.height
            width: sourceSize.width
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

   Item{
        id: btnMid
        width: 159
        height:numChangeType ? 78 : 105
        anchors.verticalCenter: parent.verticalCenter 
        Q_ThemeImage{
            id: bgr_id
            themeSource: _buttonMid
            height: sourceSize.height
            width: sourceSize.width
            anchors.top: parent.top
            anchors.bottom: parent.bottom
        }
        QText {
            id: value_setting
            width: 129
            font.pixelSize:numChangeType ?  42
                                         : unit_setting.text !== "" ? 42 : 48
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment:   Text.AlignHCenter
            color: HomeThemeHelper.firstTextPHEVColor
            opacity: btnMid.enabled ? 1 : 0.2
            font.family:numChangeType ?  "HKMC_FONT_B" : "HKMC_FONT_R"
            text: value
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset:numChangeType ? unit_setting.text !== "" ? 56 : 39
                                                        : unit_setting.text !== "" ? 69 : 53
            anchors.horizontalCenter: parent.horizontalCenter
        }

        QText {
            id: unit_setting
            width: 129
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment:Text.AlignHCenter
            color:  HomeThemeHelper.normalTextColor 
            opacity: btnMid.enabled ? 1 : 0.2
            font.family: "HKMC_FONT_R"
            text: unit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter:parent.top
            anchors.verticalCenterOffset:20
            font.pixelSize:27
        }
    }


    QButton{
        id: buttonDown
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: parent.width
        height:numChangeType ? 60 : 75
        havePressAndHold: true
        onEnabledChanged: {
            if(!buttonDown.enabled) {
                buttonDown.mousePresseLong = false
                buttonDown.mousePressed = false
                timerDown.stop()
            }
        }
        onPressed: if (buttonDown.enabled) itemParent.buttonPressed();
        onReleased: {
            if (buttonDown.enabled) buttonDnClicked()
            timerDown.stop()
        }

        onCanceled: {
            timerDown.stop()
        }
        onPressAndHold: {
            if (!isAmPmNumChange && !timerDown.running) timerDown.start()
        }

        Timer {
            id: timerDown
            interval: 100; running: false; repeat: true
            onTriggered: {
                if (buttonDown.enabled && (buttonDown.mousePressed || buttonDown.mousePresseLong) ) {
                    buttonDnClicked()
                }
            }
        }


        Q_ThemeImage {
            id: arrow_down
            themeSource: buttonDown.enabled ? (( buttonDown.mousePressed || buttonDown.mousePresseLong) ? icon_arrow_down[_PRESSED] : icon_arrow_down[_NORMAL])
                                                                                                                                                            : icon_arrow_down[_DISABLE]
            height: sourceSize.height
            width: sourceSize.width
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

}
