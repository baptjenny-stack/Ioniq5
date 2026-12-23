import QtQuick 2.3

ListView {
    id: rootLsv
    property real posDownX: 0
    property real posUpX: 0

    onMovingChanged: {
        console.log("[QML]HomeScreenMain: onMovingChanged: " + rootLsv.moving)
        if(rootLsv.moving){
            posDownX = contentX
        }
    }

    onFlickStarted: {
        posUpX = contentX
        var distance = Math.abs(posUpX - posDownX)
        console.log("[QML]HomeScreenMain: onFlickStarted: Move Distance: "  + distance)
        if(distance < 60) {
            cancelFlick()
            rootLsv.positionViewAtIndex(rootLsv.currentIndex,ListView.Contain)
        }
    }
}

