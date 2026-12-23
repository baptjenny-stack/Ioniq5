import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

Item{
    id: rootBar
    property int maximumValue: 6
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property int valueptr: 0
    property bool isMoveAble: true

    readonly property int mouseWidthMax: rootBar.width
    property int valueDte: 0

    width: !isMoveAble ? icon_charging_info.width + labelStr.width + 3
                        : isWideScreen ? 1002 : 678
    height: 30

    function getPtrX() {
        var result = 0
        var step = mouseWidthMax/(numOfStep)
            result = valueptr * step - 54
        return result
    }

    function getDte(){
        if (valueDte == 0){
            return "---"
        }
        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
        {
            return TranslationsModel.STR_EV_EXPECTED_DTE.replace("%s" ,valueDte) + " " + TranslationsModel.STR_EV_UNIT_KM
        }else
        {
            return TranslationsModel.STR_EV_EXPECTED_DTE.replace("%s" ,((valueDte*256.0/412.0)).toFixed(0)) + " " + TranslationsModel.STR_EV_UNIT_MILE
        }
    }
    QText{
        id: labelStr
        anchors.verticalCenter: icon_charging_info.verticalCenter
        anchors.left: icon_charging_info.right
        anchors.leftMargin: 3
        horizontalAlignment: Text.AlignLeft
        text: getDte()
        fontSize: ConstantModel.FONT_SIZE_24
        color: "#ff8a00"
    }

    Q_ThemeImage {
        id: icon_charging_info
        anchors.verticalCenter: parent.verticalCenter
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: isMoveAble ? getPtrX() : 0
        themeSource: defineModel.ev_ic_charging_info_yellow
    }


    Connections{
        target: AppPHEVModel
        onUnitSpeedChanged: {
            labelStr.text = Qt.binding(getDte())
        }
    }
}
