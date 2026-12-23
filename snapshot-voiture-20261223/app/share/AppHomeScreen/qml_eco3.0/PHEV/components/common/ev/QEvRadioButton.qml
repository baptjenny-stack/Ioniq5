import QtQuick 2.0
import APPENUMS 1.0
import "../"

Column {
    id: root
    spacing: 2
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property int selectedIndex: 0
    property alias btnModel: idRepeater.model
    property int radioBtnWidth: 1260
    property int radioBtnHeight: 75

    Repeater{
        id: idRepeater
        QEvButtonBox{
            id: idBtnBox
            imagePattern: ""
            btnWidth: radioBtnWidth
            btnHeight: radioBtnHeight
            isSelected: index === selectedIndex
            isSingleImage: true
            Q_ThemeImage{
                height: parent.height
                width: parent.width
                themeSource:  idBtnBox.isFocused ? defineModel.ev_btn_bg_list_pop_f
                                                                   :( idBtnBox.mousePressed || idBtnBox.mousePresseLong )? defineModel.ev_btn_bg_list_pop_p
                                                                                                               : (idBtnBox.isSelected) ?  defineModel.ev_btn_bg_list_pop_s  : ""
            }

            Q_ThemeImage{
                id: line
                themeSource:ConstantModel.IMAGE_PROVIDER+"general/co_bg_list_line_max_popup.png"
                anchors.left:parent.left
                anchors.bottom: parent.top
                visible: !((index === 1) && (selectedIndex === 0))
            }
            Q_ThemeImage{
                id: idIco
                themeSource:ConstantModel.IMAGE_PROVIDER+"general/co_btn_radio_"+(selectedIndex==index ? "on":"off")
                       +(idBtnBox.mBtnState == idBtnBox._FOCUSED ? "_f":idBtnBox.mBtnState == idBtnBox._PRESSED?"_p":"_n") + ".png"
                anchors.left:parent.left
                anchors.leftMargin: 45
                anchors.verticalCenter: parent.verticalCenter
            }

            QText{
                id: list_text
                anchors.left: parent.left
                anchors.leftMargin: 117
                anchors.verticalCenter: idIco.verticalCenter
                fontSize: ConstantModel.FONT_SIZE_30
                width: 1100
                text: modelData.btnText
                color:HomeThemeHelper.normalTextEVColor
            }

            onReleased: {
                selectedIndex = index
            }
        }
    }
}

