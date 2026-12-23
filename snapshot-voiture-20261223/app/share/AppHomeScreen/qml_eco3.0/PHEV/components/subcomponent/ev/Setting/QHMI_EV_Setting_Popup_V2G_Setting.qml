import "../../../common"
import "../../../common/ev"
import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0

Item{
    id: curr_popup
    width: 1260
    height: 470
    property int template: 0
    ListModel {
        id: mod
    }

    function createModel()
    {
        mod.clear()
        mod.append({name:TranslationsModel.STR_EV_ECO_SCHEDULED_DISCHARGING, content:TranslationsModel.STR_EV_ECO_SCHEDUELED_TRANSFER_GUIDE})
        mod.append({name:TranslationsModel.STR_EV_ECO_DYNAMIC_DISCHARGING, content:TranslationsModel.STR_EV_ECO_DYNAMIC_TRANSFER_GUIDE})

    }

    QEVListViewRadioButton{
        id: lsv
        height: 282
        width: 1260
        anchors.left: parent.left
        anchors.leftMargin: 0
        interactive: false
        model: mod
        clip: true
        itemSelected: setItemSelected(AppPHEVModel.vcmsV2G)
        delegate: QButton {
            id: idDelegate
            height: (contentText.lineCount === 2) ? 141 : 108
            width: 1260
            usingBeepSound: true
            Q_ThemeImage{
                id: idImg
                anchors.horizontalCenter: parent.horizontalCenter
                themeSource: {
                     if( mousePressed || mousePresseLong )
                     {
                         return (contentText.lineCount === 2) ? defineModel.co_btn_bg_list_141_p : defineModel.co_btn_bg_list_108_p
                     }else if(lsv.currentIndex === index){
                        return (contentText.lineCount === 2) ? defineModel.co_btn_bg_list_141_sf : defineModel.co_btn_bg_list_108_sf
                     }else
                         return ""
                }
                height: idDelegate.height
                width: 1254 // 1260 btn when press overide line right and left popup
            }


            Q_ThemeImage{
                id: imgbtn
                themeSource: ConstantModel.IMAGE_PROVIDER  +  "general/co_btn_radio"  +(lsv.currentIndex === index? "_on" : "_off") + (mousePressed || mousePresseLong ? "_p.png" : "_n.png")
                height: sourceSize.height
                width: sourceSize.width
                anchors.left: idDelegate.left
                anchors.leftMargin: 30
                anchors.top: idDelegate.top
            }

            QText{
                id: title
                text: name
                font.pixelSize: ConstantModel.FONT_SIZE_39
                width: 1116
                color:HomeThemeHelper.normalTextEVColor
                anchors.verticalCenter: imgbtn.verticalCenter
                anchors.left: imgbtn.right
                anchors.leftMargin: 12
            }

            QText{
                id: contentText
                text: content
                font.pixelSize: ConstantModel.FONT_SIZE_33
                width: 1116
                color:HomeThemeHelper.fifthTextPHEVColor
                anchors.top: idDelegate.top
                anchors.topMargin: 62
                anchors.left: title.left
            }

            onReleased: {
                 lsv.currentIndex = index
                lsv.signalItemSelected(index)
            }

        }

        onSignalItemSelected:{
            AppPHEVModel.currentRadioList = index+1
            if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_V2G, index+1);
            }
        }
        onCurrentIndexChanged: {
            AppPHEVModel.currentRadioList = convertIndexToCurrentRadio(lsv.currentIndex)
            if(AppPHEVModel.popupCtrl === APPENUMS.E_POPUP_V2G_SETTING){
                AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_V2G, AppPHEVModel.currentRadioList);
            }
        }
    }

    function setItemSelected(data){
           switch(data){
           case 0: return 0
           case 1: return 0
           case 2: return 1
           default:return 0
           }
    }

    function convertIndexToCurrentRadio(data){
           switch(data){
           case 0: return 1
           case 1: return 2
           default : return 1
           }
    }



    Component.onCompleted: {
        AppPHEVModel.clearTempSettings()
        createModel()
        lsv.resetFocus()
        AppPHEVModel.currentRadioList = (AppPHEVModel.vcmsV2G !== 1 && AppPHEVModel.vcmsV2G !== 2) ? 1 : AppPHEVModel.vcmsV2G
        AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_V2G, AppPHEVModel.currentRadioList);

    }
}
