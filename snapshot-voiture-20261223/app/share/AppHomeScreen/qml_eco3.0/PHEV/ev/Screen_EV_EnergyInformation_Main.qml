import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../components/common"
import "../components/common/ev"
import "../components/subcomponent/ev/Setting"


QRootScreen {
    id: root
    width: DEVICE_WIDTH
    height: DEVICE_HEIGHT
    focus: isOnTop

    property bool isWideScreen: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH

    //background
    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    //Top bar
    QMenuBarSubmenuCenter{
        id: headerMenu
        y: ConstantModel.MENU_BAR_Y
        title: TranslationsModel.STR_EV_ENERGY_INFORMATION
    }

    Q_ThemeImage{
        id: shadowImgline
        themeSource: defineModel.co_bg_title_bar_shadow
        anchors.left: headerMenu.left
        anchors.top: headerMenu.bottom
        width: AppHomeModel.isWideScr?  1920 : 1280
        height: 10
        z: 10
    }

    //Left menu
    Item {
        id: leftMenu
        y: 180
        width: 375
        height: 540
        anchors.left: parent.left
        visible: root.isWideScreen
        Q_ThemeImage{
            id: co_bg_list_tabline
            themeSource: defineModel.co_bg_list_tabline
            x: 373
        }
        ListView{
            id: lsv
            readonly property int delegateHeight: 108
            anchors.top: parent.top
            width: 375
            height: delegateHeight*5
            snapMode: ListView.SnapToItem; clip: true
            model: AppPHEVModel.energyInfor_Eco3_Model
            cacheBuffer: delegateHeight*lsv.count           // no funtion lsvCount()
            boundsBehavior: lsv.contentHeight <= ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT ? Flickable.StopAtBounds : Flickable.DragAndOvershootBounds
            delegate:
                QEVDelegateLeft{
                id: delegateID
                btnWidth: 373
                anchors.left: parent.left; anchors.leftMargin: 0
                height: 108
//                visible: ((AppPHEVModel.leftType === APPENUMS.E_EV_SETTING_ECO3)
//                          && ((index === 2 && (!AppPHEVModel.winterModeAvailable))
//                          || ((index === 3) && !utilityAvaiable))) ? false : true
                lineTopVisible: index === 0
                lineVisible: true
                //forceFocus: getMyMenuCommand() === index && rootContainLeft.focus && (!AppPHEVModel.optMenuShow)
                visible: model.modelData.itemVisible
                dlgLabel: TranslationsModel.getDefineLocalize(model.modelData.label) + AppHomeModel.textUpdate
                isSelected: AppPHEVModel.energyInforLeftIndexEco3 == index
                mouseEnable: true
                onHeightChanged: {
                    if(!visible) height = 0;
                }

                onReleased: {
                    switch(index){
                    case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION:
                        if(AppPHEVModel.vcuEvReady)
                        {
                            lsv.currentIndex = index
                            AppPHEVModel.energyInforLeftIndexEco3 = index
                            AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_ELECTRICITY_USE)
                        }else
                        {
                            AppPHEVModel.popupInfoText = "STR_EV_USE_FEATURE_AFTER_START"
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_INFO)
                        }
                        break
                    case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF:
                        lsv.currentIndex = index
                        AppPHEVModel.energyInforLeftIndexEco3 = index
                        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_SOLARROOF)
                        break
                    case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS:
                        lsv.currentIndex = index
                        AppPHEVModel.energyInforLeftIndexEco3 = index
                        break
                    case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY:
                        lsv.currentIndex = index
                        AppPHEVModel.energyInforLeftIndexEco3 = index
                        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_EVECONOMY_HISTORY)
                        break
                    default:
                        lsv.currentIndex = index
                        AppPHEVModel.energyInforLeftIndexEco3 = index
                        break
                    }
                }
            }

            onCurrentIndexChanged: {
//                if(lsv.currentIndex >= 0)
//                    rootContainLeft.containSource = getContainSource(lsv.model[lsv.currentIndex].qmlSource)//requestRightContain(lsv.model[lsv.currentIndex].qmlSource)
//                lsv.positionViewAtIndex(lsv.currentIndex, ListView.Contain)
            }
        }

        Q_StraightScrollBar {
            id: scrollbar
            anchors {
                top: lsv.top
                right: lsv.right
            }
            z: 10
            heightSet: ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
            listContentY:lsv.contentY
            listContentHeight:lsv.contentHeight
            listHeight: lsv.height
            visible: lsv.contentHeight > ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT
        }
    }


    Item {
        id: rightContents
        height: parent.height
        width: root.isWideScreen ? 1545 : 1280
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: root.isWideScreen ? 375 : 0
        Loader{
            id: loaderComp
            height: parent.height
            width: parent.width
            anchors {
                horizontalCenter: parent.horizontalCenter
            }
            source: getRightContentsSource()
        }
    }

    function getRightContentsSource(){
        switch(AppPHEVModel.energyInforLeftIndexEco3){
        case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS:
            return "../../PHEV/ev/Screen_EV_EnergyInfo_Eco3.qml"
        case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF:
            return "../../PHEV/ev/Screen_EV_SolarRoot_Eco3.qml"
        case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION:
            return "../../PHEV/components/subcomponent/ev/EnergyInformation/QHMI_EV_EnergyInfo_EnergyConsumption_Eco3.qml"
        case AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY:
            return "../../PHEV/ev/Screen_EV_EcoDriving_Eco3.qml"
        default:
            return "../../PHEV/ev/Screen_EV_EnergyInfo_Eco3.qml"
        }
    }

    Connections {
        target: AppPHEVModel
        onEnergyInforLeftIndexEco3Changed: {
            AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                                 {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF                       , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_BATTERY_STATUS                 , label: TranslationsModel.STR_EV_BATTERY_STATUS            , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_SOLAR_ROOF                     , label: TranslationsModel.STR_EV_SOLAR_ROOF                , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF && AppPHEVModel.solaInstallSig == 1},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION             , label: TranslationsModel.STR_EV_ELECTROCITY_USE           , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION_HISTORY     , label: TranslationsModel.STR_EV_HISTORY_NO_HYPEN          , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_MANUAL                            , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN                      , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true, isVisible: true}
                                                             ]})
        }
        onSolaInstallSigChanged: {
            AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                                 {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF                       , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_BATTERY_STATUS                 , label: TranslationsModel.STR_EV_BATTERY_STATUS            , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_SOLAR_ROOF                     , label: TranslationsModel.STR_EV_SOLAR_ROOF                , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF && AppPHEVModel.solaInstallSig == 1},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION             , label: TranslationsModel.STR_EV_ELECTROCITY_USE           , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION_HISTORY     , label: TranslationsModel.STR_EV_HISTORY_NO_HYPEN      , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_MANUAL                            , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN                      , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true, isVisible: true}
                                                             ]})
        }
    }

    Component.onCompleted: {
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF                       , label: TranslationsModel.STR_HOME_TITLE_DIS_OFF           , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_EV_BATTERY_STATUS                 , label: TranslationsModel.STR_EV_BATTERY_STATUS            , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_BATTERY_STATUS},
                                                             {indexOptItem: AppHome_Enum.E_OPT_EV_SOLAR_ROOF                     , label: TranslationsModel.STR_EV_SOLAR_ROOF                , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_SOLAR_ROOF && AppPHEVModel.solaInstallSig == 1},
                                                             {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION             , label: TranslationsModel.STR_EV_ELECTROCITY_USE           , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_ENERGY_CONSUMPTION},
                                                             {indexOptItem: AppHome_Enum.E_OPT_EV_ENERGY_CONSUMPTION_HISTORY     , label: TranslationsModel.STR_EV_HISTORY_NO_HYPEN          , isItemSelect: false   , isEnabled: true, isVisible: AppPHEVModel.energyInforLeftIndexEco3 != AppHome_Enum.E_EV_ECO3_ENERGY_INFO_FUEL_ECONOMY_HISTORY},
                                                             {indexOptItem: AppHome_Enum.E_OPT_MANUAL                            , label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV                  , isItemSelect: false   , isEnabled: true, isVisible: true},
                                                             {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN                      , label: TranslationsModel.STR_HOME_SPLIT_SCREEN            , isItemSelect: true    , isEnabled: true, isVisible: true}
                                                         ]})
    }
}
