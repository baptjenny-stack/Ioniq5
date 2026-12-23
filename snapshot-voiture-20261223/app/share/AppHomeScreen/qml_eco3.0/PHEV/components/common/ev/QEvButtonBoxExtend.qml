import QtQuick 2.0
import HMIEVENTS 1.0
import "../"
QItem{
    id: rect
    property string imagePattern: "ev/ev_btn_box_h"+height

    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _FOCUSED: 3
    readonly property int _DISABLE: 4
    property int mBtnState: _NORMAL

    property alias btnWidth: rect.width
    property alias btnHeight: rect.height
    property alias label: idTxt.text
    property alias labelWidth: idTxt.width
    property alias labelSize: idTxt.font.pixelSize
    property alias labelColor: idTxt.color
    property alias color: idTxt.color
    property int imgHeight: left_image.height

    property bool isSingleImage: false

    property bool isKeyTypeDependent: false // TRUE if button depends on types of key
    property bool isStateDependent: true // TRUE if button depends on mouse state
    property bool isPositionDependent: true // TRUE if button depends on l,m,r

    property bool isFocused: false
    property bool isExit: false
    property bool isRelease: false
    property bool isSelected: false
    property bool enabled: true

    property real widthLeftMultiple: 1.0
    property real widthRightMultiple: 1.0
    property real heightBottomMultiple: 1.0
    property real heightTopMultiple: 1.0

    Q_ThemeImage{
        id: img
        width: sourceSize.width
        height: sourceSize.height
        themeSource: isSingleImage ? getImageFullPath(imagePattern,""):""
        visible: isSingleImage
    }

    height: btnHeight ? btnHeight : imgHeight

    Q_ThemeImage{
        id: left_image
        anchors.left: parent.left
        width: sourceSize.width
        height: sourceSize.height
        themeSource: /*ConstantModel.IMAGE_PROVIDER+"ev/ev_btn_box_h208_l_n.png"*/getImageFullPath(imagePattern,"_l")
        visible: !isSingleImage
    }

    Q_ThemeImage{
        id: middle_repeat
        anchors.left: left_image.right
        width: btnWidth - left_image.width - right_image.width
        fillMode: Image.TileHorizontally
        height: sourceSize.height
        //20170620002_Modify: Fix bug FGASGW-653: text disappear when press item
//        fillMode: Image.TileHorizontally
        themeSource: /*ConstantModel.IMAGE_PROVIDER+"ev/ev_btn_box_h208_m_n.png"*/getImageFullPath(imagePattern, "_m")
        visible: !isSingleImage
    }

    Q_ThemeImage {
        id: right_image
        anchors.right: parent.right
        width: sourceSize.width
        height: sourceSize.height
        themeSource: /*ConstantModel.IMAGE_PROVIDER+"ev/ev_btn_box_h208_r_n.png"*/getImageFullPath(imagePattern, "_r")
        visible: !isSingleImage
    }

    QText{
        id: idTxt
        anchors.centerIn: parent
        color: (!rect.enabled || mBtnState==_DISABLE) ?"#4e4e4e":"#ffffff"
        horizontalAlignment: Text.AlignHCenter
        visible: text!=undefined
    }

    function getImageFullPath(briefURL, position){
        var imgType = isKeyTypeDependent ? (isExtend ? "_c" : isFuncKey ? "_b" : "_a") : ""
        var mouseState = (mousePressed || mousePresseLong) ? "_p" : rect.isSelected ? "_s" : isFocused ? "_f" : (rect.mBtnState==_DISABLE)?"_d":"_n"
        var imgPath = ConstantModel.IMAGE_PROVIDER+briefURL+ imgType + (isSingleImage?"": (isPositionDependent?position:"")) + mouseState+".png"

        return imgPath
    }

    MouseArea {
        id: mouse
        width: (widthLeftMultiple + widthRightMultiple)*(parent.width/2)
        height: (heightTopMultiple + heightBottomMultiple)*(parent.height/2)
        anchors {
            left: parent.left
            leftMargin: (1 - widthLeftMultiple) * parent.width/2
            top: parent.top
            topMargin: (1 - heightTopMultiple) * parent.height/2
        }
        enabled: rect.enabled
        onPressed: {
            console.log("[3] onPressedButton")
            if(!isExit){
                itemPressed()
                isRelease = false
            }
        }

        onExited: {
            console.log("onExited")
            mousePressed = false
            mousePresseLong  = false
            itemCanceled()
            if(isRelease){
                isRelease = false
                return
            }
            isExit = true
        }

        onCanceled: {
            mousePressed = false
            mousePresseLong = false
            itemCanceled()
        }
        onReleased: {
            isRelease = true
            console.log("onReleasedButton1111")
            if((mousePressed || mousePresseLong) && !isExit){
                console.log("onReleasedButton")
                if(usingBeepSound){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                }
                itemReleased()
            }else
            {
                mousePressed = false
                mousePresseLong = false
            }
            isExit = false
        }
        onPressAndHold: {
            console.log("onPressAndHoldButton")
            if(!isExit){
                mousePresseLong = true
                itemPressAndHold()
            }
        }
    }
}
