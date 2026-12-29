// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// TETRIS_PAYLOAD_260128
// TetrisPanel v42.8 — DUEL : ecran splitté vertical, deux TetrisGame.
// Gauche (Joueur 1) demarre des l'ouverture. Droite (Joueur 2) en pause
// avec invitation — un appui sur sa moitie rejoint la partie en cours,
// sans toucher au jeu du Joueur 1. Commandes MultiPointTouchArea : les
// deux joueurs peuvent toucher simultanement (tactile SiW type-B).
// Ouverture : tuile Tetris de l'ecran d'accueil. Fermeture : Quitter.
// v42.8 : bouton Quitter deplace cote conducteur (haut gauche) — il etait
// en haut a droite, derriere le masque d'invitation Joueur 2 : en 1 joueur
// il fallait d'abord toucher la moitie Joueur 2 pour le liberer.
// Retour arriere = rm TetrisPanel.qml + TetrisGame.qml + TetrisTile.qml
// + les instances TetrisTile/TetrisPanel de QHMI.
import QtQuick 2.0

Rectangle {
    id: panel
    color: "#12181D"

    onVisibleChanged: if (visible) { leftGame.newGame() ; rightGame.resetIdle() }

    // ---- moitie gauche : Joueur 1, joue direct -----------------------------
    TetrisGame {
        id: leftGame
        x: 65; y: 0
        playerName: "Joueur 1"
    }

    // ---- moitie droite : Joueur 2, en attente ------------------------------
    TetrisGame {
        id: rightGame
        x: 1025; y: 0
        playerName: "Joueur 2"
    }

    // invitation Joueur 2 — recouvre la moitie droite tant qu'il n'a pas
    // touche ; l'appui demarre SA partie, celle du Joueur 1 continue.
    Rectangle {
        anchors.fill: rightGame
        visible: !rightGame.started
        color: Qt.rgba(10/255.0, 14/255.0, 18/255.0, 0.75)
        z: 10
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 200
            text: "JOUEUR 2"
            font.pixelSize: 48; font.bold: true
            color: "#E8EEF2"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 280
            text: "Touche ici pour rejoindre la partie"
            font.pixelSize: 26
            color: "#8A949E"
        }
        MultiPointTouchArea {
            anchors.fill: parent
            mouseEnabled: true
            onPressed: rightGame.newGame()
        }
    }

    // ---- titre -------------------------------------------------------------
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 18
        text: "TETRIS \u00b7 DUEL"
        font.pixelSize: 24; font.bold: true
        color: "#5A6A76"
    }

    // ---- fermeture ---------------------------------------------------------
    Rectangle {
        id: quitButton
        x: 65; y: 10      // v42.8 cote conducteur (etait 1740, sous le masque J2)
        width: 140; height: 52
        radius: 26
        color: quitArea.count > 0 ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: "Quitter"
            font.pixelSize: 22; font.bold: true
            color: "#E8EEF2"
        }
        MultiPointTouchArea {
            id: quitArea
            anchors.fill: parent
            mouseEnabled: true
            property int count: 0
            onPressed: { count++; panel.visible = false }
            onCanceled: count = 0
        }
    }
}
