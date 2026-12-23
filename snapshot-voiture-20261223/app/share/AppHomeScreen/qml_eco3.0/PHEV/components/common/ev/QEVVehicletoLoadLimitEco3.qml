import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

Item{
    id: rootBar
    property int maximumValue: 6
    property int minimumValue: 0
    property int numOfStep: maximumValue - minimumValue
    property int offsetValue: 2
    property bool isNegative: false
    property bool supportDrag: true
    property bool itemActived: true
    property bool isSelected: false
    property int valueptr: 0
    property bool allowVisibleZero: false

    signal signalSavedata()
    signal signalValueChanged(var value)


    readonly property int pointerOffsetX: 0
    readonly property int pointerOffsetY: 0
    readonly property int mouseWidthMax: rootBar.width
    readonly property int pointerOffset: 0
    property int offsetSpaceX: 0
    property int offsetSpaceY: 0
    property alias mouseEnable: mouseArea.enabled
    property bool dragging: false
    property string imgSource: ""

    property string imgBg: ""
    property string imgBar: ""
    property bool isOnlyPress: false
    property int distanceX: 0

    width: 1228
    height:162
    function updateValue(mouseX) {
        var step = mouseWidthMax/(numOfStep+1)
        var temp = Math.floor(mouseX/step)
        var outputValue = (temp >= maximumValue) ? maximumValue : (temp <= minimumValue) ? minimumValue : temp
        setValue(outputValue)
        signalValueChanged(outputValue + minimumValue)

    }

    function setValue(val)
    {
        if (val !== valueptr)
        {
            valueptr = val
            signalValueChanged(val);
        }
    }

    function canceled()
    {
        if (dragging) mouseArea.canceled()
    }

    function getPtrX() {
        var result = 0
            result = valueptr *178
        return result
    }

    Rectangle{
        color: "transparent"
        anchors.left: parent.left
        anchors.leftMargin: 124
        anchors.top:parent.top
        anchors.topMargin: 63
        height: 36
        width:  980
        Row{
            spacing: 88
            Repeater{
                model: 6
                Q_ThemeImage{
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.ev_etc_plug_dash_03
                }
            }
        }
    }

    Rectangle{
        id:percent_bar
        color: "transparent"
        anchors.left: parent.left
        anchors.top:parent.top
        height: 162
        width:  1228
        Row{
            spacing: 18
            Repeater{
                model: 7
                Rectangle{
                    width: 160
                    height: 162
                    color:"transparent"
                    QTextEco3_double{
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        value: (index + offsetValue) *10
                        unit:"%"
                        fontSizeValue: ConstantModel.FONT_SIZE_36
                        fontSizeUnit: ConstantModel.FONT_SIZE_24
                        colorValue: HomeThemeHelper.normalTextEVColor
                        colorUnit:  HomeThemeHelper.normalTextEVColor
                        widthUnit: 19
                        offset: 4
                        spacing: 2
                    }
                }
            }
        }
    }

    Q_ThemeImage {
        id: ptr
        anchors.verticalCenter: parent.verticalCenter
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: getPtrX()
        themeSource: defineModel.ev_etc_plug_bg_01
    }

    QTextEco3_double{
        id: labelStr
        anchors.centerIn: ptr
        value: (valueptr + offsetValue)*10
        unit:"%"
        fontSizeValue: ConstantModel.FONT_SIZE_48
        fontSizeUnit: ConstantModel.FONT_SIZE_33
        colorValue: HomeThemeHelper.firstTextPHEVColor
        colorUnit:  HomeThemeHelper.firstTextPHEVColor
        widthUnit: 26
        offset: 4
        spacing: 2
    }

    Rectangle
    {
        id: rectang
        color: "transparent"
        width: percent_bar.width
        height: percent_bar.height
        y: ptr.y
        x: 0
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            enabled: true
            property bool posChanged: false
            property int _startX: 0
            property int _startY: 0
            onPressed: {
                dragging = true
                if(supportDrag === false){
                    updateValue(mouse.x)
                }
            }

            onReleased: {
                if(dragging && containsMouse){
                    updateValue(mouse.x)
                    if(supportDrag && dragging){
                        updateValue(mouse.x)
                    }
                }
                dragging = false
                signalSavedata()
            }
            onCanceled: {
                dragging = false

            }
        }
    }

    MouseArea {
        id: mousePTR
        width:ptr.sourceSize.width
        height:ptr.sourceSize.height
        anchors {
            left: ptr.left
            top: ptr.top
        }
        onPressed: {
            isOnlyPress = true
            //anchors.fill = rectang
            anchors.left = rectang.left
            anchors.leftMargin = 0
            anchors.top = rectang.top
            anchors.topMargin = 0
            width = rectang.width
            height = rectang.height
            dragging = true
            distanceX = ptr.x
        }

        onReleased: {
            height = ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            width = ptr.sourceSize.width
            dragging = false
            distanceX = 0
            signalSavedata()
        }

        onExited: {
            distanceX = 0
        }

        onCanceled: {
            distanceX = 0
            height = ptr.sourceSize.height
            anchors.left= ptr.left
            anchors.top= ptr.top
            distanceX = 0
            width = ptr.sourceSize.width
            dragging = false
        }

        onPositionChanged: {
            var deltaY = mouse.y - mousePTR.y
            if (deltaY > ptr.height || deltaY <= 0) {
                isOnlyPress = false
            }
            if (distanceX >= mouse.x + ptr.width/2 || distanceX <= mouse.x - ptr.width/2) {
                isOnlyPress = false
            }

            if(supportDrag && dragging && !isOnlyPress){
                updateValue(mouse.x)
            }
        }
    }

    onDraggingChanged: {
        if (dragging === false)
        QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
    }
}
