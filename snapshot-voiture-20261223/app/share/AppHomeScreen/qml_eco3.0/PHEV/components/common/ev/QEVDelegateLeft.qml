import HMIEVENTS 1.0
import QtQuick 2.0
import APPENUMS 1.0
import "../"


QHorizontalListButton{
    leftImages:["", defineModel.co_btn_bg_list_t1_108_s, defineModel.co_btn_bg_list_t1_108_p]

    id: rootDelegate
    btnWidth: 373
    height: 108
    property bool isSelected: false
    property string dlgLabel: ""
    property string dlgValue: ""
    isSelectedRoot: isSelected
    usingBeepSound: true
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"

    QText{
        id: dlgLabelID
        text: ""
        color:rootDelegate.mouseEnable ? ( rootDelegate.isSelected  ?  HomeThemeHelper.selectedTextEVColor
                                                                    : HomeThemeHelper.normalTextEVColor)
                                       : HomeThemeHelper.disableTextEVColor
        opacity: !rootDelegate.mouseEnable ? 0.2 : 1
        anchors.left: parent.left
        anchors.leftMargin: 33
        z: 5
        anchors.verticalCenter: dlgValue !== "" ?   parent.top  : parent.verticalCenter
        anchors.verticalCenterOffset: dlgValue !== "" ? (btnHeight - (dlgLabelID.height/2 + valueText.height/2))/2   : 0
        fontSize: ConstantModel.FONT_SIZE_39
        width: parent.width - 66
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_39

        onLineCountChanged:
        {
            leftImages = this.lineCount === 2 ?
                        ["", defineModel.co_btn_bg_list_t1_147_s, defineModel.co_btn_bg_list_t1_147_p]
                      : (this.lineCount === 3 ?
                             ["", defineModel.co_btn_bg_list_t1_186_s, defineModel.co_btn_bg_list_t1_186_p]
                           : ["", defineModel.co_btn_bg_list_t1_108_s, defineModel.co_btn_bg_list_t1_108_p])
            rootDelegate.height = this.lineCount === 2 ? 147 : (this.lineCount === 3 ? 186 : 108)
            rootDelegate.btnHeight = this.lineCount === 2 ? 147 : (this.lineCount === 3 ? 186: 108)
        }

        onTextChanged:
        {
            if (lineCount == 1 && contentWidth > width)
            {
                fontSize = ConstantModel.FONT_SIZE_33
            }
        }
    }

    QText{
        id: valueText
        text: dlgValue
        color:rootDelegate.mouseEnable ? ((rootDelegate.isSelected && !rootDelegate.isPressed()) ?  HomeThemeHelper.selectedTextEVColor : HomeThemeHelper.fifthTextPHEVColor)
                                       : HomeThemeHelper.fifthTextPHEVColor
        opacity: !rootDelegate.mouseEnable ? 0.2 : 1
        fontSize: ConstantModel.FONT_SIZE_33
        anchors.verticalCenter: dlgLabelID.verticalCenter
        anchors.verticalCenterOffset: 48
        anchors.left: dlgLabelID.left
        visible: dlgValue !== ""
    }

    onVisibleChanged: {
        rootDelegate.height = Qt.binding(function() {return rootDelegate.visible ? (dlgLabelID.lineCount === 4 ? 225 :
                                                                                    dlgLabelID.lineCount === 3 ? 186 :
                                                                                    dlgLabelID.lineCount === 2 ? 147 : 108)
                                                                                 : 0})

        rootDelegate.btnHeight = Qt.binding(function() {return rootDelegate.visible ? (dlgLabelID.lineCount === 4 ? 225 :
                                                                                       dlgLabelID.lineCount === 3 ? 186 :
                                                                                       dlgLabelID.lineCount === 2 ? 147 : 108)
                                                                                 : 0})
    }

    Component.onCompleted: {
        dlgLabelID.text = Qt.binding(function() {return rootDelegate.dlgLabel})
        rootDelegate.height = Qt.binding(function() {return rootDelegate.visible ? (dlgLabelID.lineCount === 4 ? 225 :
                                                                                    dlgLabelID.lineCount === 3 ? 186 :
                                                                                    dlgLabelID.lineCount === 2 ? 147 : 108)
                                                                                 : 0})

        rootDelegate.btnHeight = Qt.binding(function() {return rootDelegate.visible ? (dlgLabelID.lineCount === 4 ? 225 :
                                                                                       dlgLabelID.lineCount === 3 ? 186 :
                                                                                       dlgLabelID.lineCount === 2 ? 147 : 108)
                                                                                 : 0})
    }
}
