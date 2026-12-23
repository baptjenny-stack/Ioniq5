import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

QButton {
    id: root
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property alias btnIcon: icon_arromw
    property alias btnTextDistance: text_value_distance
    property alias btnTextUnit: text_unit_distance
    property alias btnTextAddr: text_addr_station
    property bool isNor: true
    property int  typeItem: 0
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property string directionSrcImg: ConstantModel.IMAGE_PROVIDER + "ev/ev_ic_arrow_"
    property string dirSrcImg: ""
    height: icon_arromw.height
    width: icon_arromw.width + text_value_distance.contentWidth + text_unit_distance.width + text_addr_station.width + text_value_distance.anchors.leftMargin + text_unit_distance.anchors.leftMargin + text_addr_station.anchors.leftMargin
    usingBeepSound: false
    onTypeItemChanged: setTypeItem()
    onIsWideScreenChanged: setTypeItem()


        Q_ThemeImage{
            id:icon_arromw
            height: sourceSize.height
            width: sourceSize.width
            anchors.left: parent.left
            anchors.top: parent.top
            themeSource: dirSrcImg + getSource()
        }

        QText{
            id:text_value_distance
            anchors.left: icon_arromw.right
            anchors.verticalCenter:  icon_arromw.top
            width: text_value_distance.contentWidth
            color:isNor ? HomeThemeHelper.thirdTextPHEVColor : "#fb5a3f"
            text:if(AppPHEVModel.distanceWidget >= 0)
                 {
                     switch(AppPHEVModel.rangeUnit)
                     {
                     case APPENUMS.E_UNIT_MILE:
                         return AppPHEVModel.distanceWidget.toFixed(1)

                     case APPENUMS.E_UNIT_YARD:
                         return AppPHEVModel.distanceWidget.toFixed(0)

                     case APPENUMS.E_UNIT_METER:
                         return AppPHEVModel.distanceWidget.toFixed(0)

                     case APPENUMS.E_UNIT_KM:
                     default:
                         return AppPHEVModel.distanceWidget.toFixed(1)
                     }
                 }else{
                     return "--"
                 }

        }


        QText{
            id: text_unit_distance
            anchors.left: text_value_distance.right
            anchors.verticalCenter: icon_arromw.top
            color:isNor ?  HomeThemeHelper.thirdTextPHEVColor : "#fb5a3f"
            text:{
                switch(AppPHEVModel.rangeUnit)
                {
                case APPENUMS.E_UNIT_MILE:
                    return TranslationsModel.STR_EV_UNIT_MILE

                case APPENUMS.E_UNIT_YARD:
                    return TranslationsModel.STR_PHEV_WIDGET_YARD_UNIT

                case APPENUMS.E_UNIT_METER:
                    return TranslationsModel.STR_PHEV_WIDGET_M_UNIT

                case APPENUMS.E_UNIT_KM:
                default:
                    return TranslationsModel.STR_EV_UNIT_KM
                }
            }

        }

        QText{
            id: text_addr_station
            anchors.left: text_unit_distance.right
            anchors.bottom: parent.bottom
            color: HomeThemeHelper.fifthTextPHEVColor
            text: AppPHEVModel.stationName
            maximumLineCount: 3
            wrapMode: Text.Wrap
            elide: Text.ElideRight
        }

        //1 : None(no icon) 2 : LEFT UP, 3 : LEFT, 4 : LEFT DOWN,
        //5 : DOWN, 6 : RIGHT DOWN, 7 : RIGHT, 8 : RIGHT UP, 9 : UP
        function getSource() {
            var str = "";
            switch (AppPHEVModel.directionWidget){
            case 9: str = str + "_n" + ".png";
                break;
            case 2: str = str + "_wn" + ".png";
                break;
            case 3: str = str + "_w" + ".png";
                break;
            case 4: str = str + "_sw" + ".png";
                break;
            case 5: str = str + "_s" + ".png";
                break;
            case 6: str = str + "_es" + ".png";
                break;
            case 7: str = str + "_e" + ".png";
                break;
            case 8: str = str + "_ne" + ".png";
                break;
            case 1:
            default:
                str = "";
                break;
            }
            return str;
        }

        function setTypeItem(){

            if (isWideScreen)
            {
                switch(typeItem){
                case 1:
                case 2:
                    icon_arromw.height = 66
                    icon_arromw.width = 66
                    dirSrcImg = directionSrcImg + "01"

                    text_value_distance.font.pixelSize = 60
                    text_unit_distance.font.pixelSize = 30
                    text_addr_station.font.pixelSize = 30

                    text_value_distance.anchors.leftMargin = 18
                    text_unit_distance.anchors.leftMargin = 13
                    text_addr_station.anchors.leftMargin = 15

                    text_value_distance.anchors.verticalCenterOffset = 35
                    text_unit_distance.anchors.verticalCenterOffset = 46
                    text_addr_station.anchors.bottomMargin = 19 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 45
                    text_addr_station.width = 301

                    break
                case 3:
                case 4:
                    icon_arromw.height = 60
                    icon_arromw.width = 60
                    dirSrcImg = directionSrcImg + "02"

                    text_value_distance.font.pixelSize = 54
                    text_unit_distance.font.pixelSize = 27
                    text_addr_station.font.pixelSize = 27

                    text_value_distance.anchors.leftMargin = 15
                    text_unit_distance.anchors.leftMargin = 11
                    text_addr_station.anchors.leftMargin = 12

                    text_value_distance.anchors.verticalCenterOffset = 32
                    text_unit_distance.anchors.verticalCenterOffset = 42
                    text_addr_station.anchors.bottomMargin = 17 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 40
                    text_addr_station.width = 301

                    break
                case 5:
                case 6:
                    icon_arromw.height = 57
                    icon_arromw.width = 57
                    dirSrcImg = directionSrcImg + "03"

                    text_value_distance.font.pixelSize = 48
                    text_unit_distance.font.pixelSize = 24
                    text_addr_station.font.pixelSize = 24

                    text_value_distance.anchors.leftMargin = 12
                    text_unit_distance.anchors.leftMargin = 11
                    text_addr_station.anchors.leftMargin = 9

                    text_value_distance.anchors.verticalCenterOffset = 29
                    text_unit_distance.anchors.verticalCenterOffset = 38
                    text_addr_station.anchors.bottomMargin = 18 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 37
                    text_addr_station.width = 268

                    break
                case 7:
                case 8:
                    icon_arromw.height = 51
                    icon_arromw.width = 51
                    dirSrcImg = directionSrcImg + "04"


                    text_value_distance.font.pixelSize = 42
                    text_unit_distance.font.pixelSize = 21
                    text_addr_station.font.pixelSize = 21

                    text_value_distance.anchors.leftMargin = 12
                    text_unit_distance.anchors.leftMargin = 11
                    text_addr_station.anchors.leftMargin = 9

                    text_value_distance.anchors.verticalCenterOffset = 27
                    text_unit_distance.anchors.verticalCenterOffset = 36
                    text_addr_station.anchors.bottomMargin = 15 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 35
                    text_addr_station.width = 235

                    break
                case 9:
                case 10:
                    icon_arromw.height = 48
                    icon_arromw.width = 48
                    dirSrcImg = directionSrcImg + "05"


                    text_value_distance.font.pixelSize = 39
                    text_unit_distance.font.pixelSize = 18
                    text_addr_station.font.pixelSize = 18

                    text_value_distance.anchors.leftMargin = 9
                    text_unit_distance.anchors.leftMargin = 9
                    text_addr_station.anchors.leftMargin = 9

                    text_value_distance.anchors.verticalCenterOffset = 24
                    text_unit_distance.anchors.verticalCenterOffset = 32
                    text_addr_station.anchors.bottomMargin = 16 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 27
                    text_addr_station.width = 202

                    break
                default:
                    icon_arromw.height = 66
                    icon_arromw.width = 66
                    dirSrcImg = directionSrcImg + "01"

                    text_value_distance.font.pixelSize = 60
                    text_unit_distance.font.pixelSize = 30
                    text_addr_station.font.pixelSize = 30

                    text_value_distance.anchors.leftMargin = 18
                    text_unit_distance.anchors.leftMargin = 13
                    text_addr_station.anchors.leftMargin = 15

                    text_value_distance.anchors.verticalCenterOffset = 35
                    text_unit_distance.anchors.verticalCenterOffset = 46
                    text_addr_station.anchors.bottomMargin = 19 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 45
                    text_addr_station.width = 301

                    break
                }
            } else {
                switch(typeItem){
                case 1:
                case 2:
                case 3:
                case 4:
                    icon_arromw.height = 66
                    icon_arromw.width = 66
                    dirSrcImg = directionSrcImg + "01"

                    text_value_distance.font.pixelSize = 60
                    text_unit_distance.font.pixelSize = 30
                    text_addr_station.font.pixelSize = 30

                    text_value_distance.anchors.leftMargin = 18
                    text_unit_distance.anchors.leftMargin = 13
                    text_addr_station.anchors.leftMargin = 15

                    text_value_distance.anchors.verticalCenterOffset = 35
                    text_unit_distance.anchors.verticalCenterOffset = 46
                    text_addr_station.anchors.bottomMargin = 19 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 45
                    text_addr_station.width = 301

                    break
                case 5:
                case 6:
                    icon_arromw.height = 60
                    icon_arromw.width = 60
                    dirSrcImg = directionSrcImg + "02"

                    text_value_distance.font.pixelSize = 54
                    text_unit_distance.font.pixelSize = 27
                    text_addr_station.font.pixelSize = 27

                    text_value_distance.anchors.leftMargin = 15
                    text_unit_distance.anchors.leftMargin = 11
                    text_addr_station.anchors.leftMargin = 12

                    text_value_distance.anchors.verticalCenterOffset = 32
                    text_unit_distance.anchors.verticalCenterOffset = 42
                    text_addr_station.anchors.bottomMargin = 17 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 40
                    text_addr_station.width = ((371 -text_value_distance.width) > 301) ? 301 : (371 -text_value_distance.width)
                    break
                case 7:
                case 8:
                case 9:
                case 10:
                    icon_arromw.height = 60
                    icon_arromw.width = 60
                    dirSrcImg = directionSrcImg + "02"

                    text_value_distance.font.pixelSize = 54
                    text_unit_distance.font.pixelSize = 27
                    text_addr_station.font.pixelSize = 27

                    text_value_distance.anchors.leftMargin = 15
                    text_unit_distance.anchors.leftMargin = 11
                    text_addr_station.anchors.leftMargin = 12

                    text_value_distance.anchors.verticalCenterOffset = 32
                    text_unit_distance.anchors.verticalCenterOffset = 42
                    text_addr_station.anchors.bottomMargin = 17 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 34
                    text_addr_station.width = ((371 -text_value_distance.width) > 301) ? 301 : (371 -text_value_distance.width)
                    break
                default:
                    icon_arromw.height = 66
                    icon_arromw.width = 66
                    dirSrcImg = directionSrcImg + "01"

                    text_value_distance.font.pixelSize = 60
                    text_unit_distance.font.pixelSize = 30
                    text_addr_station.font.pixelSize = 30

                    text_value_distance.anchors.leftMargin = 18
                    text_unit_distance.anchors.leftMargin = 13
                    text_addr_station.anchors.leftMargin = 15

                    text_value_distance.anchors.verticalCenterOffset = 35
                    text_unit_distance.anchors.verticalCenterOffset = 46
                    text_addr_station.anchors.bottomMargin = 19 - (text_addr_station.font.pixelSize)/2

                    text_unit_distance.width = 45
                    text_addr_station.width = 301
                    break
                }
            }
        }

        Component.onCompleted: {
            setTypeItem()
            console.log("component completed")
        }
}

