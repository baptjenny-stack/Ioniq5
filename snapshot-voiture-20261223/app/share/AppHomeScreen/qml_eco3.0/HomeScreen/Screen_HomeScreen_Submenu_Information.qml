import QtQuick 2.0
import QtGraphicalEffects 1.0

import "../"
import "../component/MyMenuComponent"
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

QRootScreen {
    id: root
    anchors.left: parent.left
    anchors.leftMargin: (AppHomeModel.usingRHD) ? (640): (0)
    y: 0
    width: AppHomeModel.isWideScr ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT
    property string _prefixImg: defineModel.prefixImg99
    property string _prefixOtherImg: defineModel.prefixImgHome
    property int _GROUP_FOCUSING: 0
    isEnable: !AppHomeModel.sysPopupShowing
    property bool isWide: AppHomeModel.isWideScr

    Rectangle{
        color: "black"
        anchors.fill: parent
        z: -1
    }

    Q_ThemeImage {
        anchors.bottom: parent.bottom
        id: home_bg_image
        themeSource: AppHomeModel.isWideScr? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            console.log("[3] Click out area")
        }
    }

    QMenuBarSubmenu{
        id: headerMenu
        y: 90
        title: AppHomeModel.region === AppHome_Enum.E_CountryVariantAustralia? TranslationsModel.STR_HOME_INFORMATION :
                                                                               (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC? TranslationsModel.STR_HOME_HYUNDAI_LIVE : TranslationsModel.STR_HOME_KIA_LIVE)
        menuIconSource: AppHomeModel.region === AppHome_Enum.E_CountryVariantAustralia? defineModel.home_ic_information : defineModel.home_ic_live
        editVisible: false
    }

    QMainScreenAnimation{
        id: right_left_animation
        positionTarget: contentArea
        opacityTarget: contentArea
    }

    Item{
        id: contentArea
        anchors.fill: parent
        GridView {
            id: mainGridItemMenu
            x: 0
            y: parent.width == ConstantModel.SCREEN_WIDTH && gridItemMenuModel.count > 4? 180 : 305
            height: parent.width == ConstantModel.SCREEN_WIDTH && gridItemMenuModel.count > 4? 498 : 249 //249 * 2 : 249
            width: parent.width == ConstantModel.SCREEN_WIDTH && gridItemMenuModel.count > 4? 1224 : gridItemMenuModel.count * 306
            anchors.horizontalCenter: parent.horizontalCenter
            cellWidth: 306
            cellHeight: 249
            model: gridItemMenuModel
            interactive: AppHomeModel.isWideScr ? (gridItemMenuModel.count > 12? true : false)
                                                                          : (gridItemMenuModel.count > 8? true : false)
            delegate: Item {
                id: item
                width: mainGridItemMenu.cellWidth
                height: mainGridItemMenu.cellHeight
                QHomeItem {
                    id: gridItemMenuDelegate
                    property bool atPressState: true
                    width: item.width
                    height: item.height
                    parent: mainGridItemMenu
                    x_icon: 104
                    y_icon: 51
                    y_recText: 168 //51 + 137 - 39/2
                    x: item.x
                    y: item.y
                    icoPressed: gridAreaMenu.pressed && gridAreaMenu.containsMouse && gridItemMenuDelegate.atPressState && !tonedown
                    icoDim: tonedown
                    iconSource: [_prefixImg + iconN, _prefixOtherImg + iconP, _prefixImg + iconF,_prefixImg + iconD]
                    fontKiaColor: tonedown ? "Gray" : HomeThemeHelper.normalTextColor
                    itemKiaName: TranslationsModel.getDefineLocalize(label) + AppHomeModel.textUpdate
                    lineRVisible: false
                    lineLVisible: false
                    QEnlargedMouseArea {
                        id: gridAreaMenu
                        hoverEnabled: true
                        preventStealing : false
                        visible: !tonedown

                        widthLeftMultiple:  index == 0 || (!isWide && index == 4) ? 1.5 : 1.0
                        widthRightMultiple: (index == (gridItemMenuModel.count - 1) && (isWide || gridItemMenuModel.count <= 4)) || (!isWide && index == 3)  ? 1.5 : 1.0
                        heightTopMultiple: (isWide || index < 4) || gridItemMenuModel.count <= 4 ? 1.5 : 1.0
                        heightBottomMultiple: (isWide || index >= 4) || gridItemMenuModel.count <= 4 ? 1.5 : 1.0

                        onPressed: {
                            gridItemMenuDelegate.atPressState = true
                        }

                        onCanceled: {
                            gridItemMenuDelegate.atPressState = false
                        }

                        onExited: {
                            gridItemMenuDelegate.atPressState = false
                        }

                        onReleased: {
                            if(gridItemMenuDelegate.atPressState) {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_SUBMENU_INFORMATION_ITEMCLICKED, itemID)
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                gridItemMenuDelegate.atPressState = false
                            }
                        }
                    }
                }
            }
        }
    }
    ListModel {
        id: gridItemMenuModel
        Component.onCompleted: {
            var listPage = AppHomeModel.listSubmenuInfor;
            gridItemMenuModel.clear()
            for(var i = 0; i < AppHomeModel.listSubmenuInfor.length; i++){
                gridItemMenuModel.append({ "label"     : listPage[i].label,
                                           "itemID"    : listPage[i].itemID,
                                           "iconN"     : listPage[i].iconN,
                                           "iconF"     : listPage[i].iconF,
                                           "iconP"     : listPage[i].iconP,
                                           "iconD"     : listPage[i].iconD,
                                           "tonedown"  : listPage[i].tonedown })
            }
        }
    }

    Component.onCompleted: {
        var temp = AppHomeModel.region === AppHome_Enum.E_CountryVariantAustralia? TranslationsModel.STR_HOME_INFORMATION :
                                                                                   (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC? TranslationsModel.STR_HOME_HYUNDAI_LIVE : TranslationsModel.STR_HOME_KIA_LIVE)
        right_left_animation.startAnimation()
        AppHomeModel.screenNotSupportSS = true
        AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                             {indexOptItem: AppHome_Enum.E_OPT_DISPLAY_OFF,  label: TranslationsModel.STR_HOME_TITLE_DIS_OFF, isItemSelect: false, isEnabled: !AppHomeModel.sosStatus},
                                                             {indexOptItem: AppHome_Enum.E_OPT_MANUAL,       label: TranslationsModel.STR_HOME_MANUAL + " > " + temp,
                                                                                                             isItemSelect: false, isEnabled: !AppHomeModel.sosStatus}]})
        if(AppHomeModel.isOnScrShowing)
        {
            AppHomeModel.isOnScrShowing = false
        }       
    }

    Connections {
        target: AppHomeModel
        onEnableStateOfInforListChanged: {
            console.log("[3] ThanhDV10 updated")
            var listPage = AppHomeModel.listSubmenuInfor;
            gridItemMenuModel.clear()
            for(var i = 0; i < AppHomeModel.listSubmenuInfor.length; i++){
                gridItemMenuModel.append({ "label"     : listPage[i].label,
                                             "itemID"    : listPage[i].itemID,
                                             "iconN"     : listPage[i].iconN,
                                             "iconF"     : listPage[i].iconF,
                                             "iconP"     : listPage[i].iconP,
                                             "iconD"     : listPage[i].iconD,
                                             "tonedown"  : listPage[i].tonedown })
            }
        }
    }
}
