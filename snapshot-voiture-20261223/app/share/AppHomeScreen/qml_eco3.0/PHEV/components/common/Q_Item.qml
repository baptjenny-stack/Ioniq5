import QtQuick 2.0

Item {
    id: root
    readonly property bool isItem: true
    property int    indexFocus: 0
    property bool usingBeepSound: false
    property bool mouseEnable: true

    property bool mousePressed: false
    property bool mousePressedLong: false
    property bool forceFocus: false
    property bool forceDisFocus: false
    property bool customHKWheel: false

    signal diffCanceled();
    signal pressed()
    signal released()
    signal pressAndHold()
    signal canceled()
    signal exited()

    signal moveMouseChanged()
    function itemDiffCanceled()
    {
        diffCanceled()
    }
    function isPressed()
    {
        return mousePressed||mousePressedLong
    }
    function itemPressed(){
        mousePressed = true
        pressed()
    }

    function itemReleased() {
        if(mousePressed||mousePressedLong)
        {
            released()
            mousePressed = false
            mousePressedLong = false
        }
    }

    function itemPressAndHold(){
        console.log("[3] itemPressAndHold" + mousePressed + "  " + mousePressedLong)
        if(mousePressed || mousePressedLong)
        {
            pressAndHold()
            mousePressed = false
            mousePressedLong = true
        }
    }

    function itemCanceled(){
        mousePressed = false
        mousePressedLong = false
        canceled()
    }
    function itemExited(){
        mousePressed = false
        mousePressedLong = false
        exited()
    }

    onXChanged: mousePressed = false
    onYChanged: mousePressed = false
}
