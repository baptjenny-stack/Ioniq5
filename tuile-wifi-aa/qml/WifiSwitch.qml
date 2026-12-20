// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif : interrupteur cyan (piste) + knob blanc. Utilise
// uniquement par WifiPage.
import QtQuick 2.0
import "common"

Item {
    id: root
    width: 84
    height: 40
    property bool checked: false
    property bool switchEnabled: true
    signal toggled()

    opacity: switchEnabled ? 1.0 : 0.35

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? "#00A9CE" : "#C9CDD2"
        border.width: 0
    }

    Rectangle {
        width: 32
        height: 32
        radius: 16
        y: 4
        x: root.checked ? parent.width - width - 4 : 4
        color: "#FFFFFF"

        Behavior on x {
            NumberAnimation { duration: 120 }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.switchEnabled
        onClicked: root.toggled()
    }
}
