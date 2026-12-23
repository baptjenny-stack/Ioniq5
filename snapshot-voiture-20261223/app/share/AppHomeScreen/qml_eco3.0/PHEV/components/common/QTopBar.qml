import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../components/common"

Item{
    id: root
    width: DEVICE_WIDTH
    height: 72
    property bool backBtnVisible: true
    property bool menuBtnVisible: true
    property bool optnBtnVisible: true

    property alias title: titleID.text
    property alias topbarIcon: topbarIconID.source
    property alias resetVisible: resetBtnID.visible
    property alias resetEnable: resetBtnID.enabled

    /*********************  GUI  ***********************************/
    Q_ThemeImage {
        id: _bgTopbar
        width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 1920 : 1280
        themeSource: /*AppHomeModel.isFullMode ?*/ Define.bg_title_phev_wide /*: Define.bg_title_phev*/

        Behavior on width{
            NumberAnimation{duration:  300}
        }
    }

    Q_ThemeImage{
        id: topbarIconID
        y: 4
        x: source ? 43 : 0
    }

    QText{
        id: titleID
        width: 629; height: 40;
        anchors.left: topbarIconID.right
        anchors.leftMargin: 10
        x: topbarIconID.source ? 117 : 46;
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: _bgTopbar.verticalCenter
        font.pixelSize: 40
        color: defineModel.ColorBrightGrey
    }

    QButton{
        id: resetBtnID
        anchors.right: menuBtnID.left; anchors.rightMargin: 0
        icons: [Define.btn_title_sub_phev_n, Define.btn_title_sub_phev_f, Define.btn_title_sub_phev_p, Define.btn_title_sub_phev_d]
        label: TranslationsModel.STR_PHEV_RESET_BUTTON
        labelSize: 34
        labelColor: enabled ? defineModel.ColorBrightGrey : defineModel.TextColorDisable

        onReleased: {
            if(resetBtnID.enabled && resetBtnID.visible){
                root.resetButtonClicked()
            }
        }
    }

    QButton{
        id: menuBtnID
        visible:menuBtnVisible
        enabled: menuBtnVisible
        anchors.right: backBtnID.left; anchors.rightMargin: 0
        icons: [Define.btn_title_sub_phev_n, Define.btn_title_sub_phev_f, Define.btn_title_sub_phev_p, Define.btn_title_sub_phev_d]
        label: TranslationsModel.STR_PHEV_MENU_BUTTON
        labelSize: 34

        onReleased: {
            root.menuButtonClicked()
        }
    }

    QButton{
        id: backBtnID
        anchors.right: _bgTopbar.right; anchors.rightMargin: 0
        icons: [Define.btn_title_back_phev_n, Define.btn_title_back_phev_f, Define.btn_title_back_phev_p, Define.btn_title_back_phev_d]
        visible: backBtnVisible

        onReleased: {
            root.backButtonClicked()
        }
    }

    Component.onCompleted: {
       backBtnID.focus = true
    }
}
