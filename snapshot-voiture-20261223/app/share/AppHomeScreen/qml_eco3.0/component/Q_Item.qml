import QtQuick 2.3

Item {
    id: root
    readonly property bool isItem: true
    property int    groupID: 0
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

    onXChanged: mousePressed = false
    onYChanged: mousePressed = false
}
