import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/subcomponent/ev/MainScreen"
import "../components/common/ev"

QRootScreen{
    id: root
    focus: isOnTop
    width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?ConstantModel.SCREEN_FULL_WIDTH:ConstantModel.SCREEN_NORMAL_WIDTH
    height: 720
    property bool checkDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"
    property int checkNorMode: AppPHEVModel.lowBatteryWarnType
    property bool isCharging: AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
    property bool isClimateOn: AppPHEVModel.climateSts && !AppPHEVModel.isClimateOnTimerActive
    property int distanceToEmpty: AppPHEVModel.display_DTE
    property bool dte_Calc: AppPHEVModel.dte_Calc
    property bool isShowSolarRoof:AppPHEVModel.solaInstallSig === 1
    property int typeIconStation: dte_Calc? AppPHEVModel.stationCaseCurrentIndex : getLocaltinNearByStation()
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    readonly property int iconX: 0
    readonly property int iconY: 1
    readonly property int iconSource: 2
    readonly property int btnStationX: 3
    readonly property int btnStationY: 4
    readonly property int btnStationType: 5
    readonly property int btnStationSX: 6
    readonly property int btnStationSY: 7
    readonly property int iconSourceS: 8
    readonly property int iconSX: 9
    readonly property int iconSY: 10
    readonly property var modelCase: switch(typeIconStation)
                                             {
                                              case 0:  return [ 435,        333,        "ev/ev_ic_nearbystation_@_01.png",         327,                236,                1,                      327,                236,                    "ev/ev_ic_nearbystation_@_01.png",           435,        333]//1
                                              case 1:  return [ 633,        312,        "ev/ev_ic_nearbystation_@_02.png",         519,                219,                2,                      426,                236,                    "ev/ev_ic_nearbystation_@_01_s.png",         540,        324]//2
                                              case 2:  return [ 810,        294,        "ev/ev_ic_nearbystation_@_03.png",         711,                209,                3,                      516,                221,                    "ev/ev_ic_nearbystation_@_02.png",           633,        312]//3
                                              case 3:  return [ 963,        279,        "ev/ev_ic_nearbystation_@_04.png",         855,                197,                4,                      606,                221,                    "ev/ev_ic_nearbystation_@_02_s.png",         723,        303]//4
                                              case 4:  return [ 1098,       270,        "ev/ev_ic_nearbystation_@_05.png",         1005,               194,                5,                      711,                209,                    "ev/ev_ic_nearbystation_@_03.png",           810,        294]//5
                                              case 5:  return [ 1206,       261,        "ev/ev_ic_nearbystation_@_06.png",         1125,               188,                6,                      711,                209,                    "ev/ev_ic_nearbystation_@_03_s.png",         885,        285]//6
                                              case 6:  return [ 1308,       252,        "ev/ev_ic_nearbystation_@_07.png",         1215,               184,                7,                      771,                200,                    "ev/ev_ic_nearbystation_@_04.png",           954,        279]//7
                                              case 7:  return [ 1392,       246,        "ev/ev_ic_nearbystation_@_08.png",         1305,               184,                8,                      771,                200,                    "ev/ev_ic_nearbystation_@_04_s.png",         1014,       273]//8
                                              case 8:  return [ 1461,       240,        "ev/ev_ic_nearbystation_@_09.png",         1377,               182,                9,                      771,                200,                    "ev/ev_ic_nearbystation_@_05_s.png",         1073,       273]//9
                                              case 9:  return [ 1521,       234,        "ev/ev_ic_nearbystation_@_10.png",         1437,               182,                10,                     771,                200,                    "ev/ev_ic_nearbystation_@_05.png",           1098,       270]//10
                                              default: return [ 435,        333,        "ev/ev_ic_nearbystation_@_01.png",         327,                236,                 1,                     327,                236,                    "ev/ev_ic_nearbystation_@_01.png",           435,        333]//default
                                                         //(" [iconX,       iconY,      iconSource,                                         btnStationX,        btnStationY,        btnStationType,         btnStationSX,       btnStationSY,           iconSourceS,                                        iconSX,     iconSY] ")
                                             }

    readonly property bool isGuiEco3KMC: AppHomeModel.buyerType === AppHome_Enum.E_BUYER_KMC

    readonly property int climateX: 0
    readonly property int climateY: 1
    readonly property int typeItem: 2
    readonly property int climateSX: 3
    readonly property int climateSY: 4
    readonly property int typeItemS: 5
    readonly property var modelCliOnCase: switch(getCliPositionCase(true)){
                                          case 1: return [615,      507,     "BIG_SS_OFF",     539,     518,    "BIG_SS_ON"]
                                          case 2: return [980,      444,     "BIG_SS_OFF",     700,     491,    "BIG_SS_ON"]
                                          case 3: return [1260,     397,     "BIG_SS_OFF",     861,     464,    "BIG_SS_ON"]
                                          case 4: return [1488,     358,   "SMALL_SS_OFF",    1008,     438,  "SMALL_SS_ON"]
                                          case 5: return [1677,     323,   "SMALL_SS_OFF",    1144,     413,  "SMALL_SS_ON"]
                                          default: return [615,      507,     "BIG_SS_OFF",     539,     518,    "BIG_SS_ON"]
                                              // [climateX, climateY, typeItem, climateSX, climateSY, typeItemS]
                                          }
    readonly property var modelCliOffCase: switch(getCliPositionCase(false)){
                                           case 1: return [615,      507,     "BIG_SS_OFF",     539,     518,    "BIG_SS_ON"]
                                           case 2: return [980,      444,     "BIG_SS_OFF",     700,     491,    "BIG_SS_ON"]
                                           case 3: return [1260,     397,     "BIG_SS_OFF",     861,     464,    "BIG_SS_ON"]
                                           case 4: return [1488,     358,   "SMALL_SS_OFF",    1008,     438,  "SMALL_SS_ON"]
                                           case 5: return [1677,     323,   "SMALL_SS_OFF",    1144,     413,  "SMALL_SS_ON"]
                                           default: return [615,      507,     "BIG_SS_OFF",     539,     518,    "BIG_SS_ON"]
                                               // [climateX, climateY, typeItem, climateSX, climateSY, typeItemS]
                                           }

    property double  nearByStation: if(AppPHEVModel.distanceWidget >= 0)
                                 {
                                     switch(AppPHEVModel.rangeUnit)
                                     {
                                     case APPENUMS.E_UNIT_MILE:
                                         return   AppPHEVModel.distanceWidget.toFixed(1)

                                     case APPENUMS.E_UNIT_YARD:
                                         return AppPHEVModel.distanceWidget.toFixed(0)/1760 //1 mile = 1760 yard

                                     case APPENUMS.E_UNIT_METER:
                                         return (AppPHEVModel.distanceWidget.toFixed(0))/1000

                                     case APPENUMS.E_UNIT_KM:
                                     default:
                                         return AppPHEVModel.distanceWidget.toFixed(1)
                                     }
                                 }else{
                                     return 0
                                 }

    property int  rangeClimateOn: {
        if(AppPHEVModel.dteOffDisp !==1 && distanceToEmpty != 0)
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                return distanceToEmpty.toFixed(0)
            }else
            {
                return ((distanceToEmpty*256.0/412.0)).toFixed(0)
            }
        }
        else
        {
            return 0
        }
    }


    property int  rangeClimateOff: {
        if((AppPHEVModel.dteOffDisp !==1) && ((distanceToEmpty + AppPHEVModel.dteAdd) != 0) && (distanceToEmpty != 0))
        {
            if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
            {
                return ((distanceToEmpty + AppPHEVModel.dteAdd)).toFixed(0)
            }else
            {
                return ((distanceToEmpty + AppPHEVModel.dteAdd)*256.0/412.0).toFixed(0)
            }
        }
        else
        {
            return 0
        }
    }


    property bool climateON: AppPHEVModel.climateSts
    property int  typeClimateCase: dte_Calc ? AppPHEVModel.climateCaseCurrentIndex : getCaseCliamte()
    property int  imageForRoad: dte_Calc ? 0 : getImageRoad()
    /*vlm-70138 and 72485- if ( DTE == 0 ) || ( VCU_AvnDteOnCalcSta == 1 ) || ( VCU_RdySta == 0 ) || (VCU_DteOffDispSta == 1)  DTE shows --- without unit for all Home Screen, EV main, Energy Information.*/
    property bool checkConditionShowDashAndWithoutUnit: AppPHEVModel.dte_Calc || (AppPHEVModel.display_DTE <=0) || (AppPHEVModel.dteOffDisp === 1)

    function getCaseCliamte(){
        var resultCaseClimate
        if( isClimateOn && (nearByStation <= rangeClimateOn) && (rangeClimateOn <= rangeClimateOff)){
            /*1-1.Cli ON  : Near by station < Range(Climate ON) < Range(Climate OFF)*/
            resultCaseClimate = 1
        }else if(isClimateOn && (rangeClimateOn < nearByStation) && (nearByStation <= rangeClimateOff)){
            /*1-2.Cli ON  : Range(Climate ON) < Near by station < Range(Climate OFF)*/
            resultCaseClimate = 2
        }else if(isClimateOn && (rangeClimateOn <= rangeClimateOff) && (rangeClimateOff < nearByStation)){
            /*1-2.Cli ON  : Range(Climate ON) < Range(Climate OFF) < Near by station*/
            resultCaseClimate = 4
        }else if(!isClimateOn && (nearByStation <= rangeClimateOff)){
            /*2-1.Cli OFF : Near by station < Range(Climate ON)*/
            resultCaseClimate = 5
        }else if(!isClimateOn && (rangeClimateOff < nearByStation) && (rangeClimateOff > 0)){
            /*2-1.Cli OFF : Range(Climate ON) < Near by station*/
            resultCaseClimate = 3
        }else {
            /*default*/
            resultCaseClimate = 1
        }
        if (!dte_Calc)
        {
            AppPHEVModel.climateCaseCurrentIndex = resultCaseClimate
        }
        return resultCaseClimate
    }
        function getLocaltinNearByStation()
        {
            var maxRange
            var location
            if((0 < nearByStation) && (nearByStation <= rangeClimateOff)){
                maxRange = rangeClimateOff

            }else if((0 <rangeClimateOff) && (rangeClimateOff < nearByStation)){
                maxRange = nearByStation
            }else  {
                /*default*/
                if(!dte_Calc){
                    AppPHEVModel.stationCaseCurrentIndex = 0
                }
                return 0
            }
            var temp
            if (getCaseCliamte() === 1){
                switch(getImageRoad()){
                case 5:
                    temp = 1.0
                    break
                case 4:
                    temp = 3.0
                    break
                case 3:
                    temp = 5.0
                    break
                case 2:
                    temp = 7.0
                    break
                default:
                    temp = 1.0
                    break
                }
                location = Math.round((nearByStation * temp /rangeClimateOn).toFixed(0))
            }else if(getCaseCliamte() === 2){
                switch(getImageRoad()){
                case 5:
                    temp = 7.0
                    break
                case 4:
                    temp = 5.0
                    break
                case 3:
                    temp = 3.0
                    break
                case 2:
                    temp = 1.0
                    break
                default:
                    temp = 1.0
                    break
                }
                location = Math.round(((nearByStation - rangeClimateOn) * temp /(rangeClimateOff - rangeClimateOn)).toFixed(0)) + (9 - temp)
            }else{
                location = Math.round((nearByStation * 9.0 /maxRange).toFixed(0))
            }
            if(!dte_Calc){
                AppPHEVModel.stationCaseCurrentIndex = location
            }
            return location
        }

        function getImageRoad()
        {
            var order_image
            var ratio = 0
            var ratio_extra = 0
            switch (typeClimateCase)
            {
            case 1:
            case 2:

                if (rangeClimateOff == 0)
                {
                    order_image = 2;
                } else{
                    ratio = Math.round((rangeClimateOn * 4.0/rangeClimateOff).toFixed(0))
                    switch(ratio){
                    case 0:
                        order_image = 6
                        break
                    case 1:
                        order_image = 5
                        break
                    case 2:
                        order_image = 4
                        break
                    case 3:
                        order_image = 3
                        break
                    case 4:
                        order_image = 2
                        break
                    default:
                        order_image = 1
                        break
                    }
                }
                break
            case 3:
                ratio = Math.round((rangeClimateOff * 4.0/nearByStation).toFixed(0))
                switch(ratio){
                case 0:
                    order_image = 16
                    break
                case 1:
                    order_image = 15
                    break
                case 2:
                    order_image = 14
                    break
                case 3:
                    order_image = 13
                    break
                default:
                    order_image = 12
                    break
                }
                break
            case 4:
                ratio = Math.round((rangeClimateOff * 4.0/nearByStation).toFixed(0))
                ratio_extra = Math.round(((rangeClimateOff -rangeClimateOn)*4.0/nearByStation).toFixed(0))
                if (ratio >= 3)
                {
                    switch(ratio_extra)
                    {
                    case 0:
                    case 1:
                        order_image = 17
                         break
                    case 2:
                        order_image = 18
                         break
                    default:
                        order_image = 19
                        break;
                    }
                } else if (ratio >= 2)
                {
                    switch(ratio_extra)
                    {
                    case 0:
                    case 1:
                        order_image = 20
                         break
                    default:
                        order_image = 21
                        break;
                    }
                } else
                {
                    order_image = 22
                }
                break
            default://5
                order_image = 6
                break;
            }
            if(!dte_Calc){
                AppPHEVModel.roadCaseCurrentIndex = order_image
            }
            return order_image
        }
        function convertImage()
        {
            switch(imageForRoad)
            {
            case 0:
                return "5_loading.png"
            case 1:
                return "1_01.png"
            case 2:
                return "1_02.png"
            case 3:
                return "1_03.png"
            case 4:
                return "1_04.png"
            case 5:
                return "1_05.png"
            case 6:
                return "1_06.png"
            case 7:
                return "2_07.png"
            case 8:
                return "2_08.png"
            case 9:
                return "2_09.png"
            case 10:
                return "2_10.png"
            case 11:
                return "2_11.png"
            case 12:
                return "3_12.png"
            case 13:
                return "3_13.png"
            case 14:
                return "3_14.png"
            case 15:
                return "3_15.png"
            case 16:
                return "3_16.png"
            case 17:
                return "4_17.png"
            case 18:
                return "4_18.png"
            case 19:
                return "4_19.png"
            case 20:
                return "4_20.png"
            case 21:
                return "4_21.png"
            case 22:
                return "4_22.png"
            default:
                return "1_06.png"
            }
        }

        function getCliPositionCase(isCliOn)
        {
            switch(imageForRoad)
            {
            case 1:
                return isCliOn ? 1 : 0
            case 2:
                return isCliOn ? 4 : 5
            case 3:
                return isCliOn ? 3 : 5
            case 4:
                return isCliOn ? 2 : 5
            case 5:
                return isCliOn ? 1 : 5
            case 6:
                return isCliOn ? 0 : 5
            case 12:
                return isCliOn ? 0 : 4
            case 13:
                return isCliOn ? 0 : 3
            case 14:
                return isCliOn ? 0 : 2
            case 15:
                return isCliOn ? 0 : 1
            case 16:
                return isCliOn ? 0 : 1
            case 17:
                return isCliOn ? 3 : 4
            case 18:
                return isCliOn ? 2 : 4
            case 19:
                return isCliOn ? 1 : 4
            case 20:
                return isCliOn ? 2 : 3
            case 21:
                return isCliOn ? 1 : 3
            case 22:
                return isCliOn ? 1 : 2
            default:
                return isCliOn ? 1 : 0
            }
        }

        function getIsStationNotWarning()
        {
            switch(typeClimateCase)
            {
            case 1:
                return true
            case 2:
                return false
            case 3:
                return false
            case 4:
                return false
            case 5:
                return true
            default:
                return true
            }
        }

    /******************************************  UI **********************************************/
    QGeneral_ScreenAnimationItem{
        id: animation
        target: content
    }

    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_ELECTRIC_VEHICLE
    }

    QTitleButton {
        id: navi_top_bar_btn
        anchors {
            left: headerMenu.left
            leftMargin: 12
            verticalCenter: headerMenu.verticalCenter
        }
        width: 138
        visible: AppHomeModel.naviSupport
        enabled: AppPHEVModel.isActiveDTE
        isShowNaviIcon: true
        usingBeepSound: true
        onReleased: {
            if(AppPHEVModel.naviExist){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI)
            }else
            {
                AppPHEVModel.popupInfoText = "STR_EV_NAVI_NOT_AVAILABLE"
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
            }
        }

    }

    QTitleButton{
        id: btn_infor_solar_infor
        visible: false//isShowSolarRoof  > do not show Solar Roof in top bar
        usingBeepSound: true
        label: TranslationsModel.STR_EV_SOLAR_ROOF_INFOR
        labelColor: HomeThemeHelper.firstTextPHEVColor
        labelProperty.width: isWideScreen ?  labelProperty.contentWidth : 370
        labelProperty.wrapMode: isWideScreen ?  Text.NoWrap : Text.WordWrap
        labelProperty.font.pixelSize:  30
        width: labelProperty.contentWidth + 40
        anchors {
            left: navi_top_bar_btn.visible ? navi_top_bar_btn.right : headerMenu.left
            leftMargin: navi_top_bar_btn.visible ? 6 : 10
        }
        anchors.verticalCenter: headerMenu.verticalCenter
        onReleased: QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SOLAR_ROOT)

    }


    Q_ThemeImage{
        id: shadowImgline
        themeSource: defineModel.co_bg_title_bar_shadow
        anchors.left: headerMenu.left
        anchors.top: headerMenu.bottom
        width: AppHomeModel.isWideScr?  1920 : 1280
        height: 10
    }

    Item {
        id: content
        x:0
        y:0
        height: parent.height
        width: parent.width



        Q_ThemeImage {
            id: bg
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin:180
            height: sourceSize.height
            width: sourceSize.width
            themeSource:ConstantModel.IMAGE_PROVIDER + (isWideScreen ? "ev/ev_etc_main_case" : "ev/ev_etc_main_c_case" ) + convertImage()
        }


        QHMI_EV_ECO3_MainScreenEnergyInfo{
            id: btn_battery
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin:352
            isNor: checkNorMode === APPENUMS.E_GREEN_BATTERY
            onReleased: {
                AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_BATTERY_STATUS)
                AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
            }

        }


        QText{
            id: id_text_solar
            visible: isShowSolarRoof
            width: 282
            font.pixelSize: 30
            lineHeight: 31
            lineHeightMode: Text.FixedHeight
            maximumLineCount: 2
            wrapMode: Text.WordWrap                 // check again to follow spec
            text: TranslationsModel.STR_EV_SOLAR_ROOF
            horizontalAlignment: Text.AlignHCenter
            anchors.left: parent.left
            anchors.leftMargin: 29
            anchors.top: parent.top
            anchors.topMargin: lineCount === 2 ?  234 - (30/2) : 265 - (30/2) 
        }

        QSolarRootECO3{
            id: solar_roof_panel
            visible: isShowSolarRoof
            lvSolaRoot: AppPHEVModel.solaChargPowerLv
            anchors.left: parent.left
            anchors.leftMargin: 29
            anchors.top: parent.top
            anchors.topMargin: 277
            MouseArea{
                anchors.fill: parent
                onReleased: {
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SOLARROOF)
                    AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_BATTERY_STATUS)
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                    AppPHEVModel.energyInforLeftIndexEco3 = AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_ECO3_ENGERGY_INFOR)
                }
            }
        }

        QButtonAddrStationEco3{
            id: inforStation
            anchors.left: parent.left
            anchors.leftMargin:isWideScreen ? modelCase[btnStationX] : modelCase[btnStationSX]
            anchors.top: parent.top
            anchors.topMargin:  isWideScreen ? modelCase[btnStationY] : modelCase[btnStationSY]
            typeItem:modelCase[btnStationType]
            isNor: getIsStationNotWarning()
            visible: AppHomeModel.naviSupport && !dte_Calc
        }


        QButton{
            id: iconStation
            anchors.left: parent.left
            anchors.leftMargin:isWideScreen ?  modelCase[iconX] : modelCase[iconSX]
            anchors.top: parent.top
            anchors.topMargin:isWideScreen ?  modelCase[iconY] : modelCase[iconSY]

            height: imgStation.height
            width: imgStation.width
            visible: AppHomeModel.naviSupport && !dte_Calc

            Q_ThemeImage{
                id: imgStation
                themeSource:isWideScreen ? (getIsStationNotWarning() ?  (ConstantModel.IMAGE_PROVIDER +  modelCase[iconSource]).replace("@","nor") :  (ConstantModel.IMAGE_PROVIDER +  modelCase[iconSource]).replace("@","war") )
                                         : (getIsStationNotWarning() ? (ConstantModel.IMAGE_PROVIDER + modelCase[iconSourceS]).replace("@","nor") :  (ConstantModel.IMAGE_PROVIDER + modelCase[iconSourceS]).replace("@","war"))
                height: sourceSize.height
                width: sourceSize.width
            }

            onReleased: {
                console.log("[3]logNavi: " + AppPHEVModel.naviExist)
                if(AppPHEVModel.naviExist){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_TO_NAVI_NEAR_BY_STATION)
                }else
                {
                    AppPHEVModel.popupInfoText = "STR_EV_NAVI_NOT_AVAILABLE"
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                }
            }
        }

        Q_ThemeImage {
            id: bg_bottom
            height: sourceSize.height
            width: sourceSize.width
            themeSource: isWideScreen ? defineModel.ev_btn_bottom_bg_w : defineModel.ev_btn_bottom_bg_s
            anchors.top: parent.top
            anchors.topMargin:600
            anchors.left: parent.left
        }

        QHMI_EV_ECO3_MainScreenButtonBottom{
            id:btn_bottom
            checkGuiEco3KMC: isGuiEco3KMC
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.topMargin:600
        }

        QButtonExtend{
            id: btn_setting
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen ? 1804 : 1169
            anchors.top: parent.top
            anchors.topMargin: 611
            icons: [defineModel.ev_btn_main_setting_n, defineModel.ev_btn_main_setting_f, defineModel.ev_btn_main_setting_p, ""]
            onReleased: {
                console.log("EV setting")
                AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVSETTING_SETTING_ICON)
                AppPHEVModel.leftType = APPENUMS.E_EV_SETTING_ECO3
                AppPHEVModel.EVSettingCurrentIndex = 0
                if(AppPHEVModel.isSupportUX30() && AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_EV)
                {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_GOTO_EV_SETTING_IN_SETUP)
                }
                else{
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_GOTO_SCREEN_EV_SETTING_MAIN)
                }
            }
        }


        QButtonClimateOnOffEco3{
            id: climate_on
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen ? modelCliOnCase[climateX] : modelCliOnCase[climateSX]
            anchors.top: parent.top
            anchors.topMargin: isWideScreen ? modelCliOnCase[climateY] : modelCliOnCase[climateSY]
            visible: isClimateOn
            tyleVal: isWideScreen ? modelCliOnCase[typeItem] : modelCliOnCase[typeItemS]
            btnIcon.themeSource: defineModel.ev_ic_climate_on
            btnTextStatusS.text:  TranslationsModel.STR_EV_SCHEDULED_CHARGING_ON
            btnTextDistance.text:                 {
                if( !checkConditionShowDashAndWithoutUnit )
                {
                    if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                    {
                        return distanceToEmpty.toFixed(0)
                    }else
                    {
                        return ((distanceToEmpty*256.0/412.0)).toFixed(0)
                    }
                }
                else
                {
                    return "---"
                }
            }
            btnTextUnit.text:               {
                if(checkConditionShowDashAndWithoutUnit){
                    return ""
                }else if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                {
                    return TranslationsModel.STR_EV_UNIT_KM
                }else
                {
                    return TranslationsModel.STR_EV_UNIT_MILE
                }
            }
            btnTextClolor: HomeThemeHelper.ecoSecondTextEVColor
            checkDistance1000orMore: rangeClimateOn >= 1000  // if climate range >= 1000 , size of text change
        }

        QButtonClimateOnOffEco3{
            id: climate_off
            visible: !dte_Calc
            anchors.left: parent.left
            anchors.leftMargin: isWideScreen ? modelCliOffCase[climateX] :(  (rangeClimateOff >= 1000) && ( (typeClimateCase === 1) || (typeClimateCase === 2) || (typeClimateCase === 5))  )  ?  1110  : modelCliOffCase[climateSX]   // request IU team change is 1110, not 1116
            anchors.top: parent.top
            anchors.topMargin: isWideScreen ? modelCliOffCase[climateY] :  modelCliOffCase[climateSY]
            tyleVal: isWideScreen ? modelCliOffCase[typeItem] : modelCliOffCase[typeItemS]
            btnIcon.themeSource: defineModel.ev_ic_climate_off
            btnTextStatusS.text:  TranslationsModel.STR_EV_SCHEDULED_CHARGING_OFF
            btnTextDistance.text:{
                if(!checkConditionShowDashAndWithoutUnit)
                {
                    if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                    {
                        return ((distanceToEmpty + AppPHEVModel.dteAdd)).toFixed(0)
                    }else
                    {
                        return ((distanceToEmpty + AppPHEVModel.dteAdd)*256.0/412.0).toFixed(0)
                    }
                }
                else
                {
                    return "---"
                }
            }
            btnTextUnit.text: {
                if(checkConditionShowDashAndWithoutUnit){
                    return ""
                }else if(AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_MILE && AppPHEVModel.rangeUnit !== APPENUMS.E_UNIT_YARD)
                {
                    return TranslationsModel.STR_EV_UNIT_KM
                }else
                {
                    return TranslationsModel.STR_EV_UNIT_MILE
                }
            }
            btnTextClolor: HomeThemeHelper.ecoFirstTextEVColor
        }

        QEv_IconAnimationLoading{
            id: loadingIcon
            anchors.top: parent.top
            anchors.topMargin: 333
            anchors.leftMargin: isWideScreen ? 903 : 582
            anchors.left: parent.left
            sourceImg: defineModel.img_loading
            visible: dte_Calc
        }
    }



    Component.onCompleted: {
        animation.startAnimation()
        console.log("ev_main onCompleted!")
        AppHomeModel.listOptMenu = Qt.binding(function(){return AppHomeModel.naviSupport ? [
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_CHARGING_STATIONS      , label: TranslationsModel.STR_HOME_CHARGING_STATION_AU     , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]
                                                                                         :[
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF               , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_INFORMATION     , label: TranslationsModel.STR_EV_ENERGY_INFORMATION        , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_EV_SETTINGS               , label: TranslationsModel.STR_EV_EV_SETTINGS               , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_MANUAL                    , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true},
                                                                                               {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN              , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true}
                                                                                           ]})
    }
}
