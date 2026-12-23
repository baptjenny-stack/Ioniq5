import QtQuick 2.3
import QtGraphicalEffects 1.0
import QtQuick.Controls 1.2

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QButtonStyle {
    anchors.fill: parent
    anchors.top: parent.top

    property bool isVisbleQuietMode: false
    property string title: ""
    property string sourceImg: ""
    property string qdescription: ""

    isvisbleQuietMode: isVisbleQuietMode
    btnDisable: title == "STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK" && (AppRearSeatModel.statusVoice | AppRearSeatModel.hasCallRSF)
    onButtonClicked: {
        if(isvisbleQuietMode) {
            AppHomeEngine.onClickQuietMode()
        }else if(title == "STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK" && !btnDisable) {
            AppHomeEngine.onClickDriverTalk()
        }else if(AppRearSeatModel.isSupportRCC && title == "STR_RSF_REAR_CLIMATE_CONTROL"){
            AppHomeEngine.onClickRearClimateControl()
        }
    }
    Item {
        width: parent.width
        height: 95
        anchors.top: parent.top
        Q_ThemeImage { //Button
            id: buttonLed
            x: 23
            y: 17
            themeSource: AppRearSeatModel.isQuietMode ? defineModel.re_led_on : defineModel.re_led_off
            visible: isVisbleQuietMode
        }

        QText {
            anchors.centerIn: parent
            font.pixelSize: ConstantModel.FONT_SIZE_39
            color: HomeThemeHelper.normalTextColor
            opacity: title == "STR_RSF_DRIVER_TALK_TYPE1_TITLE_DRIVER_TALK" && (AppRearSeatModel.statusVoice | AppRearSeatModel.hasCallRSF) ? 0.1 : 1
            text: TranslationsModel.getDefineLocalize(title) + AppHomeModel.textUpdate
            wrapMode: Text.Wrap
            width: buttonLed.visible ? (parent.width - 128) : (parent.width - 46)
            height: lineCount === 1 ? 39 : 80
            horizontalAlignment: Text.AlignHCenter
            x: buttonLed.visible ? 64: 23
            //elide: Text.ElideRight
            lineHeight: 39
            lineHeightMode: Text.FixedHeight
            verticalAlignment: Text.AlignVCenter
        }
    }
    Q_ThemeImage { //Line
        id: line
        themeSource: AppHomeModel.isFullMode ? defineModel.re_btn_line_wide_2btn : defineModel.re_btn_line_split_2btn
        x: 23
        y: 95
    }
    Q_ThemeImage { //Icon
        id: imageIcon
        anchors.top: line.bottom
        anchors.topMargin: 75
        anchors.horizontalCenter: parent.horizontalCenter
        themeSource: sourceImg
    }
    Item {
        width: parent.width - 46
        height: 119
        anchors.top: imageIcon.bottom
        x: 23
        QText { //Description
            id: idDescription
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 59
            font.pixelSize: AppRearSeatModel.isFullMode ? ConstantModel.FONT_SIZE_33 : ConstantModel.FONT_SIZE_30
            color: AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC ? "#878e9a" : ConstantModel.GENERAL_COLOR_848484
            wrapMode: Text.Wrap
            text: qdescription
            horizontalAlignment: Text.AlignHCenter
            width: parent.width
            lineHeightMode: Text.FixedHeight
            lineHeight: AppRearSeatModel.isFullMode ? 39 : 33
        }
    }
}
