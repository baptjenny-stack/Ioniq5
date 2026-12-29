// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// TETRIS_PAYLOAD_260128
// Tuile Tetris de l'ecran d'accueil — meme gabarit que RebootTile/WifiTile.
// Icone en QML pur (tetrominos), aucun asset PNG. Ouvre l'overlay
// TetrisPanel instance dans QHMI_HomeScreenMain_Advanced.qml (slot 4).
import QtQuick 2.0
import "common"
import HMIEVENTS 1.0

Item {
    id: root
    width: 306
    height: 249

    // Stock interaction rules: beep on release and a slide-off cancels.
    property bool pressActive: false
    signal clicked()

    Q_ThemeImage {
        id: bg
        anchors.centerIn: parent
        themeSource: mouseArea.pressed && root.pressActive
                     ? defineModel.home_bg_icon_p : defineModel.home_bg_icon_n
    }

    // Icone : trois tetrominos sur grille 22 px — I (cyan), T (violet), O (jaune)
    Item {
        id: icon
        anchors.top: parent.top
        anchors.topMargin: 51
        anchors.horizontalCenter: parent.horizontalCenter
        width: 99
        height: 99
        Repeater {
            model: [
                { c: "#13B1E1", col: 0, row: 0 }, { c: "#13B1E1", col: 1, row: 0 },
                { c: "#13B1E1", col: 2, row: 0 }, { c: "#13B1E1", col: 3, row: 0 },
                { c: "#A78BFA", col: 1, row: 1 },
                { c: "#A78BFA", col: 0, row: 2 }, { c: "#A78BFA", col: 1, row: 2 },
                { c: "#A78BFA", col: 2, row: 2 },
                { c: "#F2C14E", col: 2, row: 3 }, { c: "#F2C14E", col: 3, row: 3 }
            ]
            delegate: Rectangle {
                x: modelData.col * 22
                y: modelData.row * 22
                width: 20; height: 20
                radius: 3
                color: modelData.c
            }
        }
    }

    QText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: icon.bottom
        anchors.verticalCenterOffset: 38
        text: "Tetris"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        onPressed: root.pressActive = true
        onPositionChanged: if (!containsMouse) root.pressActive = false
        onReleased: {
            if (root.pressActive) {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                root.clicked()
            }
            root.pressActive = false
        }
    }
}
