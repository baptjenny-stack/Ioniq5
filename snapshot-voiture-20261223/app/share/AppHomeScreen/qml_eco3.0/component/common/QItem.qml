import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    id: itm
    property int    groupID: 0
    property int    indexFocus: 0
    property bool mousePressed: false
    property bool mousePresseLong: false
    property bool forceFocus: false
    property bool usingBeepSound: false
    signal itemIsFocused()
    signal pressed()
    signal released()
    signal released_sdata(var data)
    signal released_contentY(var data)
    signal pressAndHold()
    signal canceled()
    function itemPressed(){
        mousePressed = true
        pressed()
    }

    function isPressed(){
        return mousePressed || mousePresseLong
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

