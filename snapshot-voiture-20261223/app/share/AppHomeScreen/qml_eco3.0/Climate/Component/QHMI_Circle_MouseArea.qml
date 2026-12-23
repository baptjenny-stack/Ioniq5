import QtQuick 2.0

Rectangle {
    id: circle

    property int recWidth: 0
    property int recHeight: 0

    signal insideCircleMouseAreaClicked()
    signal outsideCircleMouseAreaClicked()

    width: recWidth
    height: recHeight
    radius: Math.min(width, height)*0.5
    color: "transparent"

    function outsideCircleMouseArea(x, y) {
        var d = circle.radius
        var dx = (x - d)
        var dy = (y - d)
        return (d * d < dx * dx + dy * dy)
    }

    MouseArea {
        id: mouseCircle
        anchors.fill: parent
        //propagateComposedEvents: true

        onPressed: {
            if(circle.outsideCircleMouseArea(mouseX, mouseY)) {
                outsideCircleMouseAreaClicked()
                //console.log("[3] QHMI_Circle_MouseArea.qml outside Clicked")
            }else{
                insideCircleMouseAreaClicked()
                //console.log("[3] QHMI_Circle_MouseArea.qml inside Clicked")
            }
        }
    }
}
