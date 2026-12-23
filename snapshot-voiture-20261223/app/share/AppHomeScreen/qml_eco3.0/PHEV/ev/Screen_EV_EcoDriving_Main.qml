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


    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    //****************************************** TopBar ******************************************
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_ECO_DRIVING
    }
    
    
    Q_ThemeImage{
         id: shadowImgline
         themeSource: defineModel.co_bg_title_bar_shadow
         anchors.left: headerMenu.left
         anchors.top: headerMenu.bottom
         width: AppHomeModel.isWideScr?  1920 : 1280
         height: 10
         z: 1 //issue HKGENVW-70526 title line bur => put layer of line hight than shadow ListView left and right
    }
    QGeneral_ScreenAnimationItem{
        id: animation
        target: contentArea // target for running annimation right to left
    }

    Item{
       id: contentArea
       anchors.fill: parent



        QTextEco3_double{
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
            height: 447
            width: 1714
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
                width: isWideScreen ? 1714 : 1075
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
                        if (APPENUMS.E_LANGUAGE_KO === AppPHEVModel.curLanguage && modelData.dateTxt !== "STR_EV_NO_GPS_INFO" )
                        {
                            TranslationsModel.getDefineLocalize(Qt.formatDate(modelData.dateTxt, "yyyy. M. d."))
                        }
                        else {
                            TranslationsModel.getDefineLocalize(modelData.dateTxt)
                        }
                    }
                    range:
                    {
                        if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH || AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM )
                        {
                            return modelData.rangeTxt.toFixed(0)
                        }else
                        {
                            return (modelData.rangeTxt*256.0/412.0).toFixed(0)
                        }
                    }
                }
            }

            Q_HorizontalScrollBar_Eco3 {
                id: scrollbar
                height: 11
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
                visible: isWideScreen ? (rootLsv.count > 10) : (rootLsv.count > 6)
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
            anchors.leftMargin: isWideScreen ? 1656 : 1017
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

    }

    QText{
        id: noHistory
        visible: rootLsv.count === 0
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 90
        anchors.horizontalCenter: headerMenu.horizontalCenter
        width: 573
        height: parent.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeight: 45
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: HomeThemeHelper.normalTextEVColor
        text: TranslationsModel.STR_EV_NO_INFORMATION
    }
    Component.onCompleted: {
        animation.startAnimation()
        console.log("ev_ecodriving_main onCompleted!")
        AppHomeModel.listOptMenu  =  Qt.binding(function(){return [
                                        {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV , isItemSelect: false, isEnabled: true},
                                        {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                     ]})
    }
}
