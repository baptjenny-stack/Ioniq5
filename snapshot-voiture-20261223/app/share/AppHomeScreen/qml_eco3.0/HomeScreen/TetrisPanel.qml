// TetrisPanel.qml — v42.3 TEST SCOURGE : tetris solo en overlay plein ecran.
// Du QML pur : ni daemon, ni HTTP, ni fichier, ni AppPHEVModel — le metier
// batterie est intouchable. Ouverture : bouton « Tetris » de la carte
// temperature ; fermeture : bouton « Quitter ». Retour arriere complet =
// supprimer ce fichier + le bouton + l'instance TetrisPanel de BatteriePage.
// Etape 2 (non codee) : duel 2 joueurs en ecran splitté (MultiPointTouchArea,
// le tactile SiW est multitouch type-B, verifie le 23/12).
// v42.5 : controles recales — l'ancien y 640 tombait hors ecran (panneau
// 630 px = 720 - barre native 90). Clusters lateraux + Quit en haut droite,
// appui plateau = rotation, repetition en maintenant gauche/droite.
import QtQuick 2.0

Rectangle {
    id: panel
    color: "#12181D"

    // ---- constantes de jeu -------------------------------------------------
    readonly property int cols: 10
    readonly property int rows: 20
    readonly property int cell: 27
    readonly property int fieldW: cols * cell      // 270
    readonly property int fieldH: rows * cell      // 540
    readonly property int fieldX: (1920 - fieldW) / 2   // 825
    readonly property int fieldY: 70

    // ---- etat --------------------------------------------------------------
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
        nextIdx = Math.floor(Math.random() * 7)
        spawn()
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
        if (over || !cur) return
        if (!collide(cur.x + dx, cur.y, cur.cells)) {
            cur.x += dx
            fieldCanvas.requestPaint()
        }
    }

    function softStep() {
        // gravite : descend d'une ligne, sinon verrouille
        if (over || !cur) return
        if (!collide(cur.x, cur.y + 1, cur.cells)) {
            cur.y++
            fieldCanvas.requestPaint()
        } else {
            lockNow()
        }
    }

    function hardDrop() {
        if (over || !cur) return
        while (!collide(cur.x, cur.y + 1, cur.cells)) cur.y++
        lockNow()
    }

    function tryRotate() {
        if (over || !cur) return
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
        running: panel.visible && !panel.over
        onTriggered: panel.softStep()
    }

    onVisibleChanged: if (visible) newGame()

    // ---- rendu du terrain --------------------------------------------------
    Canvas {
        id: fieldCanvas
        x: panel.fieldX
        y: panel.fieldY
        width: panel.fieldW
        height: panel.fieldH

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            // fond + grille
            ctx.fillStyle = "#0C1116"
            ctx.fillRect(0, 0, width, height)
            ctx.strokeStyle = "#1D262D"
            ctx.lineWidth = 1
            for (var c = 1; c < panel.cols; c++) {
                ctx.beginPath()
                ctx.moveTo(c * panel.cell, 0)
                ctx.lineTo(c * panel.cell, height)
                ctx.stroke()
            }
            for (var r = 1; r < panel.rows; r++) {
                ctx.beginPath()
                ctx.moveTo(0, r * panel.cell)
                ctx.lineTo(width, r * panel.cell)
                ctx.stroke()
            }
            // cellules verrouillees
            var i, gx, gy
            for (i = 0; i < panel.grid.length; i++) {
                if (panel.grid[i] < 0) continue
                gx = i % panel.cols
                gy = Math.floor(i / panel.cols)
                drawCell(ctx, gx, gy, panel.shapes[panel.grid[i]].c)
            }
            // piece courante
            if (panel.cur && !panel.over) {
                for (i = 0; i < panel.cur.cells.length; i++) {
                    gy = panel.cur.y + panel.cur.cells[i][1]
                    if (gy < 0) continue
                    gx = panel.cur.x + panel.cur.cells[i][0]
                    drawCell(ctx, gx, gy, panel.shapes[panel.cur.idx].c)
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
        x: panel.fieldX + panel.fieldW + 40
        y: panel.fieldY
        width: 120
        height: 90
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var s = panel.shapes[panel.nextIdx]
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

    // ---- entete ------------------------------------------------------------
    Text {
        x: 30; y: 18
        text: "TETRIS"
        font.pixelSize: 30; font.bold: true
        color: "#E8EEF2"
    }
    Text {
        x: 260; y: 24
        text: "Score " + panel.score + "  \u00b7  lignes " + panel.lines
        font.pixelSize: 22
        color: "#8A949E"
    }

    Rectangle {
        id: quitButton
        property bool pressActive: false
        // v42.5 : en haut a droite — l'ancien y 640 tombait HORS ECRAN
        // (panneau 630 px de haut : ecran 720 - barre native 90)
        x: 1740; y: 10
        width: 140; height: 52
        radius: 26
        color: quitMouse.pressed && pressActive ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: "Quitter"
            font.pixelSize: 22; font.bold: true
            color: "#E8EEF2"
        }
        MouseArea {
            id: quitMouse
            anchors.fill: parent
            onPressed: quitButton.pressActive = true
            onPositionChanged: if (!containsMouse) quitButton.pressActive = false
            onReleased: {
                if (quitButton.pressActive) panel.visible = false
                quitButton.pressActive = false
            }
        }
    }

    // ---- game over ---------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        visible: panel.over
        // v42.3.1 : Qt.rgba() en BINDING — une chaine "rgba(...)" literal est
        // refusee par le compilateur QML strict sur une propriete color
        // (« Invalid property assignment: color expected », ligne 291) ;
        // l'echec de compilation de TetrisPanel tuait BatteriePage ET LA PAGE
        // PRINCIPALE ENTIERE (ecran noir, map/nav/media intactes) —
        // reproduit et verifie sur moteur QML local le 23/12
        color: Qt.rgba(10/255.0, 14/255.0, 18/255.0, 0.86)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 260
            text: "PERDU"
            font.pixelSize: 54; font.bold: true
            color: "#E25555"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 340
            text: "score " + panel.score + " \u00b7 " + panel.lines + " lignes"
            font.pixelSize: 26
            color: "#E8EEF2"
        }
        Rectangle {
            id: againButton
            property bool pressActive: false
            anchors.horizontalCenter: parent.horizontalCenter
            y: 430
            width: 240; height: 60
            radius: 30
            color: againMouse.pressed && pressActive ? "#2A353D" : "#1D262D"
            border.color: "#3A4750"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "Rejouer"
                font.pixelSize: 26; font.bold: true
                color: "#E8EEF2"
            }
            MouseArea {
                id: againMouse
                anchors.fill: parent
                onPressed: againButton.pressActive = true
                onPositionChanged: if (!containsMouse) againButton.pressActive = false
                onReleased: {
                    if (againButton.pressActive) panel.newGame()
                    againButton.pressActive = false
                }
            }
        }
    }

    // ---- controles tactiles v42.5 ------------------------------------------
    // Le panneau fait 630 px de haut (720 - barre native 90) : les boutons
    // ne tiennent pas sous le terrain (70 + 540 = 610). Clusters lateraux :
    // deplacements a gauche du plateau, rotation/drop a droite.
    Timer {
        id: repeatTimer
        property int dir: 0
        interval: 150; repeat: true; running: false
        onTriggered: if (dir !== 0) panel.move(dir)
    }

    Rectangle {
        id: btnLeft
        x: 460; y: 290; width: 140; height: 90
        radius: 14
        color: leftMouse.pressed ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u2190"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MouseArea {
            id: leftMouse
            anchors.fill: parent
            onPressed: { panel.move(-1); repeatTimer.dir = -1; repeatTimer.restart() }
            onReleased: repeatTimer.stop()
            onCanceled: repeatTimer.stop()
        }
    }
    Rectangle {
        id: btnRight
        x: 620; y: 290; width: 140; height: 90
        radius: 14
        color: rightMouse.pressed ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u2192"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MouseArea {
            id: rightMouse
            anchors.fill: parent
            onPressed: { panel.move(1); repeatTimer.dir = 1; repeatTimer.restart() }
            onReleased: repeatTimer.stop()
            onCanceled: repeatTimer.stop()
        }
    }
    Rectangle {
        id: btnRot
        x: 1220; y: 240; width: 140; height: 90
        radius: 14
        color: rotMouse.pressed ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u21BB"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MouseArea { id: rotMouse; anchors.fill: parent; onPressed: panel.tryRotate() }
    }
    Rectangle {
        id: btnDrop
        x: 1220; y: 350; width: 140; height: 90
        radius: 14
        color: dropMouse.pressed ? "#2A353D" : "#1D262D"
        border.color: "#3A4750"; border.width: 1
        Text { anchors.centerIn: parent; text: "\u21E9"; font.pixelSize: 40; font.bold: true; color: "#E8EEF2" }
        MouseArea { id: dropMouse; anchors.fill: parent; onPressed: panel.hardDrop() }
    }

    // appui sur le plateau = rotation (reflexe mobile). z -1 : sous le
    // canvas (non interactif) et sous l'overlay game over — Rejouer reste
    // cliquable, aucun risque de vol de clic.
    MouseArea {
        anchors.fill: fieldCanvas
        z: -1
        onClicked: panel.tryRotate()
    }

    // le terrain separe le score des controles ; le plafond est a 610
    Rectangle {
        x: panel.fieldX - 2
        y: panel.fieldY - 2
        width: panel.fieldW + 4
        height: panel.fieldH + 4
        color: "transparent"
        border.color: "#2A353D"
        border.width: 2
    }
}
