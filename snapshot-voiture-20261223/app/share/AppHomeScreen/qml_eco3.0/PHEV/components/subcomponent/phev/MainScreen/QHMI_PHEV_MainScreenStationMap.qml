import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"
import "../../../../components/common/phev"

QPHEvMenuCardnew {
    id: root

    /************************************ PROPERTIES ************************************/
    btnWidth: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?485:323
    btnHeight: 522
    number_image: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? "_01":"_02"

    property int distanceGasoline:
    {
        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
        {
            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_MILE)
            {
                return AppPHEVModel.DTE > 0 ? AppPHEVModel.totalDTE - AppPHEVModel.DTE : AppPHEVModel.totalDTE
            }else
            {
                return AppPHEVModel.DTE > 0 ? Math.round(AppPHEVModel.totalDTE*412.0/256.0) -  Math.round(AppPHEVModel.DTE*412.0/256.0) : Math.round(AppPHEVModel.totalDTE*412.0/256.0)
            }
        }else
        {
            if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_KM)
            {
                return AppPHEVModel.DTE > 0 ? AppPHEVModel.totalDTE - AppPHEVModel.DTE : AppPHEVModel.totalDTE
            }else
            {
                return  AppPHEVModel.DTE > 0 ? Math.round(AppPHEVModel.totalDTE*256.0/412.0) -  Math.round(AppPHEVModel.DTE*256.0/412.0) : Math.round(AppPHEVModel.totalDTE*256.0/412.0)
            }
        }
    }

    /************************************ UI ************************************/
    Component{
        id: not_available
//        property alias visibleLoading: iconLoading.visible
        Item
        {
            width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?485:323
            height: 522
            QText
            {
                anchors
                {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }
                fontSize: isWideScreen ? ConstantModel.FONT_SIZE_36 : ConstantModel.FONT_SIZE_29
                horizontalAlignment: Text.AlignHCenter
                width: parent.width
                text: isWideScreen ? TranslationsModel.STR_EV_NAVI_NOT_AVAILABLE : TranslationsModel.STR_EV_NAVI_NOT_AVAILABLE_SS_ON
                lineHeight: isWideScreen ? ConstantModel.FONT_SIZE_39 : ConstantModel.FONT_SIZE_32
            }
        }
    }

    Loader {
        id : navi
        anchors.fill: parent
        anchors.margins: 2
        //width: parent.width
        //height: parent.height
        sourceComponent: naviComponent
//        visible: AppPHEVModel.naviExist
    }

//    Loader {
//        id : loadingLoader
//        anchors.centerIn: parent
//        sourceComponent: not_available
//        visible: !navi.visible
//    }

    Component{
        id: naviComponent
        Item
        {
            width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?485:323
            height: 522
            QText{
                id: idTitle
                anchors.left: parent.left
                anchors.leftMargin: 15
                anchors.top: parent.top
                anchors.topMargin: isWideScreen ? 35.5 : 42
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                width: btnWidth - 30
                fontSize: isWideScreen ? ConstantModel.FONT_SIZE_39 : ConstantModel.FONT_SIZE_30
                color: ConstantModel.GENERAL_COLOR_WHITE
                text: TranslationsModel.STR_PHEV_EV_RANGE
            }

            Item
            {
                id: range
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: isWideScreen ? 223 : 221
                anchors.horizontalCenter: parent.horizontalCenter
                width: idRange.width + idRangeUnit.width
                QText{
                    id: idRange
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    fontSize: isWideScreen ? ConstantModel.FONT_SIZE_100 : ConstantModel.FONT_SIZE_80
                    color: HomeThemeHelper.selectedTextEVColor
                    text:
                    {
                        if(AppPHEVModel.DTE > 0)
                        {
                            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                            {
                                if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_MILE)
                                {
                                    return AppPHEVModel.DTE.toFixed(0)
                                }else
                                {
                                    return (AppPHEVModel.DTE*412.0/256.0).toFixed(0)
                                }
                            }else
                            {
                                if(AppPHEVModel.unitSpeed != APPENUMS.E_UNIT_KM)
                                {
                                    return AppPHEVModel.DTE.toFixed(0)
                                }else
                                {
                                    return  (AppPHEVModel.DTE*256.0/412.0).toFixed(0)
                                }
                            }
                        }else if(AppPHEVModel.DTE <= 0 && distanceGasoline > 0)
                        {
                            return 0
                        }
                        else
                        {
                            return "---"
                        }
                    }
                }

                QText{
                    id: idRangeUnit
                    anchors.left: idRange.right
                    anchors.leftMargin: isWideScreen ? 26 : 17
                    anchors.verticalCenter: idRange.verticalCenter
                    anchors.verticalCenterOffset: isWideScreen ? 11 : 9
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    width: isWideScreen ? 78 : 62
                    fontSize: isWideScreen ? ConstantModel.FONT_SIZE_60 : ConstantModel.FONT_SIZE_48
                    color: HomeThemeHelper.selectedTextEVColor
                    text:
                    {
                        if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                        {
                            return TranslationsModel.STR_EV_UNIT_KM
                        }else
                        {
                            return TranslationsModel.STR_EV_UNIT_MILE
                        }
                    }
                }
            }

            Item{
                id: idNearby
                anchors
                {
                    top: range.verticalCenter
                    topMargin: 133
                    horizontalCenter: parent.horizontalCenter
                }
                width: idNearbyIcon.width + idNearbyLabel.width
                height: 27

                Q_ThemeImage{
                    id: idNearbyIcon
                    anchors
                    {
                        top: parent.top
                        left: parent.left
                    }
                    themeSource: defineModel.phev_ic_Nearby
                }

                QText{
                    id: idNearbyLabel
                    anchors.left: idNearbyIcon.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.top
                    anchors.verticalCenterOffset: 12
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    fontSize: isWideScreen ? ConstantModel.FONT_SIZE_26 : ConstantModel.FONT_SIZE_24
                    color: ConstantModel.GENERAL_COLOR_888888
                    text: TranslationsModel.STR_EV_NEARBY_STATIONS_SCREEN
                }
            }

            QText{
                id: idStationAddr
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: idNearby.bottom
                anchors.verticalCenterOffset: isWideScreen ? 36 : 39
                width: parent.width - 30
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                fontSize: isWideScreen ? ConstantModel.FONT_SIZE_30 : ConstantModel.FONT_SIZE_28
                color: ConstantModel.GENERAL_COLOR_888888
                text: AppPHEVModel.stationName
                lineHeightMode: Text.FixedHeight
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            Item{
                id: idNearbyRange
                anchors
                {
                    top: idStationAddr.verticalCenter
                    topMargin: isWideScreen ? 33 : 32
                    horizontalCenter: parent.horizontalCenter
                }
                width: getSource() === "" ? idNearbyRangeLabel.width : idNearbyRangeIcon.width + idNearbyRangeLabel.width
                height: 30

                Q_ThemeImage{
                    id: idNearbyRangeIcon
                    anchors
                    {
                        top: parent.top
                        left: parent.left
                    }
                    themeSource: getSource()
                }

                QText{
                    id: idNearbyRangeLabel
                    anchors.left: getSource() === "" ? parent.left : idNearbyRangeIcon.right
                    anchors.leftMargin: getSource() === "" ? 0 : 7
                    anchors.verticalCenter: parent.top
                    anchors.verticalCenterOffset: 15
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    fontSize: ConstantModel.FONT_SIZE_28
                    color: ConstantModel.GENERAL_COLOR_WHITE
                    text:
                    {
                        var unit = ""
                        switch(AppPHEVModel.rangeUnit)
                        {
                        case APPENUMS.E_UNIT_MILE:
                            unit = TranslationsModel.STR_EV_UNIT_MILE
                            break
                        case APPENUMS.E_UNIT_YARD:
                            unit = TranslationsModel.STR_PHEV_WIDGET_YARD_UNIT
                            break
                        case APPENUMS.E_UNIT_METER:
                            unit = TranslationsModel.STR_PHEV_WIDGET_M_UNIT
                            break
                        case APPENUMS.E_UNIT_KM:
                        default:
                            unit = TranslationsModel.STR_EV_UNIT_KM
                            break
                        }
                        var disUnit = ""
                        if(AppPHEVModel.distanceWidget >= 99.99){
                            disUnit = AppPHEVModel.distanceWidget.toFixed(0) + unit
                        } else {
                            switch(AppPHEVModel.rangeUnit)
                            {
                            case APPENUMS.E_UNIT_MILE:
                                disUnit = AppPHEVModel.distanceWidget.toFixed(1) + unit
                                break
                            case APPENUMS.E_UNIT_YARD:
                                disUnit = AppPHEVModel.distanceWidget.toFixed(0) + unit
                                break
                            case APPENUMS.E_UNIT_METER:
                                disUnit = AppPHEVModel.distanceWidget.toFixed(0) + unit
                                break
                            case APPENUMS.E_UNIT_KM:
                            default:
                                disUnit = AppPHEVModel.distanceWidget.toFixed(1) + unit
                                break
                            }
                        }

                        return AppPHEVModel.distanceWidget >= 0 ? disUnit : "--"
                    }
                }
            }
        }
    }

    //1 : None(no icon) 2 : LEFT UP, 3 : LEFT, 4 : LEFT DOWN,
    //5 : DOWN, 6 : RIGHT DOWN, 7 : RIGHT, 8 : RIGHT UP, 9 : UP
    function getSource() {
            var str = defineModel.phev_ic_arrow_;
            switch (AppPHEVModel.directionWidget){
            case 9: str = str + "00" + ".png";
                break;
            case 2: str = str + "07" + ".png";
                break;
            case 3: str = str + "06" + ".png";
                break;
            case 4: str = str + "05" + ".png";
                break;
            case 5: str = str + "04" + ".png";
                break;
            case 6: str = str + "03" + ".png";
                break;
            case 7: str = str + "02" + ".png";
                break;
            case 8: str = str + "01" + ".png";
                break;
            case 1:
            default:
                str = "";
                break;
            }
            return str;
        }
}

