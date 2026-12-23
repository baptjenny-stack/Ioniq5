// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif : pilule claire (jour) / grise B4B4B4 (nuit, anti-eblouissement),
// variante primaire cyan. Utilise uniquement par WifiPage.
// v3 : + busy — ruban hachuré animé pendant les transitions.
// v4 : hachurage PLEINE SURFACE (plus un ruban central) + SENS LISIBLE :
//      busyOn=true -> rayures claires qui défilent (l'état S'ALLUME),
//      busyOn=false -> rayures sombres (l'état S'ÉTEINT). Le fond de la
//      zone s'assombrit/éclaircit dans le même sens.
import QtQuick 2.0
import "common"

Item {
    id: root
    width: 180
    height: 48
    property string label: ""
    property bool primary: false
    property bool night: false
    property bool buttonEnabled: true
    property bool busy: false
    property bool busyOn: true
    signal clicked()

    // pendant une transition (busy) le bouton garde son opacité pleine :
    // le hachurage doit rester visible même si les clics sont bloqués
    opacity: (buttonEnabled || root.busy) ? 1.0 : 0.35

    // effet appuye-relance : leger retrait anime (retour auto au relachement)
    scale: mouse.pressed ? 0.94 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.primary ? "#00A9CE"
             : (mouse.pressed ? (root.night ? "#9E9E9E" : "#E6E6E6")
                              : (root.night ? "#B4B4B4" : "#FFFFFF"))
        border.color: root.primary ? "#00A9CE"
                     : (root.night ? "#8C9196" : "#C9CDD2")
        border.width: 1
    }

    // hachurage pleine surface : zone verticale complete, leger retrait
    // horizontal pour rester dans les coques arrondies de la pilule
    Rectangle {
        id: hatchZone
        visible: root.busy
        x: 26
        y: 0
        width: parent.width - 52
        height: parent.height
        color: root.busyOn ? (root.primary ? "#00B8DE" : "#DDEEF4")
                           : (root.primary ? "#0080A0" : "#D8DCE0")
        clip: true

        Item {
            id: hatchStripes
            y: 0
            width: hatchZone.width + 24
            height: hatchZone.height

            Row {
                anchors.fill: parent
                spacing: 6
                Repeater {
                    model: Math.ceil((hatchZone.width + 48) / 12)
                    Rectangle {
                        width: 6
                        height: hatchStripes.height * 1.5
                        anchors.verticalCenter: parent.verticalCenter
                        rotation: 24
                        // le sens : clair = ca s'allume, sombre = ca s'eteint
                        color: root.busyOn
                               ? (root.primary ? "rgba(255,255,255,0.5)" : "#00A9CE")
                               : (root.primary ? "rgba(0,50,65,0.45)" : "#5A6570")
                    }
                }
            }
            NumberAnimation on x {
                running: root.busy
                from: 0
                to: -12
                duration: 320
                loops: Animation.Infinite
            }
        }
    }

    QText {
        anchors.centerIn: parent
        text: root.label
        font.pixelSize: 19
        color: root.primary ? "#FFFFFF" : (root.night ? "#282E34" : "#333C44")
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.buttonEnabled
        onClicked: root.clicked()
    }
}
