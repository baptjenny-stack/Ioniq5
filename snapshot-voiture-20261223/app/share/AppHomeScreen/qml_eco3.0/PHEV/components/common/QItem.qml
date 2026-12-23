import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: itm

    property bool mousePressed: false
    property bool mousePresseLong: false
    property bool forceFocus: false
    property bool usingBeepSound: true

    signal itemIsFocused()
    signal pressed()
    signal released()
    signal released_sdata(var data)
    signal pressAndHold()
    signal canceled()
    function isPressed()
    {
        return mousePressed||mousePresseLong
    }
    function itemPressed(){
        mousePressed = true
        pressed()
    }

    function itemReleased() {
        mousePressed = false
        mousePresseLong = false

        released()
    }

    function itemPressAndHold(){
        mousePressed = false
        pressAndHold()
    }
    function itemCanceled(){
        mousePressed = false
        canceled()
    }
    onXChanged: mousePressed = false
    onYChanged: mousePressed = false
}

