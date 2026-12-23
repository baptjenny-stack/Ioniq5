import QtQuick 2.3
import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0
import "../../component/common"

Image{
    id: root
    height:!_isSSShowing? 355 : 365
    width:!_isSSShowing? 789 : 498
    property var icons: ["", "", ""]
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property string labelFont: "HKMC_FONT_R"
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtWidth: text.contentWidth
    property bool txtElide: false
    property int eventID: -1
    property bool btnFocus: false
    property bool btnPressed: false
    property bool btnDisable: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    //source: (btnPressed)?icons[1]:(btnFocus)?icons[2]:icons[0]
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    property alias mirror: root.mirror

    property alias btnWidth: rect.width
    property alias btnHeight: left_image.height
    property var leftImages: [defineModel.nm_bg_select_type_n_l, defineModel.nm_bg_select_type_p_l, defineModel.nm_bg_select_type_s_l]
    property var middleImages: [defineModel.nm_bg_select_type_n_m, defineModel.nm_bg_select_type_p_m, defineModel.nm_bg_select_type_s_m]
    property var rightImages: [defineModel.nm_bg_select_type_n_r, defineModel.nm_bg_select_type_p_r, defineModel.nm_bg_select_type_s_r]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _FOCUSED: 2

    property int btnState: btnPressed? _PRESSED : (btnFocus? _FOCUSED : _NORMAL)
    property bool isvisbleQuietMode: false
    property string titlecomp: ""
    property bool  visibletitle: true
    property string iconsouce: ""
    property bool _isSSShowing: AppHomeModel.isWideScr && !AppHomeModel.isFullMode && (AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_SETUP
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_INFOMATION
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_HOME_SCREEN
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVER_TALK
                                                                                       && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVING_INFO)

    Item {
        id: rect
        anchors.fill: parent
        Image{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: parent.height
            source: leftImages[root.btnState]
        }

        Image{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_image.right
            anchors.right: right_image.left
            source: root.middleImages[root.btnState]
            height: parent.height
        }

        Image {
            id: right_image
            anchors.right: parent.right
            width: sourceSize.width
            height: parent.height
            source: rightImages[root.btnState]
        }

    }

    QText {
        id: text
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: ConstantModel.GENERAL_COLOR_WHITE
        text: titlecomp
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 33
        visible: visibletitle
    }

    Image{
       id:image
       width: !_isSSShowing? 765 : 474
       height: !_isSSShowing? 288 : 289
       anchors.horizontalCenter: parent.horizontalCenter
       anchors.bottom: parent.bottom
       anchors.bottomMargin: 10
       source: iconsouce
    }

    MouseArea {
        id: mouse
        anchors.fill: rect
        onPressed: {
            btnPressed = true;
            buttonPressed()
            rect.z = 2
            rect.visible = true
        }
        onCanceled: btnPressed = false
        onExited: btnPressed = false
        onPressAndHold: {
            rect.z = 2
            if(containsMouse){
                buttonPressedAndHold()
            }
        }
        onReleased: {
            rect.z = -2
            //rect.visible = false
            if(btnPressed){
                if(eventID != -1){
                    QML_Handler.qmlSendEvtKey(eventID);
                }
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                buttonClicked()
                buttonRealeased()
            }else{
                buttonCanceled()
            }
            btnPressed = false
        }
    }
}
