// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// TETRIS_PAYLOAD_260128
// TetrisGame — une partie complete de Tetris : terrain, logique, gravite,
// score, game over + Rejouer, et les 4 commandes tactiles (MultiPointTouchArea
// pour le duel : les deux joueurs peuvent toucher simultanement).
// Instancie deux fois par TetrisPanel (v42.7 : duel ecran splitté).
// V42.5 conserve : clusters lateraux (deplacements a gauche, rotation/drop a
// droite), appui sur le plateau = rotation, repetition en maintenant.
import QtQuick 2.0

Item {
    id: game
    width: 830
    height: 630

    property string playerName: "Joueur"

    // ---- constantes de jeu -------------------------------------------------
    readonly property int cols: 10
    readonly property int rows: 20
    readonly property int cell: 27
    readonly property int fieldW: cols * cell      // 270
    readonly property int fieldH: rows * cell      // 540
    readonly property int fieldX: 320
    readonly property int fieldY: 70

    // ---- etat --------------------------------------------------------------
    property bool started: false     // duel : le cote droit attend son joueur
    property var grid: []            // rows*cols, -1 = vide, sinon index couleur
    property var cur: null           // {cells:[[x,y],..], x, y, idx, n}
    property int nextIdx: 0
    property int score: 0
    property int lines: 0
    property bool over: false

    // formes : cellules dans une boite N*N (x,y, y vers le bas) ;
    // rotation horaire : (x,y) -> (N-1-y, x)
    property var shapes: [
        { n: 4, c: "#13B1E1", cells: [[0,1],[1,1],[2,1],[3,1]] },   // I
        { n: 2, c: "#F2C14E", cells: [[0,0],[1,0],[0,1],[1,1]] },   // O
        { n: 3, c: "#A78BFA", cells: [[1,0],[0,1],[1,1],[2,1]] },   // T
        { n: 3, c: "#1FB3A0", cells: [[1,0],[2,0],[0,1],[1,1]] },   // S
        { n: 3, c: "#E25555", cells: [[0,0],[1,0],[1,1],[2,1]] },   // Z
        { n: 3, c: "#4E7CFF", cells: [[0,0],[0,1],[1,1],[2,1]] },   // J
        { n: 3, c: "#F59E0B", cells: [[2,0],[0,1],[1,1],[2,1]] }    // L
    ]

    function newGame() {
        grid = []
        for (var i = 0; i < cols * rows; i++) grid.push(-1)
        score = 0
        lines = 0
        over = false
        started = true
        nextIdx = Math.floor(Math.random() * 7)
        spawn()
        fieldCanvas.requestPaint()
        nextCanvas.requestPaint()
    }

    function resetIdle() {
        // duel : remise en attente du Joueur 2 a l'ouverture du panneau
        grid = []
        for (var i = 0; i < cols * rows; i++) grid.push(-1)
        cur = null
        score = 0
        lines = 0
        over = false
        started = false
        fieldCanvas.requestPaint()
        nextCanvas.requestPaint()
    }

    function spawn() {
        var idx = nextIdx
        nextIdx = Math.floor(Math.random() * 7)
        var s = shapes[idx]
        cur = { cells: s.cells.map(function (p) { return [p[0], p[1]] }),
                x: 3, y: -1, idx: idx, n: s.n }
        if (collide(cur.x, cur.y, cur.cells)) {
            over = true
        }
        nextCanvas.requestPaint()
    }

    function collide(px, py, cells) {
        for (var i = 0; i < cells.length; i++) {
            var gx = px + cells[i][0]
            var gy = py + cells[i][1]
            if (gx < 0 || gx >= cols || gy >= rows) return true
            if (gy >= 0 && grid[gy * cols + gx] >= 0) return true
        }
        return false
    }

    function move(dx) {
        if (over || !cur || !started) return
        if (!collide(cur.x + dx, cur.y, cur.cells)) {
            cur.x += dx
            fieldCanvas.requestPaint()
        }
    }

    function softStep() {
        // gravite : descend d'une ligne, sinon verrouille
        if (over || !cur || !started) return
        if (!collide(cur.x, cur.y + 1, cur.cells)) {
            cur.y++
            fieldCanvas.requestPaint()
        } else {
            lockNow()
        }
    }

    function hardDrop() {
        if (over || !cur || !started) return
        while (!collide(cur.x, cur.y + 1, cur.cells)) cur.y++
        lockNow()
    }

    function tryRotate() {
        if (over || !cur || !started) return
        var rc = []
        var n = cur.n
        for (var i = 0; i < cur.cells.length; i++)
            rc.push([n - 1 - cur.cells[i][1], cur.cells[i][0]])
        var kicks = [0, -1, 1, -2, 2]      // kicks muraux simples
        for (var k = 0; k < kicks.length; k++) {
            if (!collide(cur.x + kicks[k], cur.y, rc)) {
                cur.cells = rc
                cur.x += kicks[k]
                fieldCanvas.requestPaint()
                return
            }
        }
    }

    function lockNow() {
        var i
        for (i = 0; i < cur.cells.length; i++) {
            var gy = cur.y + cur.cells[i][1]
            if (gy < 0) { over = true; return }
            grid[gy * cols + cur.x + cur.cells[i][0]] = cur.idx
        }
        // lignes pleines -> suppression + score
        var cleared = 0
        for (var r = rows - 1; r >= 0; r--) {
            var full = true
            for (var c = 0; c < cols; c++)
                if (grid[r * cols + c] < 0) { full = false; break }
            if (full) {
                grid.splice(r * cols, cols)
                for (i = 0; i < cols; i++) grid.unshift(-1)
                cleared++
                r++
            }
        }
        if (cleared > 0) {
            lines += cleared
            score += [0, 100, 300, 500, 800][cleared]
        }
        spawn()
        fieldCanvas.requestPaint()
    }

    // ---- gravite -----------------------------------------------------------
    Timer {
        id: gravity
        interval: 550
        repeat: true
        running: game.visible && game.started && !game.over
        onTriggered: game.softStep()
    }

    // ---- entete ------------------------------------------------------------
    Text {
        x: game.fieldX; y: 24
        text: game.playerName + "  \u00b7  Score " + game.score + "  \u00b7  lignes " + game.lines
        font.pixelSize: 22
        color: "#8A949E"
    }

    // ---- rendu du terrain --------------------------------------------------
    Canvas {
        id: fieldCanvas
        x: game.fieldX
        y: game.fieldY
        width: game.fieldW
        height: game.fieldH

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            // fond + grille
            ctx.fillStyle = "#0C1116"
            ctx.fillRect(0, 0, width, height)
            ctx.strokeStyle = "#1D262D"
            ctx.lineWidth = 1
            for (var c = 1; c < game.cols; c++) {
                ctx.beginPath()
                ctx.moveTo(c * game.cell, 0)
                ctx.lineTo(c * game.cell, height)
                ctx.stroke()
            }
            for (var r = 1; r < game.rows; r++) {
                ctx.beginPath()
                ctx.moveTo(0, r * game.cell)
                ctx.lineTo(width, r * game.cell)
                ctx.stroke()
            }
            // cellules verrouillees
            var i, gx, gy
            for (i = 0; i < game.grid.length; i++) {
                if (game.grid[i] < 0) continue
                gx = i % game.cols
                gy = Math.floor(i / game.cols)
                game.drawCell(ctx, gx, gy, game.shapes[game.grid[i]].c)
            }
            // piece courante
            if (game.cur && !game.over) {
                for (i = 0; i < game.cur.cells.length; i++) {
                    gy = game.cur.y + game.cur.cells[i][1]
                    if (gy < 0) continue
                    gx = game.cur.x + game.cur.cells[i][0]
                    game.drawCell(ctx, gx, gy, game.shapes[game.cur.idx].c)
                }
            }
        }
    }

    function drawCell(ctx, gx, gy, color) {
        var x = gx * cell, y = gy * cell
        ctx.fillStyle = color
        ctx.fillRect(x + 1, y + 1, cell - 2, cell - 2)
        ctx.fillStyle = "rgba(255,255,255,0.18)"
        ctx.fillRect(x + 1, y + 1, cell - 2, 3)
        ctx.fillStyle = "rgba(0,0,0,0.22)"
        ctx.fillRect(x + 1, y + cell - 4, cell - 2, 3)
    }

    // ---- piece suivante ----------------------------------------------------
    Canvas {
        id: nextCanvas
        x: game.fieldX + game.fieldW + 40
        y: game.fieldY
        width: 120
        height: 90
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var s = game.shapes[game.nextIdx]
            if (!s) return
            var minx = 9, maxx = -1, miny = 9, maxy = -1
            for (var i = 0; i < s.cells.length; i++) {
                if (s.cells[i][0] < minx) minx = s.cells[i][0]
                if (s.cells[i][0] > maxx) maxx = s.cells[i][0]
                if (s.cells[i][1] < miny) miny = s.cells[i][1]
                if (s.cells[i][1] > maxy) maxy = s.cells[i][1]
            }
            var c2 = 18
            var ox = (width - (maxx - minx + 1) * c2) / 2
            var oy = (height - (maxy - miny + 1) * c2) / 2
            for (i = 0; i < s.cells.length; i++) {
                ctx.fillStyle = s.c
                ctx.fillRect(ox + (s.cells[i][0] - minx) * c2 + 1,
                             oy + (s.cells[i][1] - miny) * c2 + 1, c2 - 2, c2 - 2)
            }
        }
    }

    // bordure du terrain
    Rectangle {
        x: game.fieldX - 2
        y: game.fieldY - 2
        width: game.fieldW + 4
        height: game.fieldH + 4
        color: "transparent"
        border.color: "#2A353D"
        border.width: 2
    }

    // ---- game over (recouvre le plateau, les commandes restent visibles) ----
    Rectangle {
        x: game.fieldX - 2
        y: game.fieldY - 2
        width: game.fieldW + 4
        height: game.fieldH + 4
        visible: game.over
        // Qt.rgba() en BINDING — la chaine "rgba(...)" literal est refusee par
        // le compilateur QML strict (lecon v42.3.1 : ecran noir)
        color: Qt.rgba(10/255.0, 14/255.0, 18/255.0, 0.92)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 180
            text: "PERDU"
            font.pixelSize: 44; font.bold: true
            color: "#E25555"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 244
            text: "score " + game.score + " \u00b7 " + game.lines + " lignes"
            font.pixelSize: 20
            color: "#E8EEF2"
        }
        Rectangle {
            id: againButton
            anchors.horizontalCenter: parent.horizontalCenter
            y: 300
            width: 200; height: 54
            radius: 27
            color: againArea.count > 0 ? "#2A353D" : "#1D262D"
            border.color: "#3A4750"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "Rejouer"
                font.pixelSize: 22; font.bold: true
                color: "#E8EEF2"
            }
            MultiPointTouchArea {
                id: againArea
                anchors.fill: parent
                mouseEnabled: true
                property int count: 0
                onPressed: { count++; game.newGame() }
                onReleased: count = Math.max(0, count - touchPoints.length)
                onCanceled: count = 0
            }
        }
    }

    // ---- commandes tactiles (MultiPointTouchArea : duel = touches simultanees)
    // NB : touchPoints n'est PAS une propriete notifiee sur ce moteur —
    // les etats visuels/repetition passent par des compteurs (count) tenus
    // dans les handlers, et le Timer par start/stop imperatifs.
    Timer {
        id: repeatTimer
        property int dir: 0
        interval: 150; repeat: true; running: false
        onTriggered: if (dir !== 0) game.move(dir)
    }

    Rectangle {
        id: btnLeft
        x: 0; y: 290; width: 140; height: 90
        radius: 14
        color: leftArea.count > 0 ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u2190"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MultiPointTouchArea {
            id: leftArea
            anchors.fill: parent
            mouseEnabled: true
            property int count: 0
            onPressed: { count++; game.move(-1); repeatTimer.dir = -1; repeatTimer.restart() }
            onReleased: { count = Math.max(0, count - touchPoints.length); if (count === 0) repeatTimer.stop() }
            onCanceled: { count = 0; repeatTimer.stop() }
        }
    }
    Rectangle {
        id: btnRight
        x: 160; y: 290; width: 140; height: 90
        radius: 14
        color: rightArea.count > 0 ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u2192"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MultiPointTouchArea {
            id: rightArea
            anchors.fill: parent
            mouseEnabled: true
            property int count: 0
            onPressed: { count++; game.move(1); repeatTimer.dir = 1; repeatTimer.restart() }
            onReleased: { count = Math.max(0, count - touchPoints.length); if (count === 0) repeatTimer.stop() }
            onCanceled: { count = 0; repeatTimer.stop() }
        }
    }
    Rectangle {
        id: btnRot
        x: 610; y: 240; width: 140; height: 90
        radius: 14
        color: rotArea.count > 0 ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u21BB"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MultiPointTouchArea {
            id: rotArea
            anchors.fill: parent
            mouseEnabled: true
            property int count: 0
            onPressed: { count++; game.tryRotate() }
            onReleased: count = Math.max(0, count - touchPoints.length)
            onCanceled: count = 0
        }
    }
    Rectangle {
        id: btnDrop
        x: 610; y: 350; width: 140; height: 90
        radius: 14
        color: dropArea.count > 0 ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u21E9"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MultiPointTouchArea {
            id: dropArea
            anchors.fill: parent
            mouseEnabled: true
            property int count: 0
            onPressed: { count++; game.hardDrop() }
            onReleased: count = Math.max(0, count - touchPoints.length)
            onCanceled: count = 0
        }
    }

    // appui sur le plateau = rotation (reflexe mobile). z -1 : sous le
    // canvas (non interactif) et sous l'overlay game over — Rejouer reste
    // cliquable, aucun risque de vol de clic.
    MultiPointTouchArea {
        anchors.fill: fieldCanvas
        z: -1
        mouseEnabled: true
        onPressed: game.tryRotate()
    }
}
