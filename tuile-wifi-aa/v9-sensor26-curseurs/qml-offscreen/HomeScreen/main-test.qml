import QtQuick 2.0
// Harnais de validation v9 : le code exact des curseurs (copie du candidat v9),
// sans les contextes bord (AppHomeModel etc.). Le RC attendu = 124 (vivant 8 s).
Rectangle {
    id: root
    width: 1920
    height: 720
    color: "#101418"
    property color cTrack: "#888888"
    property color cAccent: "#00AAFF"
    property color cLabel: "#EEEEEE"
    property int evArrC: 0
    property int evArrD: 0
    function postArrival() { }

    // ================= debut du code v9 (identique au candidat) =================
    Item {
        id: arrSliderC
        x: 330
        y: 188
        width: 280
        height: 46
        property int val: 0
        property bool dragging: false
        function setVal(v) {
            if (!dragging && v >= 0 && v <= 90) val = Math.round(v / 5) * 5
        }
        function setFromX(mx) {
            val = Math.max(0, Math.min(90, Math.round((mx / arrTrackC.width) * 18) * 5))
        }
        Text {
            text: "Bornes mini"
            font.pixelSize: 14
            color: root.cLabel
        }
        Text {
            x: parent.width - 70
            width: 70
            horizontalAlignment: Text.AlignRight
            text: parent.val === 0 ? "auto" : parent.val + " %"
            font.pixelSize: 14
            color: root.cAccent
        }
        Rectangle {
            id: arrTrackC
            y: 26
            width: parent.width
            height: 8
            radius: 4
            color: root.cTrack
            Rectangle {
                x: 0
                width: arrSliderC.val * arrTrackC.width / 90
                height: parent.height
                radius: 4
                color: root.cAccent
            }
            Rectangle {
                x: arrSliderC.val * arrTrackC.width / 90 - 10
                y: -6
                width: 20
                height: 20
                radius: 10
                color: "#FFFFFF"
                border.color: root.cAccent
                border.width: 2
            }
        }
        MouseArea {
            anchors.fill: parent
            onPressed: {
                parent.dragging = true
                parent.setFromX(mouse.x)
            }
            onPositionChanged: if (parent.dragging) parent.setFromX(mouse.x)
            onReleased: {
                parent.dragging = false
                root.evArrC = parent.val
            }
        }
    }
    Item {
        id: arrSliderD
        x: 640
        y: 188
        width: 280
        height: 46
        property int val: 0
        property bool dragging: false
        function setVal(v) {
            if (!dragging && v >= 0 && v <= 90) val = Math.round(v / 5) * 5
        }
        function setFromX(mx) {
            val = Math.max(0, Math.min(90, Math.round((mx / arrTrackD.width) * 18) * 5))
        }
        Text {
            text: "Arriv\u00e9e vis\u00e9e"
            font.pixelSize: 14
            color: root.cLabel
        }
        Text {
            x: parent.width - 70
            width: 70
            horizontalAlignment: Text.AlignRight
            text: parent.val === 0 ? "auto" : parent.val + " %"
            font.pixelSize: 14
            color: root.cAccent
        }
        Rectangle {
            id: arrTrackD
            y: 26
            width: parent.width
            height: 8
            radius: 4
            color: root.cTrack
            Rectangle {
                x: arrSliderD.val * arrTrackD.width / 90 - 10
                y: -6
                width: 20
                height: 20
                radius: 10
                color: "#FFFFFF"
                border.color: root.cAccent
                border.width: 2
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.topMargin: 18
            onPressed: {
                parent.dragging = true
                parent.setFromX(mouse.x)
            }
            onPositionChanged: if (parent.dragging) parent.setFromX(mouse.x)
            onReleased: {
                parent.dragging = false
                root.evArrD = parent.val
            }
        }
    }
    // ================= fin du code v9 =================
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {}
    }
    Component.onCompleted: {
        // simulation : Maps remonte une cible 20/60 -> les curseurs se positionnent
        arrSliderC.setVal(20)
        arrSliderD.setVal(60)
        console.log("HARNESS OK valC=" + arrSliderC.val + " valD=" + arrSliderD.val)
    }
}
