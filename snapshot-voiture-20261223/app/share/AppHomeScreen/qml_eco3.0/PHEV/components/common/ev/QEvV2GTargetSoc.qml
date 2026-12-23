import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0
Item{
    id: rootBar
    property int maximumValue: 5
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property int valueptr: (valueSOC >= 50) && (valueSOC <= 100) ? (valueSOC - 50)/10 : 5
    property bool isMoveAble: true
    readonly property int mouseWidthMax: rootBar.width
    property int valueSOC: 0
    property bool isDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    width: !isMoveAble ? ev_etc_bubble_level.width
                        : isWideScreen ? 1002 : 678
    height: 66
    function getPtrX() {
        var result = 0
        var step = mouseWidthMax/(numOfStep)
            result = valueptr * step - 54
        return result
    }
    function getSOC(){
        if (valueSOC < 50){
            return "---"
        }
        else{
            return valueSOC
        }
    }
    Q_ThemeImage{
        id: ev_etc_bubble_level
        themeSource: defineModel.ev_etc_bubble_level
        anchors.verticalCenter: parent.verticalCenter
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: isMoveAble ? getPtrX() : 0
    }
    Item {
        id: txtSocPercent
        width: targetSocValue.width + 3 + unitPercent.width
        height: targetSocValue.height
        anchors.verticalCenter: ev_etc_bubble_level.top
        anchors.verticalCenterOffset: 27
        anchors.horizontalCenter: ev_etc_bubble_level.horizontalCenter
        QText{
            id: targetSocValue
            anchors.top: parent.top
            anchors.left: parent.left
            horizontalAlignment: Text.AlignLeft
            text: getSOC()
            fontSize: ConstantModel.FONT_SIZE_30
            color: isDayGui ? "#ffffff" : "#b6c1c8"
        }
        QText{
            id: unitPercent
            anchors.verticalCenter: targetSocValue.verticalCenter
            anchors.verticalCenterOffset: 2.5
            anchors.left: targetSocValue.right
            anchors.leftMargin: 3
            horizontalAlignment: Text.AlignLeft
            text: "%"
            fontSize: ConstantModel.FONT_SIZE_21
            color: isDayGui ? "#ffffff" : "#b6c1c8"
        }
    }
}
