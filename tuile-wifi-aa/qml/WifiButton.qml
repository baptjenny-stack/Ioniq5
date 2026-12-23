// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif : pilule claire (jour) / grise B4B4B4 (nuit, anti-eblouissement),
// variante primaire cyan. Utilise uniquement par WifiPage.
// v3 : + property busy — ruban hachuré animé (rayures diagonales blanc/bleu qui
//      défilent à l'horizontale) posé au centre du bouton pendant les transitions
//      de mode (AP en cours de bascule, AA en cours de forçage/arrêt).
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
    signal clicked()

    // pendant une transition (busy) le bouton garde son opacité pleine :
    // le hachurage doit rester visible même si les clics sont bloqués
    opacity: (buttonEnabled || root.busy) ? 1.0 : 0.35

    // effet appuye-relache : leger retrait anime (retour auto au relachement)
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

    // ruban hachuré animé : bande centrale de 18 px, rayures diagonales
    // décalées de 12 px par cycle -> défilement horizontal sans couture
    Item {
        visible: root.busy
        anchors.fill: parent

        Rectangle {
            id: hatchBand
            x: 10
            y: (parent.height - 18) / 2
            width: parent.width - 20
            height: 18
            color: root.primary ? "#0083A8" : (root.night ? "#9A9A9A" : "#EDF1F4")
            clip: true

            Item {
                id: hatchStripes
                y: 0
                width: hatchBand.width + 24
                height: hatchBand.height

                Row {
                    anchors.fill: parent
                    spacing: 6
                    Repeater {
                        model: Math.ceil((hatchBand.width + 48) / 12)
                        Rectangle {
                            width: 6
                            height: hatchStripes.height * 1.7
                            anchors.verticalCenter: parent.verticalCenter
                            rotation: 24
                            color: root.primary ? "rgba(255,255,255,0.5)" : "#00A9CE"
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
