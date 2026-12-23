import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root_Bg
    property string sourceTypeHome: ""
    property alias label: text.text
    property var leftImagesBG: [defineModel.home_bg_adv_edit_l_n, defineModel.home_bg_adv_edit_l_p, defineModel.home_bg_adv_edit_l_s]
    property var middleImagesBG: [defineModel.home_bg_adv_edit_m_n, defineModel.home_bg_adv_edit_m_p, defineModel.home_bg_adv_edit_m_s]
    property var rightImagesBG: [defineModel.home_bg_adv_edit_r_n, defineModel.home_bg_adv_edit_r_p, defineModel.home_bg_adv_edit_r_s]
    property var radioOnImg: [defineModel.co_btn_radio_on_n, defineModel.co_btn_radio_on_p]
    property var radioOffImg: [defineModel.co_btn_radio_off_n, defineModel.co_btn_radio_off_p]
    property bool btnSelected: false
    property bool btnPressed: false
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _SELECTED: 2
    property int state: btnPressed? _PRESSED : (btnSelected? _SELECTED : _NORMAL)
    property bool _isWideScr: AppHomeModel.isWideScr

    signal releaseEvent()

    Item{
        id: btn_BG
        anchors.fill: parent
        Q_ThemeImage {
            id: btn_BG_left
            anchors.top: parent.top
            anchors.left: parent.left
            themeSource: leftImagesBG[root_Bg.state]
        }
        Q_ThemeImage {
            id: btn_BG_mid
            anchors.top: parent.top
            anchors.left: btn_BG_left.right
            width: btn_BG.width - btn_BG_left.width - btn_BG_right.width
            themeSource: middleImagesBG[root_Bg.state]
        }
        Q_ThemeImage {
            id: btn_BG_right
            anchors.top: parent.top
            anchors.right: parent.right
            themeSource: rightImagesBG[root_Bg.state]
        }
    }

    Q_ThemeImage {
        id: type_Home_Image
        anchors{
            top: parent.top
            topMargin: _isWideScr? 66 : 83
            horizontalCenter: parent.horizontalCenter
        }
        themeSource: sourceTypeHome
    }

//    Q_ThemeImage {
//        id: lineBG
//        anchors{
//            top: type_Home_Image.bottom
//            topMargin: 12
//            left: parent.left
//            leftMargin: 15
//        }
//        themeSource: defineModel.home_bg_adv_edit_line
//    }

//    Q_ThemeImage {
//        id: radioImage
//        anchors{
//            left: parent.left
//            leftMargin: 12
//            bottom: parent.bottom
//            bottomMargin: 15
//        }
//        themeSource: btnSelected? (btnPressed? radioOnImg[_PRESSED] : radioOnImg[_NORMAL])
//                           : (btnPressed? radioOffImg[_PRESSED] : radioOffImg[_NORMAL])
//    }

    QText {
        id: text
        width: parent.width - 24
        anchors
        {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.top
            verticalCenterOffset: _isWideScr? 32 : 39
        }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: _isWideScr? 33 : 39
        color: (AppHomeModel.buyerType === AppHome_Enum.E_BUYER_HMC && root_Bg.state === _SELECTED)? "#000000" : "#ffffff"
        text: label
    }

    MouseArea{
        anchors.fill: parent
        onPressed: {
            root_Bg.btnPressed = true
        }
        onReleased:{
            if(root_Bg.btnPressed) {
                releaseEvent()
            }
            root_Bg.btnPressed = false
        }
        onCanceled: root_Bg.btnPressed = false
        onPositionChanged: {
            if(!containsMouse && root_Bg.btnPressed) {
                root_Bg.btnPressed = false
            }
        }
    }
}

