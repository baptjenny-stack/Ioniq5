import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id : root
    height : 540
    width : 905

    //********************************PROPERTY**********************************
    property bool isCheck: true
    property bool checkMouseArea: false

    /********************************FUNCTION***********************************/
    function getSource(){

        if((linetab.mousePressed || linetab.mousePresseLong) && !isExit && AppPHEVModel.batteryConditionMode)
            return defineModel.co_btn_check_on_p
        else if(AppPHEVModel.batteryConditionMode)
            return defineModel.co_btn_check_on_n
        else if((linetab.mousePressed || linetab.mousePresseLong) && !isExit && !AppPHEVModel.batteryConditionMode)
            return defineModel.co_btn_check_off_p
        else if(!AppPHEVModel.batteryConditionMode)
            return defineModel.co_btn_check_off_n
    }

    property bool isExit: linetab.isExit

    QHorizontalListButton{
        leftImages:[defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_s, defineModel.co_btn_bg_list_108_p]
        id : linetab
        anchors.top: parent.top
        height: 108
        btnWidth: 905
        focus: root.focus
        usingBeepSound: true

        Q_ThemeImage {
            id: btnCheckBox
            anchors.left: parent.left
            anchors.leftMargin: 33
            anchors.top: parent.top
            anchors.topMargin: 23
            themeSource: getSource()
        }

//        QEv_IconAnimationLoading{
//            id: loadingIcon
//            anchors.centerIn: btnCheckBox
//            visible: false
//        }

        onReleased: {
            console.log("onReleasedButton")
            AppPHEVModel.addTempSettings(APPENUMS.E_SETTING_BATTERY_CONDITION_MODE, AppPHEVModel.batteryConditionMode ? 1 : 2);
            AppPHEVModel.currentAction = APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM;
            AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_NONE
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_PROCESS_POPUP_SCREEN_YES, AppPHEVModel.popupCtrl)
//            loadingIcon.visible = true
//            btnCheckBox.visible = false
            root.checkMouseArea = true
        }

        function finishCurrentAction(){
            switch(AppPHEVModel.currentAction)
            {
               case APPENUMS.E_USER_ACTION_SAVE_SETTINGS_MICOM:
                   if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_OK){
                   }
                   else if(AppPHEVModel.currentActionResult === APPENUMS.E_ACTION_RESULT_FAIL){
                       QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_KO)
                   }
                   break

               default:
                   break
            }
        }

        Connections{
            target: AppPHEVModel
            onCurrentActionCompleted:{
                console.log("4 onCurrentActionCompleted: ",result)
                // hide loading popup
                //QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HIDE_POPUP_LOADING)
//                loadingIcon.visible = false
//                btnCheckBox.visible = true
                root.checkMouseArea = false
                linetab.finishCurrentAction()
            }

        }


        QText {
            id : textCheckBox
            anchors.left: btnCheckBox.right
            anchors.leftMargin: 12
            anchors.verticalCenter: btnCheckBox.verticalCenter
            width: 767
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: ConstantModel.FONT_SIZE_39
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            text : TranslationsModel.STR_EV_BATTERY_CONDITIONING_MODE
            font.pixelSize: ConstantModel.FONT_SIZE_39
            color: linetab.state === 2 ? HomeThemeHelper.pressTextEVColor : HomeThemeHelper.normalTextEVColor
            opacity: linetab.mouseEnable ? 1 : 0.2
        }

        MouseArea
        {
            anchors.fill: parent
            enabled: root.checkMouseArea
        }
    }
    Q_ThemeImage{
        id: line
        anchors.left: linetab.left
        anchors.bottom: linetab.bottom
        themeSource: defineModel.co_bg_list_line_c
        height: sourceSize.height
        width: sourceSize.width
    }

    QText {
        id : textDescript
        x : 33
        y : 134
        width: 848
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 39
        text : TranslationsModel.STR_EV_BATTERY_CONDITIONING_MODE_DEC
        font.pixelSize: ConstantModel.FONT_SIZE_33
    }
    Component.onCompleted: {
        // clear temp settings
        AppPHEVModel.clearTempSettings()
        AppPHEVModel.handleEntryScreenCountVCRM(AppHome_Enum.E_VCRM_EV_USERPATTERN_ECO30_PRECONDITIONINGMODE)
    }
}
