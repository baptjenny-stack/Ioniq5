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
    property bool isDayGui: AppHomeModel.dayLightSuffix === "#GUI_DAY"

    width: isWideScreen ? 1002 : 678
    height: 66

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
        var step = mouseWidthMax/(numOfStep)
            result = valueptr * step - 54
        return result
    }

    Q_ThemeImage {
        id: ptr
        anchors.verticalCenter: parent.verticalCenter
        width: sourceSize.width
        height: sourceSize.height
        visible: true
        x: getPtrX()
        themeSource: defineModel.ev_etc_discharge_target
    }

    QTextEco3_double{
        id: labelStr
        anchors.horizontalCenter: ptr.horizontalCenter
        anchors.verticalCenter: ptr.top
        anchors.verticalCenterOffset: 43
        value: (valueptr + offsetValue)*10
        unit:"%"
        fontSizeValue: ConstantModel.FONT_SIZE_30
        fontSizeUnit: ConstantModel.FONT_SIZE_21
        colorValue: isDayGui ? "#ffffff" : "#b6c1c8"
        colorUnit:  isDayGui ? "#ffffff" : "#b6c1c8"
        widthUnit: 17
        offset: 4
        spacing: 3
    }

    Rectangle
    {
        id: rectang
        color: "transparent"
        width: rootBar.width
        height: rootBar.height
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
                signalItemSelected()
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
