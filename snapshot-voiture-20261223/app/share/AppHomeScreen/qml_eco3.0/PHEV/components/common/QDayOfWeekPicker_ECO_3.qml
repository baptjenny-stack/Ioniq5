import "../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
Item{
    id: root
    property alias label:idTxt.text
    property int selectedValue: 0

    width: 1260
    height: 75
    QCustomImage{
        height: 2
        width: 1168
        imagePath: "ev/ev_etc_line"
        anchors.left: parent.left
        anchors.leftMargin: 46
        anchors.top: parent.top
    }

    QText{
        id: idTxt
        width: 175
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 9+30+2
        anchors.left: parent.left
        anchors.leftMargin: 68
        color: HomeThemeHelper.firstTextPHEVColor
    }

    ListModel{
        id: idDaysModel
        Component.onCompleted: {
            append({str: TranslationsModel.STR_EV_SUN,value: APPENUMS.E_DAY_SUN})
            append({str: TranslationsModel.STR_EV_MON,value: APPENUMS.E_DAY_MON})
            append({str: TranslationsModel.STR_EV_TUE,value: APPENUMS.E_DAY_TUE})
            append({str: TranslationsModel.STR_EV_WED,value: APPENUMS.E_DAY_WED})
            append({str: TranslationsModel.STR_EV_THU,value: APPENUMS.E_DAY_THU})
            append({str: TranslationsModel.STR_EV_FRI,value: APPENUMS.E_DAY_FRI})
            append({str: TranslationsModel.STR_EV_SAT,value: APPENUMS.E_DAY_SAT})
        }
    }
    Row{
        anchors.left: idTxt.right
        anchors.leftMargin: 30
        anchors.top: parent.top
        anchors.topMargin: 11
        spacing: 5
        Repeater{
            model:idDaysModel
            Item{
                width: 127
                height: 60
                QEvButtonBox{
                    id: idCheckBox
                    isSingleImage: true
                    btnWidth: 62+txtWeek.contentWidth
                    btnHeight: 60
                    imagePattern: {
                        "general/co_btn_check"+(((selectedValue&value) != 0) ? "_on":"_off")
                    }
                    onReleased: {

                        if( (selectedValue&value) != 0){
                            // current value is selected, unselect it
                            selectedValue = selectedValue^value
                        }
                        else{
                            // add it to the selected flag
                            selectedValue = selectedValue|value
                        }
                        console.log("[3] repeated day: " + selectedValue);
                        root.selectedValueChanged()

                    }
                }
                QText{
                    id: txtWeek
                    anchors.left: idCheckBox.left
                    anchors.leftMargin: 62
                    anchors.verticalCenter: idCheckBox.verticalCenter
                    font.pixelSize: 30
                    width: 65
                    text: str
                    color: HomeThemeHelper.normalTextEVColor
                }
            }
        }
    }
}
