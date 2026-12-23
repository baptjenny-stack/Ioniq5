// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif : pilule claire (jour) / grise B4B4B4 (nuit, anti-eblouissement),
// variante primaire cyan. Utilise uniquement par WifiPage.
// v3 : + busy — hachurage animé pendant les transitions.
// v4 : + busyOn — sens lisible (clair = ça s'allume, sombre = ça s'éteint).
// v5 : le hachurage couvre TOUTE la pilule, coques arrondies comprises —
//      dessiné dans un Canvas dont le clip suit exactement le contour stadium
//      (plus de zone centrale épargnée, plus de coques pleines).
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

    // hachurage pleine pilule : le Canvas découpe son propre contour
    // stadium (deux arcs + deux lignes), puis peint le fond teinté (le sens)
    // et les rayures diagonales qui défilent — le defilement est un cycle
    // sans couture (période 12 px, la phase boucle de 0 à 12).
    Canvas {
        id: hatch
        visible: root.busy
        anchors.fill: parent
        property real phase: 0
        onPhaseChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        NumberAnimation on phase {
            running: root.busy
            from: 0
            to: 12
            duration: 320
            loops: Animation.Infinite
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            var r = h / 2

            // clip : le contour exact de la pilule (stadium)
            ctx.beginPath()
            ctx.moveTo(r, 0)
            ctx.lineTo(w - r, 0)
            ctx.arc(w - r, r, r, -Math.PI / 2, Math.PI / 2, false)
            ctx.lineTo(r, h)
            ctx.arc(r, r, r, Math.PI / 2, Math.PI * 1.5, false)
            ctx.closePath()
            ctx.clip()

            // fond teinté : le sens de la transition
            ctx.fillStyle = root.busyOn
                  ? (root.primary ? "#00B8DE" : (root.night ? "#AEB4B8" : "#DDEEF4"))
                  : (root.primary ? "#0080A0" : (root.night ? "#989C9E" : "#D8DCE0"))
            ctx.fillRect(0, 0, w, h)

            // rayures diagonales (45°), défilement horizontal sans couture
            ctx.strokeStyle = root.busyOn
                  ? (root.primary ? "rgba(255,255,255,0.55)" : "#00A9CE")
                  : (root.primary ? "rgba(0,48,62,0.5)" : "#5A6570")
            ctx.lineWidth = 6
            var step = 12
            var off = phase % step
            ctx.beginPath()
            var x = -h - step + off
            while (x < w + h) {
                ctx.moveTo(x, h + 4)
                ctx.lineTo(x + h + 8, -4)
                x += step
            }
            ctx.stroke()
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
