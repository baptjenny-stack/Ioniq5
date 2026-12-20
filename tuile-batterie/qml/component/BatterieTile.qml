// TWEAKS_PAYLOAD_260128
// SPDX-License-Identifier: AGPL-3.0-only
import QtQuick 2.0
import "common"
import "battmon"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root
    width: 306
    height: 249
    signal clicked()

    // ---- etat batterie : collecte centralisee dans BattMon (singleton) ---
    // le singleton survit a la navigation ; la session AC aussi
    readonly property bool serviceOk: BattMon.serviceOk
    readonly property bool battValid: BattMon.battValid
    readonly property int battMinC: BattMon.battMinC
    readonly property bool socValid: BattMon.socValid
    readonly property bool chgAC: BattMon.chgAC
    readonly property bool chgDC: BattMon.chgDC
    readonly property bool charging: BattMon.charging
    readonly property string chgMode: BattMon.chgMode
    readonly property real kwShown: BattMon.kwShown

    Component.onCompleted: BattMon.refresh()   // demarre la collecte au boot

    readonly property string tempText: battValid ? battMinC + "\u00b0C" : "--"
    // 1 decimale < 99.9 kW, arrondi au-dessus ; 0 kW hors charge
    function fmtKw(v) {
        return v < 99.9 ? v.toFixed(1) : Math.round(v)
    }
    readonly property string kwText: (charging && kwShown > 0)
                                     ? fmtKw(kwShown) + " kW"
                                     : (charging ? "--" : "0 kW")

    Q_ThemeImage {
        id: bg
        anchors.centerIn: parent
        themeSource: mouseArea.pressed ? defineModel.home_bg_icon_p : defineModel.home_bg_icon_n
    }

    // ---- texte a degrade vertical (vert-teal -> cyan -> bleu) ----------
    // tranches clippees : chaque bande recoit la couleur du gradient
    // geometrie usine : les 2 valeurs DANS le carre blanc, 30 px + tag sous le carre
    readonly property int valFs: 30

    function gcol(t) {
        var top = [0x1F, 0xB3, 0xA0]
        var mid = [0x1E, 0xC1, 0xD1]
        var bot = [0x13, 0xB1, 0xE1]
        var a = t < 0.5 ? top : mid
        var b = t < 0.5 ? mid : bot
        var u = t < 0.5 ? t * 2 : (t - 0.5) * 2
        return Qt.rgba(a[0]/255 + (b[0]-a[0])/255*u,
                       a[1]/255 + (b[1]-a[1])/255*u,
                       a[2]/255 + (b[2]-a[2])/255*u, 1)
    }

    // couleur temperature : bleu fonce (-10) -> bleu clair (20) -> vert (21)
    // -> jaune (~30) -> rouge (40, et au-dela) ; identique a BatteriePage
    function mixc(a, b, u) {
        return [a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u]
    }
    function tempColor(t) {
        var c
        if (t <= -10) c = [23, 84, 166]
        else if (t <= 20) c = mixc([23, 84, 166], [86, 180, 233], (t + 10) / 30)
        else if (t <= 21) c = mixc([86, 180, 233], [34, 180, 84], t - 20)
        else if (t <= 40) {
            var u = (t - 21) / 19
            c = u < 0.5 ? mixc([34, 180, 84], [234, 179, 8], u * 2)
                        : mixc([234, 179, 8], [214, 40, 40], (u - 0.5) * 2)
        } else c = [214, 40, 40]
        return Qt.rgba(c[0] / 255, c[1] / 255, c[2] / 255, 1)
    }

    Text {
        id: tempRef
        visible: false
        text: root.tempText
        font.pixelSize: root.valFs
        font.bold: true
    }

    Text {
        id: kwRef
        visible: false
        text: root.kwText
        font.pixelSize: root.valFs
        font.bold: true
    }

    // temperature + puissance : les deux DANS le carre blanc (centre y=100)
    Item {
        id: boxGrad
        anchors.horizontalCenter: parent.horizontalCenter
        y: 100 - height / 2
        width: Math.max(tempRef.width, kwRef.width)
        height: tempRef.height + kwRef.height + 6
        scale: boxFit
        transformOrigin: Item.Center
        // securite : tient dans ~124 px moins la marge, quelle que soit la valeur
        readonly property real boxFit: Math.min(
            1,
            108 / Math.max(1, width),
            104 / Math.max(1, height))

        // temperature : couleur thermique unique, selon la valeur reelle
        Text {
            x: (boxGrad.width - tempRef.width) / 2
            y: 0
            width: tempRef.width
            height: tempRef.height
            text: root.tempText
            font.pixelSize: root.valFs
            font.bold: true
            color: root.battValid ? root.tempColor(root.battMinC) : "#1EC1D1"
        }

        Item {
            x: (boxGrad.width - kwRef.width) / 2
            y: tempRef.height + 6
            width: kwRef.width
            height: kwRef.height
            Repeater {
                model: 12
                Item {
                    x: 0
                    y: index * kwRef.height / 12
                    width: kwRef.width
                    height: kwRef.height / 12 + 1
                    clip: true
                    Text {
                        y: -index * kwRef.height / 12
                        text: root.kwText === "--" ? "--" : root.kwText
                        font.pixelSize: root.valFs
                        font.bold: true
                        color: root.gcol(index / 11.0)
                    }
                }
            }
        }

        // tag AC/DC : interieur du carre, a droite de la ligne temperature
        Text {
            x: (boxGrad.width - tempRef.width) / 2 + tempRef.width + 4
            y: tempRef.height - height - 2
            text: root.chgMode
            font.pixelSize: 13
            font.bold: true
            color: "#9A9A9A"
            visible: root.kwText !== "--" && root.chgMode !== ""
        }
    }

    // nom sous le carre : element copie du BatteryTile SCOURGE (label
    // "Battery") — chez SCOURGE centre a icon.bottom + 38 = y 188 ; meme
    // QFont/constante, pas de couleur (defaut QText, comme la photo)
    QText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 188 - height / 2
        text: "Batterie"
        font.pixelSize: ConstantModel.FONT_SIZE_39
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
