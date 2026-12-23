import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../"
QButton{
    id: btn_bottom
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property var icon_btn: ["","",""]
    readonly property int  isPRESSED_ : 0
    readonly property int  isFOCUS_   : 1
    readonly property int  isNORMAL_  : 2

    property int  buttonCase: 0
    readonly property int _A: 0
    readonly property int _C: 2

    property string lable_btn_text: ""
    property int lable_btn_width: 0
    property int lable_btn_size_text: 0
    property int lable_btn_vertical_offset: 23 
    property bool  _V2G_SUPPORT: AppPHEVModel.supportV2G
    property bool  _V2L_SUPPORT:   AppPHEVModel.supportV2L

    Item{
        id: btn_discharging
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth

            Q_ThemeImage{
                id: img_discharging
                anchors.left: parent.left
                anchors.leftMargin: type_value_Discharging.visible   ? ( isWideScreen ? (btn_discharging.width - (width + 15 + 311))/2 : (btn_discharging.width - (width + 30 + 239))/2) /*V2G and V2L on*/
                                                                     : ( isWideScreen ? (btn_discharging.width - (width + 15 + 311))/2 : 33)  /*V2G or V2L on*/
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 60
                themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ? icon_btn[isPRESSED_] : btn_bottom.isFocused ? icon_btn[isFOCUS_]  : icon_btn[isNORMAL_ ] )
            }

            QText{
                id: lable_discharging
                anchors.left: img_discharging.right
                anchors.leftMargin:  15
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: lable_btn_vertical_offset
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                color: HomeThemeHelper.firstTextPHEVColor
                text: ""
                width:  311//lable_btn_width
                visible: isWideScreen ? true : false
                onTextChanged: {
                    lable_discharging.wrapMode = Qt.binding(function() {return Text.NoWrap})
                    lable_discharging.font.pixelSize = 27
                    lable_discharging.maximumLineCount = 1
                    if(lable_discharging.contentWidth > lable_discharging.width)
                    {
                        lable_discharging.wrapMode = Qt.binding(function() {return Text.WordWrap})
                        lable_discharging.font.pixelSize = 18
                        lable_discharging.maximumLineCount = 2
                    }
                }
                Component.onCompleted: {lable_discharging.text = Qt.binding(function(){return lable_btn_text})}



            }

            Item {
                id: type_value_Discharging
                height:30
                width:  isWideScreen ? 254 : 239
                anchors.left: img_discharging.right
                anchors.leftMargin:isWideScreen ? 44 : 30
                anchors.verticalCenter:isWideScreen ? parent.top : parent.verticalCenter
                anchors.verticalCenterOffset:isWideScreen ? 58 : 0
                visible: (_V2G_SUPPORT) && (_V2L_SUPPORT)


                Q_ThemeImage {
                    id: text_V2G
                    height: 30
                    width: 60
                    themeSource: !btn_bottom.mouseEnable ? defineModel.ev_ic_v2x_d  : defineModel.ev_ic_v2x_n
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }

                Q_ThemeImage {
                    id: text_V2L
                    width: 60
                    height: 30
                    themeSource: !btn_bottom.mouseEnable ?  defineModel.ev_ic_v2l_d :  defineModel.ev_ic_v2l_n
                    anchors.left: text_V2G.right
                    anchors.leftMargin: isWideScreen ? 134 : 119
                    anchors.verticalCenter: text_V2G.verticalCenter
                }
            }

            Item{
                id: id_V2X_case2
                visible: !type_value_Discharging.visible
                width: isWideScreen ? 311 : (!_V2L_SUPPORT ? (60 + 9 + 65) : (60))
                height: 30
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset:isWideScreen ? 16 : 0
                anchors.left: img_discharging.right
                anchors.leftMargin: isWideScreen ? 15 :(_V2L_SUPPORT ? (402 - (36 + 60 + 60))/2 : (402 - (36 + 60 + 60 + 9 + 65))/2 )  //  402 is width of button
                Q_ThemeImage {
                    id: text_V2X_case2
                    height: sourceSize.height
                    width: sourceSize.width
                    themeSource: if(_V2L_SUPPORT)
                          {
                             defineModel.ev_ic_v2l_n// "V2L"
                          }else
                             defineModel.ev_ic_v2x_n// "V2G"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: if(_V2L_SUPPORT)
                                        {
                                          isWideScreen ?  (347 - 60)/2 : 0 //  347 is width of item include img v2x and text status
                                        }else
                                          isWideScreen ? (347 - (60 + 9 + 65))/2 : 0 //  347 is width of item include img v2x and text status
                }
            }

    }

    Component.onCompleted: {
        AppPHEVModel.updateNextDepartDate()
    }
}
