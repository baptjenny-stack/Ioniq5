import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../"
QButtonExtend{
    id: btn_bottom
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property var icon_btn: ["","",""]
    readonly property int  isPRESSED_ : 0
    readonly property int  isFOCUS_   : 1
    readonly property int  isNORMAL_  : 2

    property bool scheChrgState  : AppPHEVModel.scheChrgState
    property bool scheClmtState  : AppPHEVModel.scheClmtState


    property int  buttonCase: 0
    readonly property int _A: 0
    readonly property int _C: 2

    property string lable_btn_text: ""
    property int lable_btn_width: 0
    property int lable_btn_size_text: 0
    property int lable_btn_vertical_offset: 23 
    property bool isScheduledChargeAndClimateEnable: true

    Item{
        id: btn_scheduled_charging
        height: btn_bottom.iconHeight
        width: btn_bottom.iconWidth

            Q_ThemeImage{
                id: img_scheduled_charging
                anchors.left: parent.left
                anchors.leftMargin: isWideScreen ? ((lable_scheduled_charging.contentWidth > lable_scheduled_charging.width) ?   (parent.width - (width + 15 + lable_scheduled_charging.contentWidth))/2 : (parent.width - (width + 15 + lable_scheduled_charging.width))/2 )
                                                 : (parent.width - (width + 25 + type_value_scheduledcharging.width))/2
                anchors.verticalCenter: parent.verticalCenter
                opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2
                width: sourceSize.width
                height: sourceSize.height
                themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ? icon_btn[isPRESSED_] : btn_bottom.isFocused ? icon_btn[isFOCUS_]  : icon_btn[isNORMAL_ ] )
            }

            QText{
                id: lable_scheduled_charging
                visible: isWideScreen ? true : false
                anchors.left: img_scheduled_charging.right
                anchors.leftMargin: 15
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: lable_btn_vertical_offset
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                color: HomeThemeHelper.firstTextPHEVColor
                opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2  //update folow UX 201015 , when charg off and climate off , the lable will opacity 20%
                text: ""
                width: 627
                onTextChanged: {
                    lable_scheduled_charging.font.pixelSize = 27
                    if(lable_scheduled_charging.contentWidth > lable_scheduled_charging.width)
                    {
                        lable_scheduled_charging.font.pixelSize = 24
                    }
                }
                Component.onCompleted: {
                    lable_scheduled_charging.text = Qt.binding(function(){ return btn_bottom.lable_btn_text})
                }


            }

                Item {
                    id: type_value_scheduledcharging
                    height: 33
                    width: isWideScreen ? 627 : (icon_1.width +status_charging.width + 30 + icon_2.width +status_climate.width + 23)
                    anchors.left:img_scheduled_charging.right
                    anchors.leftMargin: isWideScreen ? 15 : 25
                    anchors.verticalCenter:isWideScreen ? parent.top : parent.verticalCenter
                    anchors.verticalCenterOffset:isWideScreen ? 58 : 0

                    Q_ThemeImage{
                        id: icon_1
                        width: sourceSize.width
                        height: sourceSize.height
                        themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ?  defineModel.ev_ic_charging_p : btn_bottom.isFocused ? defineModel.ev_ic_charging_f  : defineModel.ev_ic_charging_n )
                        opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2
                        anchors.left: parent.left
                        anchors.leftMargin:isWideScreen ? (type_value_scheduledcharging.width - (icon_1.width + 15 + status_charging.width + 63 + icon_2.width + 15 + status_climate.width))/2
                                                        : (type_value_scheduledcharging.width - (icon_1.width +status_charging.width + 30 + icon_2.width +status_climate.width + 23))/2
                    }

                    QText {
                        id: status_charging
                        width:isWideScreen ? 105 : 80
                        font.pixelSize: 24
                        color: HomeThemeHelper.fifthTextPHEVColor
                        text:!AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                              : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)
                        opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_1.right
                        anchors.leftMargin: 15
                        anchors.verticalCenter: icon_1.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                    }

                    Q_ThemeImage{
                        id: icon_2
                        width: sourceSize.width
                        height: sourceSize.height
                        themeSource:( (btn_bottom.mousePressed || btn_bottom.mousePresseLong ) ?  defineModel.ev_ic_climate_01_p : btn_bottom.isFocused ? defineModel.ev_ic_climate_01_f  : defineModel.ev_ic_climate_01_n )
                        opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_1.right
                        anchors.leftMargin:isWideScreen ?  183 : 119
                    }

                    QText {
                        id: status_climate
                        width:isWideScreen ? 105 : 80
                        font.pixelSize: 24
                        color: HomeThemeHelper.fifthTextPHEVColor
                        text:!AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON): (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                              : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)
                        opacity: btn_bottom.isScheduledChargeAndClimateEnable ? 1 : 0.2
                        anchors.left: icon_2.right
                        anchors.leftMargin: 15
                        anchors.verticalCenter: icon_2.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignLeft
                    }

                    Connections
                    {
                        target: AppPHEVModel
                        onNextDepartDateChanged:
                        {
                            status_charging.text = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheChrgState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                                                                                   : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)})
                            status_climate.text  = Qt.binding(function() { return !AppPHEVModel.chargingClimateOff ? (AppPHEVModel.scheClmtState ? (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON) : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF))
                                                                                                                   : (": " + TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF)})
                        }
                    }
                }
    }



    Component.onCompleted: {
        AppPHEVModel.updateNextDepartDate()
    }
}
