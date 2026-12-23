import QtQuick 2.0
import HMIEVENTS 1.0
import "../../component/common"

Q_Item {
    id: root
    usingBeepSound: true
    property var leftImages:["","","","",""]
    property var middleImages:["","","","",""]
    property var rightImages:["","","","",""]

    property var themeHelperImages: ["", "", "", "", ""]
    property alias  label:          text.text
    property alias  labelSize:      text.font.pixelSize
    property alias  labelColor:     text.color
    property alias  labelBold:      text.font.bold
    property alias  labelFont:      text.font.family
    property int    labelYOffset :  0
    property alias  labelX:         text.x
    property alias  labelY:         text.y
    property alias  labelWidth:     text.width
    property alias  labelHeight:    text.height
    property alias  lableLineHeight: text.lineHeight
    property alias  labelWrapMode: text.wrapMode
    property bool   isSelectedRoot: false
    property bool   itemIsFocused: false
    property bool   isReleased: false
    property bool   isDisable: false
    property int    sourceX: 0
    property int    sourceY: 0
    readonly property int _NORMAL:  0
    readonly property int _SELECTED:1
    readonly property int _PRESSED: 2
    readonly property int _DISABLED:3
    readonly property int _FOCUSED: 4
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property bool allowSelect: true
    property int status: {
        var ret = isDisable? _DISABLED : (mousePressed |mousePressedLong ? _PRESSED :(itemIsFocused? _FOCUSED : (isSelectedRoot && allowSelect ? _SELECTED :_NORMAL)));
        return ret
    }
    property int heightBox: 0
    property bool hideLine: false
    property int wLine: 0
    property bool isItemBottom: false

    Item{
        id: rectBackground
        x: sourceX
        y: sourceY
        height: heightBox == 0 ? iconHeight : heightBox
        width: iconWidth

        Item {
            id: lineList
            width: wLine
            height: 2
            visible: hideLine
            anchors{
                top: parent.bottom
            }
            z: 1
            property alias leftVisible: imgBorder_hor_l.visible
            property alias rightVisible: imgBorder_hor_r.visible
            property alias realWidth: imgBorder_hor_m.width


            Q_ThemeImage {
                id: imgBorder_hor_l
                themeSource: defineModel.co_bg_list_line_l
                width: sourceSize.width
                height: parent.height
                anchors.left: parent.left
            }

            Q_ThemeImage {
                id: imgBorder_hor_m
                themeSource: defineModel.co_bg_list_line_m
                width: parent.width - (lineList.leftVisible ? imgBorder_hor_l.width : 0) - (lineList.rightVisible ? imgBorder_hor_r.width : 0)
                height: parent.height
                fillMode: Image.Tile
                anchors.left: lineList.leftVisible ? imgBorder_hor_l.right : parent.left
            }

            Q_ThemeImage {
                id: imgBorder_hor_r
                themeSource: defineModel.co_bg_list_line_r
                width: sourceSize.width
                height: parent.height
                anchors.right: parent.right
            }
        }
        Q_ThemeImage{
            id: theme_helper_image
            //fillMode: Image.Pad
            verticalAlignment: Image.AlignLeft
            visible: root.themeHelperImages[root.status] === "" ? false : true
            anchors.left: parent.left
            width: parent.width
            height: heightBox == 0 ? sourceSize.height : heightBox
            themeSource: {
                return root.themeHelperImages[root.status]
            }
        }
    }

    Q_Text {
        id: text
        width: parent.width
        height: parent.height
        horizontalAlignment: Text.AlignHCenter;
        verticalAlignment: Text.AlignVCenter
        anchors.centerIn: parent
        anchors.verticalCenterOffset: labelYOffset
        font.family: "HKMC_FONT_B"
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable
        onPressed: {
            if(appClimateModel.flagClmSetting == false){
                mousePressed = true
                isReleased = false
                itemPressed()
            }
        }
        onCanceled: {
            if(appClimateModel.flagClmSetting == false){
                mousePressed = false
                mousePressedLong  = false
            }
        }
        onReleased: {
            if(appClimateModel.flagClmSetting == false){
                if(mousePressed || mousePressedLong){
                    if(usingBeepSound) QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    isReleased = true
                    itemReleased()
                }
            }
        }
        onPressAndHold: {
            if(appClimateModel.flagClmSetting == false){
                itemPressAndHold()
                isReleased = false
            }
        }
        onExited: {
            if(appClimateModel.flagClmSetting == false){
                mousePressed = false
                mousePressedLong  = false
            }
        }
    }

    Component.onCompleted: {
        if(width === 0)
            width =rectBackground.width
        if(height === 0)
            height = rectBackground.height
    }
}
