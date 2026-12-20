// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif : pilule claire (jour) / grise B4B4B4 (nuit, anti-eblouissement),
// variante primaire cyan. Utilise uniquement par WifiPage.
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
    signal clicked()

    opacity: buttonEnabled ? 1.0 : 0.35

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
