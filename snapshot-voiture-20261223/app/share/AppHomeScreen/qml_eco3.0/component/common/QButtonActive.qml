
import QtQuick 2.0
import HMIEVENTS 1.0

QItem {
    id: root
//    width: parent.width
//    height: parent.height
    property var icons: []
    property alias label: text.text
    property alias labelSize: text.font.pixelSize
    property string labelFont: "HKMC_FONT_R"
    property alias mouseAreaEnable: mouse.enabled
    property alias txtColor: text.color
    property alias txtWidth: text.width
    property bool txtElide: false
    property int txtLineCount: text.lineCount
    property int txtLineHeight: 39
    property int eventID: -1
    property bool btnFocus: false
    property bool btnPressed: false
    property bool btnDisble: false
    property bool clipText: false
    property int textWidth: 0
    property int textHeight: 0
    signal buttonClicked()
    signal buttonRealeased()
    signal buttonCanceled()
    signal buttonPressed()
    signal buttonPressedAndHold()
    //property alias mirror: root.mirror

    property alias btnWidth: center_image.width
    property alias btnHeight: center_image.height
    property var sourceimg:["","","",""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    readonly property int _NORMAL: 0
    readonly property int _PRESSED: 1
    readonly property int _FOCUSED: 2
    readonly property int _DISABLE: 3
    property bool isActiveType: false
    property bool isCheckType: false
    property bool isChecked: false
    property int state: btnDisble? _DISABLE:  (btnPressed? _PRESSED : (btnFocus? _FOCUSED : _NORMAL))

    //anchors.fill: parent
    Item{
        x: sourceX
        y: sourceY
        id: rect
        anchors.fill: parent
        Image{
            id: center_image
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            source: sourceimg[root.state]
        }

    }

    Image{
        height: 60
        width: 60
        source:  isChecked ? defineModel.co_btn_check_on_n : defineModel.co_btn_check_off_n
        anchors{
            left: parent.left
            leftMargin: 21
            verticalCenter: parent.verticalCenter
        }
        visible: isCheckType ? true : false
    }

    QText {
        id: text
        anchors{
            left: parent.left
            leftMargin: 84
            verticalCenter: parent.verticalCenter
        }

        font.pixelSize: 39
        font.family: labelFont
        visible: (!clipText)
//        width: (text.contentWidth > 200) ? 190 : text.contentWidth
        elide: (txtElide) ? Text.ElideRight : Text.ElideNone
        horizontalAlignment:  Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        lineHeight: txtLineHeight
        lineHeightMode: Text.FixedHeight
    }

    MouseArea {
        id: mouse
        anchors.fill: rect
        z: 10
        onPressed: {
            btnPressed = true;
            buttonPressed()
        }
        onCanceled: btnPressed = false
        onExited: btnPressed = false

        onPressAndHold: {
            if(containsMouse){
                buttonPressedAndHold()
            }
        }

        onReleased: {
            isChecked = !isChecked
            btnPressed = false

            if(containsMouse){
                if(eventID != -1){
                    QML_Handler.qmlSendEvtKey(eventID);
                }
                buttonClicked()
            }
            else
            {
                buttonCanceled()
            }

            buttonRealeased()
            //QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
        }
    }
}

