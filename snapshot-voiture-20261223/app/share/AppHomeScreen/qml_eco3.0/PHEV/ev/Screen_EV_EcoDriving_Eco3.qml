import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/common/ev"
import "../components/subcomponent/ev/Setting"


QRootScreen {
    /********************************************************************************************
      ID
      *******************************************************************************************/
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    focus: isOnTop
    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    Item{
       id: contentArea
       width: isWideScreen ? 1545 : 1281
       height: parent.height
       anchors.centerIn: parent
       QTextEco3_double {
            id: currently
            anchors.left: parent.left
            anchors.leftMargin:(unitProperty.contentWidth <= 100)? 81 : 61 //when unit is kWh/100km will overlap with listview
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 437
            colorUnit:  HomeThemeHelper.ecoThirdTextEVColor
            widthValue: 0
            widthUnit: 95
            spacing: 0
            fontSizeUnit: 24
            unitProperty.wrapMode: Text.NoWrap
            offset:0
            unit: AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH ? TranslationsModel.STR_EV_KM_KWH :
                                                                                                AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM ? TranslationsModel.STR_EV_KWH_KM : TranslationsModel.STR_EV_MI_KWH
        }

        Item{
            id: lsvContent
            height: 447
            width: isWideScreen ? 1339 : 1075 //parent.width - 206
            anchors.left: parent.left
            anchors.leftMargin: 206
            anchors.top: parent.top
            anchors.topMargin: 273
            clip: true
            visible: rootLsv.count != 0
            QListView{
                id: rootLsv
                /*************************** PROPERTIES  ***************************/
                orientation: ListView.Horizontal
                property int isInteractive: (rootLsv.count > 10)? true : false
//                property int itemSelected: 0
//                property int btnHeight: 172
//                property bool isLoading: false
//                property bool isLoadingAll: false
                /*************************** SIGNALS  ***************************/
//                signal signalItemSelected(var index)
//                signal deleteButtonRelease(var index)
                /*************************** PROPERTIES  UI ***************************/
                width: parent.width
                height: 427
                clip: false
                snapMode: ListView.SnapOneItem

                //interactive: isInteractive
                //currentIndex: 0
                model: AppPHEVModel.ecodrivingHistory
                //numberItemInview: Math.min(10, rootLsv.count)
                boundsBehavior: Flickable.StopAtBounds//( rootLsv.count <= 10) ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds

                /*************************** DELEGATE UI ***************************/

                delegate: QGrap2colum_Eco3{

                    max_value: switch(AppPHEVModel.unitForDrivingHistory)   //EV : km/Kwh(0-15) : KWh/100km(0-30) : Mile/KWh(US)(0-10) : Mile/KWh(UK)(0-10)
                               {
                               case  APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH: return 15
                               case  APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM: return 30
                               default: return 10
                               }

                    economy_value: {
                        if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH)
                        {
                            return modelData.avgTxt >= 100 ? modelData.avgTxt.toFixed(0) : modelData.avgTxt.toFixed(1)
                        }else if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM)
                        {
                            return 100/modelData.avgTxt >= 100 ? (100/modelData.avgTxt).toFixed(0) : (100/modelData.avgTxt).toFixed(1)
                        }else
                        {
                            return modelData.avgTxt*256.0/412.0 >= 100 ? (modelData.avgTxt*256.0/412.0).toFixed(0) : (modelData.avgTxt*256.0/412.0).toFixed(1)
                        }
                    }
                    date:
                    {
                        if(modelData.dateTxt === "STR_EV_NO_GPS_INFO"){
                           TranslationsModel.getDefineLocalize(modelData.dateTxt)
                        }
                        else {
                            switch(AppPHEVModel.curLanguage)
                            {
                            case APPENUMS.E_LANGUAGE_SLOVENIAN :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "d. M. yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_FN :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "d.M.yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_RU :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "d.MM.yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_DA :
                            case APPENUMS.E_LANGUAGE_CS :
                            case APPENUMS.E_LANGUAGE_DE :
                            case APPENUMS.E_LANGUAGE_PL :
                            case APPENUMS.E_LANGUAGE_RO :
                            case APPENUMS.E_LANGUAGE_SK :
                            case APPENUMS.E_LANGUAGE_ES :
                            case APPENUMS.E_LANGUAGE_TR :
                            case APPENUMS.E_LANGUAGE_UKRAINIAN :
                            case APPENUMS.E_LANGUAGE_NR :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd.MM.yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_BG :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd.MM.yyyy") + " г.");
                                break;
                            case APPENUMS.E_LANGUAGE_HR :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd.MM.yyyy."));
                                break;
                            case APPENUMS.E_LANGUAGE_EN_UK :
                            case APPENUMS.E_LANGUAGE_FR :
                            case APPENUMS.E_LANGUAGE_GREEK :
                            case APPENUMS.E_LANGUAGE_IT :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd/MM/yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_NL :
                            case APPENUMS.E_LANGUAGE_PT :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd-MM-yyyy"));
                                break;
                            case APPENUMS.E_LANGUAGE_HU :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy. MM. dd"));
                                break;
                            case APPENUMS.E_LANGUAGE_SV :
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy-MM-dd"));
                                break;
                            case APPENUMS.E_LANGUAGE_KO:
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy. M. d."));
                                break;
                            case APPENUMS.E_LANGUAGE_CN_TC:
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy. M. d"));
                                break;
                            default:
                                TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "dd/MM/yyyy"));
                            }
                        }
                    }
                    range:
                    {
                        if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH || AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM )
                        {
                            return modelData.rangeTxt.toFixed(0)
                        }else
                        {
                            return Math.floor(modelData.rangeTxt*256.0/412.0)
                        }
                    }
                }
            }

            Q_HorizontalScrollBar_Eco3 {
                id: scrollbar
                height: 11
                width: lsvContent.width
                anchors {
                    top: rootLsv.bottom
                    topMargin: 3
                    left: rootLsv.left
                    leftMargin:  13
                }
                z: 10
                listContentX:rootLsv.contentX
                listContentWidth: rootLsv.contentWidth
                listWidth: rootLsv.width
                visible: rootLsv.contentWidth > lsvContent.width
            }
        }



        Q_ThemeImage{
            id: eco_driving_line_02
            themeSource: defineModel.ev_etc_eco_driving_line_02
            height: sourceSize.height
            width: sourceSize.width
            anchors.left: parent.left
            anchors.leftMargin: 206
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 120
        }
        Q_ThemeImage{
            id: graph_shadow
            themeSource: defineModel.ev_bg_graph_shadow
            height: 540
            width: 264
            anchors.left: parent.left
            anchors.leftMargin: root.isWideScreen ? 1281 : 1017
            anchors.bottom: parent.bottom
            visible: (rootLsv.contentX + rootLsv.width) <= (rootLsv.contentWidth - 171)   //171 is width of dalegate of ListView
        }

        Q_ThemeImage{
            id: graph_shadow_01
            themeSource: defineModel.ev_bg_graph_shadow_01
            height: 540
            width: 264
            anchors.left: parent.left
            anchors.leftMargin: 206
            anchors.bottom: parent.bottom
            visible: rootLsv.contentX > 171  //171 is width of dalegate of listView
        }

        QEVEco3Item{
            id: ev_economy
            anchors.left:  parent.left
            anchors.leftMargin: 40
            anchors.top: parent.top
            anchors.topMargin: 195
            name: TranslationsModel.STR_EV_ECO_EV_ECONOMY
            widthtext: (nameProperties.contentWidth > 210) ? nameProperties.contentWidth: 210
            nameProperties.wrapMode: Text.NoWrap
            iconImg: defineModel.ev_ic_ev_economy
            percent: AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH ? TranslationsModel.STR_EV_KM_KWH :
                                                                                                   AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM ? TranslationsModel.STR_EV_KWH_KM : TranslationsModel.STR_EV_MI_KWH
            colortext: HomeThemeHelper.ecoThirdTextEVColor
        }

        QText{
            id: noHistory
            visible: rootLsv.count === 0
            anchors {
                verticalCenter: parent.top
                verticalCenterOffset: isWideScreen ? 435 : 437 //437=180+94+326/2
                right: parent.right
                rightMargin: 75
            }
            width: isWideScreen ? 1189 : 923
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            lineHeight: 45
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
            color: HomeThemeHelper.normalTextEVColor
            text: TranslationsModel.STR_EV_NO_INFORMATION
        }

    }

        Component.onCompleted: {
        console.log("ev_ecodriving_main onCompleted!")
    }
}

