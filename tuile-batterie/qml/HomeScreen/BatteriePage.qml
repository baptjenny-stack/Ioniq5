// TWEAKS_PAYLOAD_260128
// SPDX-License-Identifier: AGPL-3.0-only
import QtQuick 2.0
import "../component"
import "../component/common"
import "../component/battmon"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root
    width: AppHomeModel.isWideScr ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT - ConstantModel.MENU_BAR_Y

    signal goHome()

    // V39PROBE (temporaire) : sonde AppPHEVModel -> collecteur HTTP du PC
    property string _v39url: "http://127.0.0.1:8098/v39probe"
    property int _v39polls: 0
    function _v39post(tag, data) {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", _v39url + "?tag=" + tag + "&d=" + encodeURIComponent(data), true)
        xhr.send()
    }
    Component.onCompleted: {
        _v39post("boot", "hasModel=" + (typeof AppPHEVModel !== "undefined"))
        _v39timer.restart()
    }
    ListView {
        id: _v39lv
        x: -100; y: -100; width: 400; height: 2000
        model: (typeof AppPHEVModel !== "undefined" && AppPHEVModel !== null)
               ? AppPHEVModel.ecodrivingHistory : null
        onCountChanged: _v39post("lvcount", "count=" + count)
        delegate: Item {
            width: 400; height: 10
            Component.onCompleted: {
                var s = "idx=" + index
                        + " hasMD=" + (typeof modelData !== "undefined")
                if (typeof modelData !== "undefined") { try { s += " md=" + JSON.stringify(modelData) } catch (e) {} }
                s += " date=" + (typeof dateTxt !== "undefined" ? dateTxt : "noRole")
                s += " avg=" + (typeof avgTxt !== "undefined" ? avgTxt : "noRole")
                _v39post("trip", s)
            }
        }
    }
    Timer { id: _v39timer; interval: 5000; repeat: true; triggeredOnStart: true; running: false
        onTriggered: {
            _v39polls++
            if (_v39polls > 24) { stop(); return }
            if (typeof AppPHEVModel === "undefined") { _v39post("poll", "no-model") ; return }
            var m = AppPHEVModel.ecodrivingHistory
            var c = (m && m.count !== undefined) ? m.count : -1
            var s = "count=" + c + " unit=" + AppPHEVModel.unitForDrivingHistory
            if (m && c > 0 && m.get) {
                try {
                    s += " t0=" + JSON.stringify(m.get(0))
                    if (c > 1) s += " tLast=" + JSON.stringify(m.get(c - 1))
                } catch (e) { s += " noGet:" + e }
            }
            _v39post("poll", s)
        }
    }

    property bool requested: false
    property bool atOtherApp: typeof AppHomeModel !== "undefined"
                               ? AppHomeModel.isAtOtherApp : false
    property int homeSeq: 0

    // Fix tuiles mortes au 1er clic apres boot (cf. WifiPage) : les
    // Connections ferment la page au changement d'ecran, le gate n'est
    // plus necessaire.
    visible: requested
    focus: visible
    enabled: !(typeof AppHomeModel !== "undefined"
               && AppHomeModel.sysPopupShowing)

    function open() {
        requested = true
    }
    function close() {
        requested = false
    }

    Connections {
        target: (typeof AppHomeModel !== "undefined") ? AppHomeModel : null
        onButtonBackClicked: root.close()
        onIsAtOtherAppChanged: if (AppHomeModel.isAtOtherApp) root.close()
        onCurrentScreenChanged: root.close()
        onCurrentHomeAdvancedPageIdxChanged: root.close()
    }
    onHomeSeqChanged: if (homeSeq > 0) close()

    // ---- etat batterie : collecte centralisee dans BattMon (singleton) ---
    // le singleton survit au dechargement de la grille : l'historique aussi
    readonly property bool serviceOk: BattMon.serviceOk
    readonly property bool battValid: BattMon.battValid
    readonly property int battMinC: BattMon.battMinC
    // v31.4 : temperature exterieure — source HMI appClimateModel.ambienTemp
    // (la meme valeur que le tableau de bord), poussee au daemon toutes les
    // 10 s (POST /env) pour l'historisation des sessions.
    readonly property string ambTempStr: {
        if (typeof appClimateModel !== "undefined"
                && appClimateModel.ambienTemp !== undefined
                && appClimateModel.ambienTemp !== null
                && String(appClimateModel.ambienTemp) !== "")
            return String(appClimateModel.ambienTemp)
        return ""
    }
    readonly property real ambTempC: {
        var v = parseFloat(String(root.ambTempStr).replace(",", "."))
        return (isNaN(v) || v < -50 || v > 60) ? -999 : v
    }
    function fmtAmbTemp(v) {
        return (v % 1 === 0) ? Math.round(v) : v.toFixed(1)
    }
    readonly property bool chargeValid: BattMon.chargeValid
    readonly property real chargeKw: BattMon.chargeKw
    readonly property bool socValid: BattMon.socValid
    readonly property real socPct: BattMon.socPct

    readonly property bool chgSts: BattMon.chgSts
    readonly property bool chgAC: BattMon.chgAC
    readonly property bool chgDC: BattMon.chgDC
    readonly property bool charging: BattMon.charging
    readonly property string chgMode: BattMon.chgMode

    // v18 : detection theme jour/nuit (meme logique que la page battery
    // SCOURGE) — la nuit, le fond photo est masque ; v30 : boxes et
    // boutons en gris B4B4B4 la nuit (anti-eblouissement), jour inchange
    readonly property bool pageNight: {
        if (typeof AppHomeModel === "undefined") return false
        if (AppHomeModel.dayLightSuffix === undefined) return false
        return AppHomeModel.dayLightSuffix !== "#GUI_DAY"
    }
    readonly property color boxColor: pageNight ? "#2E3236" : "#CCFFFFFF"

    // v30 : fonds des boutons Home / Kill log et chips desactivees
    // (Start/Port blocked) — blancs fixes le jour, gris la nuit
    readonly property color btnBg: pageNight ? "#3A4046" : "#FFFFFF"
    readonly property color btnBgPressed: pageNight ? "#4A5056" : "#E6E6E6"
    readonly property color btnBgDisabled: pageNight ? "#33383D" : "#F1F6F8"
    // v49 : nuit sombre anti-eblouissement (meme traitement que la tuile
    // wifi v9.1) : cartes #2E3236, textes clairs, grilles ardoise ;
    // jour strictement inchange.
    readonly property color inkMain:   pageNight ? "#D8DCE0" : "#000000"
    readonly property color inkDark:   pageNight ? "#D8DCE0" : "#333C44"
    readonly property color inkSub:    pageNight ? "#A8B0B8" : "#5F747D"
    readonly property color boxBorder: pageNight ? "#4A5056" : "#C8C8C8"
    readonly property color gridLine:  pageNight ? "#3A4046" : "#E0E0E0"
    readonly property color gridZero:  pageNight ? "#5A646E" : "#8A949E"
    readonly property color rowDivider: pageNight ? "#3A4046" : "#E1E5E9"
    readonly property color rowPressed: pageNight ? "#3A4046" : "#E0F2FC"

    // v32 : couleurs du trace rejeu — le gris #808991 disparait sur le fond
    // de carte nuit #B4B4B4 ; la nuit on passe a l'ardoise foncée, jour inchange
    // v40 : rejeu en violet aurore — une seule identite pour « souvenir
    // rejoue », punchy, distincte du live (teal AC / bleu DC / orange ETA) ;
    // le violet tient le contraste sur les boxes grises de nuit comme sur
    // le blanc du jour — pas de variante nuit necessaire
    readonly property color replayStroke: "#7C3AED"
    readonly property color replayGap: pageNight ? "#5B21B6" : "#A78BFA"
    // v42.2 : la ROUTE a sa couleur — l'ambre, la famille traction (meme
    // teinte que le trace live hors charge) ; la charge garde le violet
    readonly property color replayDriveStroke: pageNight ? "#F59E0B" : "#D97706"
    readonly property color replayDriveGap: pageNight ? "#8A5A0E" : "#F0C687"
    // v42.2 : le grand graphe du bas affiche la TRACTION (ambre) des qu'on
    // n'est pas en charge de recharge — direct hors charge comme rejeu d'une
    // session route ; la charge DC/AC garde le trace AC/DC
    readonly property bool powerTractionMode: !root.charging
        && (!root.replayActive || (root.replayMeta
                                   && root.replayMeta.mode === "DRIVE"))
    // v47.2 : la fenetre km (20/50/100, boutons du titre) sert au temps
    // reel ET au rejeu d'une session route — cachee en charge et en
    // rejeu de charge (leur fenetre reste en temps)
    readonly property bool kmZoomVisible: root.powerTractionMode
        && (!root.replayActive
            || (root.replayMeta && root.replayMeta.mode === "DRIVE"))
    function replayStrokeColor() {
        return (root.replayMeta && root.replayMeta.mode === "DRIVE")
               ? root.replayDriveStroke : root.replayStroke
    }
    function replayGapColor() {
        return (root.replayMeta && root.replayMeta.mode === "DRIVE")
               ? root.replayDriveGap : root.replayGap
    }
    // v42.2 : [5] = kw_src en charge MAIS speed_kph en route (format
    // « charge-replay compatible » du /drivehistory) — la route n'a aucun
    // sample reconstruit (tout est mesure CAN) : jamais de pointille src.
    // Les ponts de trous > 180 s restent pointilles (honnête : non mesuré).
    function replaySrcOf(a) {
        if (root.replayMeta && root.replayMeta.mode === "DRIVE") return 0
        return a.length > 5 ? a[5] : 0
    }

    readonly property real estKw: BattMon.estKw
    readonly property real capacityKwh: BattMon.capacityKwh
    readonly property real kwShown: BattMon.kwShown

    // ---- historique : puissance/soc 600 pts a 4 s = 40 min (par session) --
    // temperature : horodatee, 2 h glissantes, collectee en permanence
    // fenetre visible (v38) : adaptee au rythme de collecte — 150 pts en
    // charge (4 s = 10 min), 60 pts hors charge (30 s = 30 min) ; glisser
    // = reculer dans l'historique au-dela de la fenetre, "Direct" = live
    readonly property int maxSamples: BattMon.maxSamples
    readonly property var tempHist: BattMon.tempHist
    readonly property var tempHistT: BattMon.tempHistT
    readonly property var kwHist: BattMon.kwHist
    readonly property var chgModeHist: BattMon.chgModeHist
    readonly property var socHist: BattMon.socHist
    readonly property var socHistT: BattMon.socHistT
    // v42.2 : hors charge 180 pts = 30 min a 10 s (le trace traction) ;
    // la charge reste 150 pts a 4 s = 10 min
    readonly property int viewW: root.charging ? 150 : 180
    // v42.4 : fenetre du graphe puissance DISTINCTE de viewW (partage par
    // le canvas temperature) — hors charge 900 pts = 30 min a 2 s (le log
    // route passe aussi a 2 s) ; la charge garde 150 pts = 10 min a 4 s
    readonly property int kwViewW: root.charging ? 150 : 900
    // v47 : fenetre du graphe traction en KILOMETRES (20/50/100 km,
    // boutons dans la barre de titre) — remplace la fenetre temps 30 min
    // pour la branche traction ; kwViewW reste pour la charge et le rejeu
    property int kmView: 20
    onKmViewChanged: chargeCanvas.requestPaint()
    // v38 : repaint des deux graphes a la bascule charge <-> arret
    onViewWChanged: { chargeCanvas.requestPaint(); tempCanvas.requestPaint() }
    property bool followLive: true
    property int backOffset: 0

    // pan independant du graphe temperature (historique 2 h, plus profond que
    // celui de la puissance) ; le graphe puissance garde son propre recul
    property bool tempFollowLive: true
    property int tempBackOffset: 0

    function panTempBy(dFrac) {
        if (root.replayActive) return   // v31.2 : session entiere toujours visible
        var maxBack = Math.max(0, tempHist.length - viewW)
        var v = Math.round(tempBackOffset + dFrac * root.viewW)
        if (v < 0) v = 0
        if (v > maxBack) v = maxBack
        tempBackOffset = v
        tempFollowLive = (v === 0)
        tempCanvas.requestPaint()
    }

    function tempGoLive() {
        tempBackOffset = 0
        tempFollowLive = true
        tempCanvas.requestPaint()
    }

    // pan independant du mini-graphe SOC (v22 : historique 2 h horodate,
    // fenetre etiree sur les points visibles)
    property bool socFollowLive: true
    property int socBackOffset: 0

    function panSocBy(dFrac) {
        if (root.replayActive) {
            // v31.2 : rejeu — fenetre de 600 s dans la session (ech. de 30 s)
            var rvis = Math.min(root.replayViewSoc, root.replaySamples.length)
            var rmax = Math.max(0, root.replaySamples.length - rvis)
            var rv = Math.round(socBackOffset + dFrac * root.replayViewSoc)
            if (rv < 0) rv = 0
            if (rv > rmax) rv = rmax
            socBackOffset = rv
            socFollowLive = (rv === 0)
            socCanvas.requestPaint()
            return
        }
        var maxBack = Math.max(0, socHist.length - 20)   // garde ~20 pts visibles
        var v = Math.round(socBackOffset
                           + dFrac * (root.socHist.length - root.socBackOffset))
        if (v < 0) v = 0
        if (v > maxBack) v = maxBack
        socBackOffset = v
        socFollowLive = (v === 0)
        socCanvas.requestPaint()
    }

    function socGoLive() {
        socBackOffset = 0
        socFollowLive = true
        socCanvas.requestPaint()
    }

    // v31.2 : trace d'une courbe de rejeu avec reconstruction des coupures
    // contact : un ecart > 180 s entre deux echantillons = segment pointille
    // (interpolation lineaire avant/apres, comme l'integration du daemon).
    // pts = [[x(px), y(px), t(s)], ...] deja filtres et fenetres.
    // v31.3 : pointilles dessines a la main — ctx.setLineDash n'existe pas
    // dans le Canvas du Qt 5.4 embarque (TypeError => aucune courbe tracee).
    function dashSeg(ctx, x0, y0, x1, y1) {
        var dx = x1 - x0, dy = y1 - y0
        var L = Math.sqrt(dx * dx + dy * dy)
        if (L <= 0) return
        var ux = dx / L, uy = dy / L
        var s = 0
        while (s < L) {
            var e = s + 5
            if (e > L) e = L
            ctx.beginPath()
            ctx.moveTo(x0 + ux * s, y0 + uy * s)
            ctx.lineTo(x0 + ux * e, y0 + uy * e)
            ctx.stroke()
            s = e + 4
        }
    }
    function strokeReplayPath(ctx, pts) {
        var GAP_S = 180
        var i
        ctx.save()
        ctx.lineJoin = "round"; ctx.lineCap = "round"
        ctx.strokeStyle = root.replayStrokeColor()
        var started = false
        for (i = 0; i < pts.length; i++) {
            // v41 : pts = [x, y, t] ou [x, y, t, src] — src=1 = echantillon
            // reconstruit dSOC (le kw "menteur" du 23/12) : segment pointille
            var srcHere = pts[i].length > 3 ? pts[i][3] : 0
            var srcPrev = (i > 0 && pts[i - 1].length > 3) ? pts[i - 1][3] : 0
            if (!started) {
                ctx.beginPath()
                ctx.moveTo(pts[i][0], pts[i][1])
                started = true
            } else if (pts[i][2] - pts[i - 1][2] > GAP_S
                       || srcHere >= 1 || srcPrev >= 1) {
                ctx.stroke()                       // segment solide jusqu'a i-1
                ctx.strokeStyle = root.replayGapColor()
                dashSeg(ctx, pts[i - 1][0], pts[i - 1][1],
                        pts[i][0], pts[i][1])      // pont reconstruit pointille
                ctx.strokeStyle = root.replayStrokeColor()
                ctx.beginPath()
                ctx.moveTo(pts[i][0], pts[i][1])
            } else {
                ctx.lineTo(pts[i][0], pts[i][1])
            }
        }
        if (started) ctx.stroke()
        ctx.restore()
    }

    // ---- v31 rejeu des sessions DC (daemon : /sessions + /history) -------
    // le rejeu n'est qu'un habillage d'affichage : BattMon continue de
    // collecter SOC/temperature/puissance en tache de fond. Sorties :
    // retaper le bouton ("Stop rejeu"), le "● Direct" des graphes, ou le
    // demarrage d'une charge reelle (auto-exit dans le timer 1 s).
    property bool replayActive: false
    // v31.2 : prix fige pendant un rejeu (prix enregistre si present)
    property real replayPrice: -1
    // v31.2 : fenetre defilante dans la session rejouee — mecanique du live
    // reutilisee ; offsets en echantillons de 30 s, 0 = fin de session
    readonly property int replayViewPow: 20   // 600 s visibles (graphe kW)
    readonly property int replayViewSoc: 20   // 600 s visibles (mini SOC)
    property var replaySamples: []            // [t,soc,kw,temp,ext,src] par
                                              // echantillon (src: v41 kw_src)
    property var replayKmAt: []               // v47.2 : km cumules par
                                              // echantillon (rejeu ROUTE —
                                              // reconstruits depuis speed_kph)
    property var replayMeta: null             // resume /history (energy, soc_end…)
    property var sesMenuItems: []             // liste /sessions (menu deroulant)
    property bool sesMenuOpen: false
    property bool sesLoading: false
    // v39 : journal de bord — sessions de ROUTE (daemon /drivesessions +
    // /drivehistory), 2e colonne du menu Rejouer a droite de la recharge
    property var driveMenuItems: []
    property bool driveLoading: false
    // v40 : etat du bloc "drive" du /status (poll 2 s) — bouton session
    // manuelle
    property bool driveActive: false
    property bool driveManual: false

    function fmtSessionDate(ms) {
        if (!ms || ms <= 0) return ""
        var d = new Date(ms)
        var jours = ["dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam."]
        var p = function(x) { return x < 10 ? "0" + x : "" + x }
        return jours[d.getDay()] + " " + p(d.getDate()) + "/" + p(d.getMonth() + 1)
               + " " + p(d.getHours()) + ":" + p(d.getMinutes())
    }
    function replayChipText() {
        // v42b : racourcie — plus de prefixe « Historique · … » : le bouton
        // Session route vit desormais en symetrie de Rejouer et la chip doit
        // tenir entre les deux ; le « Stop rejeu » bleu a cote suffit de
        // contexte. Date + duree (+ km sur un trajet).
        if (!replayMeta) return ""
        var t = fmtSessionDate(replayMeta.start_epoch_ms)
        if (replayMeta.duration_s > 0)
            t += " (" + BattMon.fmtDur(replayMeta.duration_s / 60.0) + ")"
        if (replayMeta.mode === "DRIVE" && replayMeta.dist_km !== undefined
                && replayMeta.dist_km > 0)
            t += " \u00b7 " + replayMeta.dist_km.toFixed(1) + " km"
        return t
    }
    // v35 : SOC de depart -> fin d'une session (menu deroulant + box session)
    // withEnd : "09 % → 85 %" (menu) sinon "09 → 85 %" (box)
    function fmtSocRange(a, b, withEnd) {
        if (a === undefined || b === undefined || a < 0 || b < 0) return ""
        var p2 = function(x) { x = Math.round(x); return x < 10 ? "0" + x : "" + x }
        return withEnd ? p2(a) + " % \u2192 " + p2(b) + " %"
                       : p2(a) + " \u2192 " + p2(b) + " %"
    }
    function sesFetchList() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            sesLoading = false
            if (xhr.status !== 200) { sesMenuItems = []; return }
            try {
                var dd = JSON.parse(xhr.responseText)
                sesMenuItems = dd.sessions || []
            } catch (e) { sesMenuItems = [] }
        }
        sesLoading = true
        xhr.open("GET", "http://127.0.0.1:8088/sessions")
        xhr.send()
    }
    function loadReplay(file) {
        sesMenuOpen = false
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var dd = JSON.parse(xhr.responseText)
                if (!dd.ok || !dd.exists) return
                replaySamples = dd.samples || []
                replayKmAt = []             // v47.2 : rejeu de CHARGE — pas de km
                replayMeta = dd
                // v31.2 : prix fige pour le rejeu (prix enregistre si present)
                replayPrice = (dd.price_eur_kwh !== undefined
                               && dd.price_eur_kwh >= 0)
                              ? dd.price_eur_kwh : costBox.priceKwh
                replayActive = replaySamples.length >= 2
                backOffset = 0; tempBackOffset = 0; socBackOffset = 0
                followLive = true; tempFollowLive = true; socFollowLive = true
                chargeCanvas.requestPaint()
                tempCanvas.requestPaint()
                socCanvas.requestPaint()
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8088/history?file=" + file)
        xhr.send()
    }
    // v39 : liste des trajets (miroir de sesFetchList pour la 2e colonne)
    function driveFetchList() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            driveLoading = false
            if (xhr.status !== 200) { driveMenuItems = []; return }
            try {
                var dd = JSON.parse(xhr.responseText)
                driveMenuItems = dd.drives || []
            } catch (e) { driveMenuItems = [] }
        }
        driveLoading = true
        xhr.open("GET", "http://127.0.0.1:8088/drivesessions")
        xhr.send()
    }
    // v39 : rejeu d'un trajet — memes canevas que la charge (index 3 =
    // batt_min, 4 = out_temp cote daemon) ; kw signe, la courbe kW
    // n'affiche que la traction (regen visible dans kw_min du meta)
    function loadDriveReplay(file) {
        sesMenuOpen = false
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var dd = JSON.parse(xhr.responseText)
                if (!dd.ok || !dd.exists) return
                // v47.7 : decimation d'affichage au chargement (rejeu fluide,
                // demande du 29/12 : "pas besoin d'une precision de fou") —
                // ~1200 points max : chaque groupe garde son PREMIER point
                // (forme) et son |kw| MAXIMAL (les pics survivent a la
                // decimation). Le CSV reste intact, seule la VUE est decimee.
                var raw = dd.samples || []
                var dec = raw
                if (raw.length > 1200) {
                    dec = []
                    var nstep = Math.ceil(raw.length / 600)
                    for (var di = 0; di < raw.length; di += nstep) {
                        var dend = Math.min(di + nstep, raw.length)
                        var dbest = di
                        var dval = -1
                        for (var dj = di; dj < dend; dj++) {
                            var dk = typeof raw[dj][2] === "number" ? raw[dj][2] : 0
                            if (dk < 0) dk = -dk
                            if (dk >= dval) { dval = dk; dbest = dj }
                        }
                        if (dbest !== di) dec.push(raw[di])
                        dec.push(raw[dbest])
                    }
                }
                replaySamples = dec
                replayMeta = dd
                // v47.2 : km cumules reconstruits depuis la vitesse
                // (/drivehistory : [t,soc,kw,bmin,ext,kph,gear]) — trapezes
                // comme le daemon, dt plafonne a 60 s pour ne pas combler
                // les trous du log (l'axe km du rejeu est donc legerement
                // minimal apres une coupure, connu et assume)
                root.replayKmAt = []
                var rkm = 0
                for (var ki = 0; ki < replaySamples.length; ki++) {
                    if (ki > 0) {
                        var kdt = replaySamples[ki][0] - replaySamples[ki - 1][0]
                        if (kdt < 0) kdt = 0
                        if (kdt > 60) kdt = 60
                        var kv0 = (typeof replaySamples[ki - 1][5] === "number")
                                  ? replaySamples[ki - 1][5] : 0
                        var kv1 = (typeof replaySamples[ki][5] === "number")
                                  ? replaySamples[ki][5] : 0
                        rkm += (kv0 + kv1) / 2 * kdt / 3600
                    }
                    root.replayKmAt.push(rkm)
                }
                replayPrice = -1    // pas de prix archive sur un trajet
                replayActive = replaySamples.length >= 2
                backOffset = 0; tempBackOffset = 0; socBackOffset = 0
                followLive = true; tempFollowLive = true; socFollowLive = true
                chargeCanvas.requestPaint()
                tempCanvas.requestPaint()
                socCanvas.requestPaint()
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8088/drivehistory?file=" + file)
        xhr.send()
    }
    // v42 : suppression manuelle d'un log (la croix du menu rejeu) — le
    // daemon archive le fichier en backup/ (reversible) et refuse (409)
    // sur une session active ; la liste se rafraichit apres la reponse
    property string delPendingFile: ""
    property int delAnchorX: 0
    property int delAnchorY: 0
    function deleteSessionFile(file) {
        if (!file) { delPendingFile = ""; return }
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            delPendingFile = ""
            if (xhr.status === 200) {
                sesFetchList()
                driveFetchList()
            }
        }
        xhr.open("POST", "http://127.0.0.1:8088/session/delete?file=" + file)
        xhr.send()
    }
    // v40 : session de route manuelle (bouton de la barre de titre) —
    // la reponse reelle arrive par le poll /status (2 s), pas d'etat optimiste
    // v41 : spec proprietaire — UN appui tue la session route en cours a
    // l'instant t et repart de zero (le daemon /drive/start fait les deux) ;
    // plus d'alternance stop/start, plus d'etiquette "Arreter route"
    function driveManualToggle() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {}
        xhr.open("POST", "http://127.0.0.1:8088/drive/start")
        xhr.send()
    }
    function stopReplay() {
        replayActive = false
        replaySamples = []
        replayKmAt = []                 // v47.2
        replayMeta = null
        replayPrice = -1
        backOffset = 0; tempBackOffset = 0; socBackOffset = 0
        followLive = true; tempFollowLive = true; socFollowLive = true
        chargeCanvas.requestPaint()
        tempCanvas.requestPaint()
        socCanvas.requestPaint()
    }

    // age lisible sur l'axe temperature : "maintenant", "-45 min", "-1 h 30"
    function fmtAgeMin(ageMin) {
        var m = Math.round(ageMin)
        if (m <= 0) return "maintenant"
        if (m < 60) return "-" + m + " min"
        var h = Math.floor(m / 60)
        var mm = m % 60
        return "-" + h + " h" + (mm > 0 ? (mm < 10 ? " 0" : " ") + mm : "")
    }

    // v47.2 : charpente COMMUNE du graphe traction signe — temps reel et
    // rejeu d'une session route partagent exactement le meme rendu
    // (demande du 29/12, portage complet valide par QCM).
    //   v42.2 : trace traction hors charge du grand graphe (crete ambre
    //   #D97706, la couleur du cluster preheat).
    //   v47 : refonte "esprit Tesla" (photo du 29/12) — abscisses en
    //   KILOMETRES de session (fenetre 20/50/100 km), remplissage deux
    //   tons coupe a l'axe zero (ambre = acceleration, vert = regen),
    //   ligne moyenne pointillee "moy. X kW" sur la fenetre visible,
    //   graphe vide tant qu'aucune session de route n'a eu lieu depuis
    //   le boot, fige entre sessions, remis a zero a chaque nouvelle
    //   session par BattMon. L'echantillonnage vit dans BattMon — plus
    //   aucun lien avec l'ouverture de la tuile (bug du 28/12).
    //   v47.1 : remplissage DEGRADE (demande du 29/12) — ambre dense en
    //   haut s'evanouissant pres de l'axe, vert symetrique en regen.
    // Parametres : s = kw signes, kmAt = km cumules par echantillon,
    // gaps = indices commençant un trou de log (> 180 s, pont pointille
    // a la v41 — vide en temps reel), emptyMsg = message du cadre vide
    // ("" = cadre seul).
    function paintSignedKwCore(ctx, cw, ch, s, kmAt, gaps, emptyMsg) {
        var axisW = 52, botH = 26
        var plotW = cw - axisW, plotH = ch - 16 - botH
        var b = root.backOffset
        if (b > s.length - 2) b = Math.max(0, s.length - 2)
        var end = s.length - b
        var kmEnd = (kmAt.length > 0 && end >= 1) ? kmAt[end - 1] : 0
        // fenetre en kilometres : premier echantillon dans les N derniers km
        var start = end - 1
        while (start > 0 && kmEnd - kmAt[start - 1] <= root.kmView) start--
        // v47.5 : echelle sur la MASSE (percentile 98 des |kw| visibles,
        // QCM du 29/12 — demande "le pic etire l'axe, le reste est vu trop
        // petit") : un pic BREF ne tire plus l'echelle, il sort du cadre et
        // est marque (voir plus bas) ; un pic SOUTENU (2 % du temps de la
        // fenetre) reste capable d'etirer l'axe. Fenetre courte : p98 ~ max,
        // comportement d'origine conserve.
        var vals = []
        for (var i = start; i < end; i++) {
            var a = s[i] < 0 ? -s[i] : s[i]
            vals.push(a)
        }
        vals.sort(function(x, y) { return x - y })
        var p98 = vals.length > 0 ? vals[Math.floor((vals.length - 1) * 0.98)] : 1
        if (p98 < 1) p98 = 1
        var peakMax = vals.length > 0 ? vals[vals.length - 1] : 1
        var steps = [5, 10, 20, 25, 50, 75, 100, 150, 200, 250]
        var top = 1000
        for (var k = 0; k < steps.length; k++)
            if (p98 <= steps[k]) { top = steps[k]; break }
        ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
        ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
        var zeroY = ch - botH - plotH / 2
        for (var g = 0; g <= 4; g++) {
            var gy = ch - botH - g * plotH / 4
            ctx.strokeStyle = (g === 2) ? root.gridZero : root.gridLine   // l'axe zero se demarque
            ctx.beginPath(); ctx.moveTo(axisW, gy); ctx.lineTo(cw, gy); ctx.stroke()
            var val = -top + g * top / 2
            ctx.fillText(Math.round(val) + "", 2, gy + 4)
        }
        ctx.strokeStyle = root.gridLine
        ctx.strokeRect(axisW, 16, plotW, plotH)
        // pas de donnees tracables — cadre vide, message discret si fourni
        if (end - start < 2 || kmAt.length < end || kmEnd <= 0) {
            if (emptyMsg !== "") {
                ctx.fillStyle = root.inkSub; ctx.font = "13px sans-serif"
                ctx.fillText(emptyMsg, axisW + plotW / 2 - 110, zeroY - 8)
            }
            return
        }
        // v47.2 : graduations km UNIFORMES — l'axe x est lineaire en
        // kilometres (constate en reel le 29/12 : lineaire en echantillons,
        // les graduations devenaient 20/14/8/2 des que la vitesse variait).
        // Les arrets se compressent sur l'axe, comme chez Tesla.
        var winKm = kmEnd - kmAt[start]
        if (winKm < 0.001) winKm = 0.001
        for (var kk = 0; kk <= 4; kk++) {
            var kx = axisW + kk * plotW / 4
            var kmAgo = winKm * (4 - kk) / 4
            ctx.fillText(Math.round(kmAgo) + " km",
                         kx - (kk === 0 ? 32 : kk === 4 ? 26 : 16), ch - 8)
        }
        var baseY = ch - botH
        var xOf = function(j) {
            return axisW + (kmAt[j] - kmAt[start]) / winKm * plotW
        }
        var yOf = function(j) { return zeroY - (s[j] / top) * (plotH / 2) }
        // v47.1 : remplissage DEGRADE coupe a l'axe zero (demande du 29/12)
        // — ambre dense en haut (acceleration franche) s'evanouissant pres
        // de l'axe, vert symetrique en regen (dense au fond). Deux passages
        // avec clip rectangulaire.
        var fillTop = ctx.createLinearGradient(0, 16, 0, zeroY)
        fillTop.addColorStop(0, "rgba(217,119,6,0.75)")
        fillTop.addColorStop(1, "rgba(217,119,6,0.08)")
        var fillBot = ctx.createLinearGradient(0, zeroY, 0, baseY)
        fillBot.addColorStop(0, "rgba(34,180,84,0.08)")
        fillBot.addColorStop(1, "rgba(34,180,84,0.75)")
        var tracePath = function() {
            ctx.beginPath()
            ctx.moveTo(xOf(start), zeroY)
            for (var j = start; j < end; j++) ctx.lineTo(xOf(j), yOf(j))
            ctx.lineTo(xOf(end - 1), zeroY)
            ctx.closePath()
        }
        ctx.save()
        ctx.beginPath(); ctx.rect(axisW, 16, plotW, Math.max(0, zeroY - 16)); ctx.clip()
        tracePath()
        ctx.fillStyle = fillTop
        ctx.fill()
        ctx.restore()
        ctx.save()
        ctx.beginPath(); ctx.rect(axisW, zeroY, plotW, Math.max(0, baseY - zeroY)); ctx.clip()
        tracePath()
        ctx.fillStyle = fillBot
        ctx.fill()
        ctx.restore()
        // crete fine coloree par signe — v47.3 : DECIMEE au lieu de
        // supprimee. L'ancien garde (crest supprimee au-dela de ~1000
        // echantillons visibles) faisait disparaitre la ligne dans les
        // sections lentes (fenetre 50 km de ville = ~3000 ech.) : la
        // courbe paraissait delavee au balayage (constate en reel le
        // 29/12). Pas variable : ~1 segment par pixel, cout borne.
        var crestStep = Math.max(1, Math.ceil((end - start) / plotW))
        ctx.lineJoin = "round"; ctx.lineCap = "round"; ctx.lineWidth = 1.5
        // v47.5 : crete ROGNEE au cadre (un pic coupe ne doit pas deborder
        // dans la bande haute du canevas)
        ctx.save()
        ctx.beginPath(); ctx.rect(axisW, 16, plotW, plotH); ctx.clip()
        for (var j4 = start; j4 < end - 1; j4 += crestStep) {
            var j4b = j4 + crestStep < end ? j4 + crestStep : end - 1
            ctx.beginPath()
            ctx.moveTo(xOf(j4), yOf(j4))
            ctx.lineTo(xOf(j4b), yOf(j4b))
            var gapIn = false
            for (var gj2 = j4 + 1; gj2 <= j4b; gj2++)
                if (gaps.indexOf(gj2) >= 0) { gapIn = true; break }
            if (gapIn) {
                ctx.strokeStyle = "#8A949E"
                dashSeg(ctx, xOf(j4), yOf(j4), xOf(j4b), yOf(j4b))
            } else {
                ctx.strokeStyle = s[j4] >= 0 ? "#D97706" : "#15803D"
                ctx.stroke()
            }
        }
        ctx.restore()
        // legende des ponts (si un trou est visible dans la fenetre)
        var gGap = false
        for (var gj = 0; gj < gaps.length; gj++)
            if (gaps[gj] > start && gaps[gj] < end) { gGap = true; break }
        if (gGap) {
            ctx.strokeStyle = "#8A949E"; ctx.lineWidth = 1.5
            ctx.beginPath(); ctx.moveTo(axisW + 12, 26); ctx.lineTo(axisW + 26, 26); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(axisW + 30, 26); ctx.lineTo(axisW + 44, 26); ctx.stroke()
            ctx.fillStyle = root.inkSub; ctx.font = "11px sans-serif"
            ctx.fillText("trou du log", axisW + 50, 30)
        }
        // v47.5 : marqueurs des pics coupes — un triangle au bord du cadre
        // par amas (≥ ~10 px d'ecart), ambre au-dessus / vert en dessous,
        // plus l'etiquette du pic max a droite
        if (peakMax > top) {
            var lastMx = -100
            for (var mi = start; mi < end; mi++) {
                if (s[mi] > top || s[mi] < -top) {
                    var mx = xOf(mi)
                    if (mx - lastMx > 10) {
                        lastMx = mx
                        if (s[mi] > 0) {
                            ctx.fillStyle = "#B45309"
                            ctx.beginPath()
                            ctx.moveTo(mx, 20)
                            ctx.lineTo(mx - 5, 28)
                            ctx.lineTo(mx + 5, 28)
                            ctx.closePath()
                            ctx.fill()
                        } else {
                            ctx.fillStyle = "#15803D"
                            ctx.beginPath()
                            ctx.moveTo(mx, baseY - 2)
                            ctx.lineTo(mx - 5, baseY - 10)
                            ctx.lineTo(mx + 5, baseY - 10)
                            ctx.closePath()
                            ctx.fill()
                        }
                    }
                }
            }
            ctx.fillStyle = "#B45309"; ctx.font = "bold 12px sans-serif"
            ctx.fillText("\u25b2 pic " + Math.round(peakMax) + " kW hors cadre",
                         cw - 152, 26)
        }
        // ligne moyenne pointillee — moyenne kW des echantillons VISIBLES
        // de la fenetre ; pointilles dessines a la main (v31.3 :
        // ctx.setLineDash n'existe pas)
        var avg = 0
        for (var j3 = start; j3 < end; j3++) avg += s[j3]
        avg = avg / (end - start)
        var avgY = zeroY - (avg / top) * (plotH / 2)
        if (avgY >= 20 && avgY <= baseY) {
            ctx.strokeStyle = "#D97706"; ctx.lineWidth = 2
            for (var dx = axisW + 2; dx < cw - 2; dx += 14) {
                var dx2 = dx + 8
                if (dx2 > cw - 2) dx2 = cw - 2
                ctx.beginPath(); ctx.moveTo(dx, avgY); ctx.lineTo(dx2, avgY); ctx.stroke()
            }
            ctx.fillStyle = "#B45309"; ctx.font = "bold 13px sans-serif"
            var ly = avgY - 6
            if (ly < 34) ly = avgY + 17
            ctx.fillText("moy. " + avg.toFixed(0) + " kW", axisW + 10, ly)
        }
    }

    // temps reel : historiques du singleton BattMon, jamais de trou
    function paintDrvKw(ctx, cw, ch) {
        paintSignedKwCore(ctx, cw, ch, BattMon.drvKwHist, BattMon.drvKmAt,
                          [], "aucune route depuis le d\u00e9marrage")
    }

    // v47.2 : rejeu d'une session de ROUTE — le meme look v47 que le temps
    // reel (portage complet valide par QCM du 29/12). kw signe a l'index 2
    // des echantillons /drivehistory, km reconstruits a la charge du
    // fichier (replayKmAt), trous de log > 180 s marques d'un pont
    // pointille (heritage v41). Le rejeu de CHARGE garde son habillage
    // d'origine (courbe AC/DC, axe en temps).
    function paintDrvReplayKw(ctx, cw, ch) {
        var rrs = root.replaySamples
        var s = []
        var gaps = []
        for (var i = 0; i < rrs.length; i++) {
            s.push(typeof rrs[i][2] === "number" ? rrs[i][2] : 0)
            if (i > 0 && rrs[i][0] - rrs[i - 1][0] > 180) gaps.push(i)
        }
        paintSignedKwCore(ctx, cw, ch, s, root.replayKmAt, gaps, "")
    }

    function panBy(dFrac) {
        // v47.2 : traction (live OU rejeu de route — powerTractionMode
        // couvre les deux) — fenetre en km, le balayage parcourt les
        // echantillons kw (2 s en direct, 2-30 s rejoues) jusqu'au debut
        // de session. Avant (v47) : maxBack calcule sur kwHist (vide hors
        // charge), le doigt ne faisait rien en traction.
        if (root.powerTractionMode) {
            var tl = root.replayActive ? root.replaySamples.length
                                       : BattMon.drvKwHist.length
            var tmax = Math.max(0, tl - 2)
            var tv = Math.round(backOffset + dFrac * 300)   // ~10 min de trace
            if (tv < 0) tv = 0
            if (tv > tmax) tv = tmax
            backOffset = tv
            followLive = (tv === 0)
            tempCanvas.requestPaint()
            chargeCanvas.requestPaint()
            return
        }
        if (root.replayActive) {
            // v31.2 : rejeu de CHARGE — fenetre de 600 s (20 ech. de 30 s)
            var rvis = Math.min(root.replayViewPow, root.replaySamples.length)
            var rmax = Math.max(0, root.replaySamples.length - rvis)
            var rv = Math.round(backOffset + dFrac * root.replayViewPow)
            if (rv < 0) rv = 0
            if (rv > rmax) rv = rmax
            backOffset = rv
            followLive = (rv === 0)
            chargeCanvas.requestPaint()
            return
        }
        var maxBack = Math.max(0, kwHist.length - root.kwViewW)
        // la courbe suit le doigt : doigt vers la droite = recul dans l'historique
        var v = Math.round(backOffset + dFrac * root.kwViewW)
        if (v < 0) v = 0
        if (v > maxBack) v = maxBack
        backOffset = v
        followLive = (v === 0)
        tempCanvas.requestPaint()
        chargeCanvas.requestPaint()
    }

    function goLive() {
        backOffset = 0
        followLive = true
        tempBackOffset = 0
        tempFollowLive = true
        tempCanvas.requestPaint()
        chargeCanvas.requestPaint()
    }

    // valeur SOC affichee : live en direct, point survole en balayage (v22)
    function socShownText() {
        if (root.socFollowLive) return root.socValid ? root.socPct.toFixed(1) + " %" : "--"
        var s = root.socHist
        if (s.length === 0) return "--"
        var idx = s.length - 1 - root.socBackOffset
        if (idx < 0) idx = 0
        return s[idx].toFixed(1) + " %"
    }

    // rafraichissement des canevas pendant l'affichage (collecte dans BattMon)
    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.etaTick++
            if (root.replayActive && root.charging) root.stopReplay()
            // v47.7 : en rejeu les donnees sont FIGEES — plus de repaint
            // soutenu des trois canevas chaque seconde (lourd avec les
            // sessions longues, rejeu lent) : ils se repeignent au
            // pan/zoom/chargement uniquement.
            if (!root.replayActive) {
                tempCanvas.requestPaint()
                chargeCanvas.requestPaint()
                socCanvas.requestPaint()
            }
        }
    }

    // ---- preheat batterie : bouton SCOURGE, daemon http 127.0.0.1:8088 ----
    property bool phServiceOk: false
    property string phHeaterState: "idle"
    property bool phPending: false
    property bool phRequested: false
    property double phRequestedAt: 0
    property string phBlockReason: ""
    property bool phDaemonReady: false
    property bool phBattValid: false
    property real phBattMin: 0
    property bool phStopUnconfirmed: false

    // ---- trappe de charge : daemon guardrail uniquement (comme SCOURGE) ----
    property int doorState: 0
    property bool doorKnown: false
    property string doorSource: "unknown"
    property bool doorBusy: false
    property string doorMessage: ""
    property bool doorAllowedDaemon: true
    property string doorBlockReason: ""

    readonly property bool doorOpen: doorKnown && doorState === 1

    readonly property bool phReady: (typeof AppPHEVModel !== "undefined"
                && typeof AppPHEVModel.vcuEvReady !== "undefined")
                ? (AppPHEVModel.vcuEvReady === true || AppPHEVModel.vcuEvReady === 1)
                : phDaemonReady
    readonly property bool phTempHigh: phBattValid && phBattMin >= 21
    readonly property bool phOn: phPending || phRequested
                || phHeaterState === "preparing" || phHeaterState === "active"
                || phHeaterState === "starting" || phHeaterState === "stopping"
                || phHeaterState === "timeout" || phStopUnconfirmed

    function phButtonText() {
        if (phPending) return "Sending\u2026"
        if (phHeaterState === "stopping") return "Stopping\u2026"
        if (phOn) return "Stop preheat"
        if (!phReady || phTempHigh || phBlockReason !== "") return "Start blocked"
        return "Start preheat"
    }
    function phButtonEnabled() {
        // v48 : preheat lance par le vehicule seul (BMS / AA / Maps) — le
        // bouton ne commande pas ce qu'il n'a pas lance (REX 29/12 : le
        // chip « actif (vehicule) » s'affichait, le bouton restait bleu
        // et cliquable « Start preheat »). Inactif pendant la chauffe du
        // vehicule, reactive par la garde de fraicheur 5 s de
        // phPrecondConfirmed des que le BMS relache. NOTRE preheat garde
        // son bouton Stop : phOn est vrai en meme temps que
        // phPrecondConfirmed dans ce cas, la garde ci-dessous ne mord pas.
        if (phPrecondConfirmed && !phOn) return false
        return phServiceOk && !phPending && phHeaterState !== "stopping"
               && phBlockReason === ""
               && (phOn || (phReady && !phTempHigh))
    }
    // statut preheat (v13) : machine d'etats complete de la page battery
    // SCOURGE (heaterText + heaterChipTone), traduite en francais ; la
    // priorite des tests suit heaterText() a l'identique
    function phStatusText() {
        if (!phServiceOk) return "service indisponible"
        if (phPending) return "envoi\u2026"
        if (phStopUnconfirmed) return "arr\u00eat non confirm\u00e9"
        if (phHeaterState === "preparing") return "pr\u00e9paration"
        if (phHeaterState === "active") return "actif"
        if (phHeaterState === "timeout") return "non confirm\u00e9"
        if (phRequested) return "demand\u00e9e"
        if (phHeaterState === "starting") return "d\u00e9marrage"
        if (phHeaterState === "stopping") return "arr\u00eat\u2026"
        // v47 : preheat lance par le vehicule seul (daemon au repos) — le BMS
        // le rapporte ; affiche distinct de nos propres etats. Place APRES
        // les etats du daemon : quand c'est nous, preparing/active parlent.
        if (phPrecondConfirmed) {
            if (phPrecondRaw === 5) return "pr\u00e9paration (v\u00e9hicule)"
            return "actif (v\u00e9hicule)"
        }
        return "arr\u00eat\u00e9"
    }
    // v22 : une couleur propre par etat (pastille + texte, jour et nuit),
    // progression froide->chaude vers l'actif : bleu (demandee) -> teal
    // (demarrage) -> jaune (preparation) -> vert (actif) ; transients et
    // anomalies : cyan (envoi), orange (non confirme), ardoise (arret...),
    // gris (arrete), rouge (service indisponible)
    function phStatusDot() {
        if (!phServiceOk) return "#E05252"          // service indisponible
        if (phPending) return "#1EC1D1"             // envoi...
        if (phStopUnconfirmed) return "#E8A13D"     // arret non confirme
        if (phHeaterState === "preparing") return "#E3C93E"   // preparation
        if (phHeaterState === "active") return "#34C47C"      // actif
        if (phHeaterState === "timeout") return "#E8A13D"     // non confirme
        if (phRequested) return "#4FA8E8"           // demandee
        if (phHeaterState === "starting") return "#1FB3A0"    // demarrage
        if (phHeaterState === "stopping") return "#7E8E97"    // arret...
        // v47 : preheat du vehicule seul — memes couleurs que nos etats
        if (phPrecondConfirmed)
            return phPrecondRaw === 5 ? "#E3C93E" : "#34C47C" // preparation/actif (vehicule)
        return "#9AA7AE"                            // arrete
    }
    function phStatusInk() {
        if (!phServiceOk) return "#B3261E"
        if (phPending) return "#0E7C8A"
        if (phStopUnconfirmed) return "#A8721F"
        if (phHeaterState === "preparing") return "#8F7A18"
        if (phHeaterState === "active") return "#1E7A52"
        if (phHeaterState === "timeout") return "#A8721F"
        if (phRequested) return "#1C6FA8"
        if (phHeaterState === "starting") return "#12746B"
        if (phHeaterState === "stopping") return "#46585F"
        // v47 : preheat du vehicule seul — meme encre que nos etats
        if (phPrecondConfirmed)
            return phPrecondRaw === 5 ? "#8F7A18" : "#1E7A52" // preparation/actif (vehicule)
        return "#5F747D"
    }

    // ---- v15 : ETA consigne preheat (graphe temperature) ----------------
    // Source : /model du daemon SCOURGE (champ eta_21c_s, comme la page
    // battery du depot). Repli local : pente des 10 dernieres minutes de
    // phTempHist (equivalent du repli "2c" du daemon). Affiche seulement si
    // le preheat est effectivement actif (preparing/active = heaterActive
    // SCOURGE).
    // v47 : pente locale sur un historique T° PROPRE A LA PAGE. Avant : la
    // pente lisait tempHist de BattMon, alimente toutes les 30 s a l'arret
    // (le preheat n'est pas une charge) -> l'ETA ne bougeait que par bonds
    // de 30 s. Ici la T° arrive deja a 2 s par phPoll : on la garde.
    property var phTempHist: []
    property var phTempHistT: []              // horodatages (ms) de phTempHist
    readonly property int phTempKeepMs: 600000 // 10 min glissantes
    // v47 : preheat lance par le VEHICULE seul — le BMS le rapporte
    // (0x05 preparing, 0x10/0x15 active) et le daemon l'expose deja dans
    // /status (precond_confirmed). Avant, seule la machine d'etat du daemon
    // (notre Start) ouvrait l'ETA. Le bouton Start/Stop, lui, reste pilote
    // par phHeaterState : on affiche, on ne commande pas.
    property bool phPrecondConfirmed: false
    // v47 : valeur brute du BMS (0x05=5 preparing, 0x10=16 / 0x15=21 active)
    // pour distinguer « préparation (véhicule) » de « actif (véhicule) »
    property int phPrecondRaw: -1
    property real phEta21S: -1
    property real phEtaLowS: -1
    property real phEtaHighS: -1
    property string phEtaSource: "none"
    property int etaTick: 0                   // 1 s : rafraichit le texte ETA
    readonly property bool preheatEtaActive: phServiceOk
                && (phHeaterState === "preparing" || phHeaterState === "active"
                    || phPrecondConfirmed)
    function phModelRefresh() {
        if (!phServiceOk) return
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                if (typeof d.eta_21c_s === "number") phEta21S = d.eta_21c_s
                if (typeof d.eta_low_s === "number") phEtaLowS = d.eta_low_s
                if (typeof d.eta_high_s === "number") phEtaHighS = d.eta_high_s
                if (d.eta_source) phEtaSource = d.eta_source
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8088/model")
        xhr.send()
    }
    function fmtEta(sec) {
        var s = Math.max(0, Math.round(sec))
        if (s < 60) return s + " s"
        var m = Math.round(s / 60)
        if (m < 60) return m + " min"
        return Math.floor(m / 60) + " h " + ((m % 60) < 10 ? "0" : "") + (m % 60)
    }
    function etaSlopeCPerMin() {
        var s = root.phTempHist, t = root.phTempHistT
        var n = s.length
        if (n < 3) return -1
        var cutoff = Date.now() - 600000
        var i0 = 0
        for (var i = n - 1; i >= 0; i--) { if (t[i] < cutoff) { i0 = i; break } }
        var dtMin = (t[n - 1] - t[i0]) / 60000.0
        if (dtMin < 2) return -1
        return (s[n - 1] - s[i0]) / dtMin
    }
    function preheatEtaText() {
        if (!preheatEtaActive) return ""
        // v47 : garde-fou — heaterKw connu et < 0,5 kW = rien ne chauffe :
        // pas de temps a afficher (une pente plate donnait un temps absurde).
        // heaterKw = -1 (modele usine absent, qmlscene seul) : on laisse.
        if (BattMon.heaterKw >= 0 && BattMon.heaterKw < 0.5) return ""
        if (phEta21S >= 0) {
            if (phEta21S === 0) return "consigne 21 \u00b0C atteinte"
            // v47 : plafond d'affichage — au-dela de 1 h 30, « > 1 h 30 »
            // plutot qu'un chiffre sans valeur predictive.
            if (phEta21S > 5400) return "consigne 21 \u00b0C dans > 1 h 30"
            // v47 : fourchette du daemon (0,8x / 1,25x de l'ETA centrale),
            // jusqu'ici calculee et jamais affichee — plus honnete qu'un
            // point unique. Mise en « N–M min » seulement si les deux bornes
            // tiennent sous 1 h et restent distinctes apres arrondi.
            var lo = Math.round(phEtaLowS / 60)
            var hi = Math.round(phEtaHighS / 60)
            if (lo >= 0 && hi > lo && hi < 60)
                return "consigne 21 \u00b0C dans " + lo + "\u2013" + hi + " min"
            return "consigne 21 \u00b0C dans " + fmtEta(phEta21S)
        }
        var slope = etaSlopeCPerMin()
        if (slope > 0 && phBattMin < 21) {
            // v47 : x60, pas x3600 — la pente est en °C/min donc (écart °C)/pente
            // donne des MINUTES ; fmtEta attend des secondes. Le x3600 de v15
            // affichait 60x trop : « consigne ≈ 30 h 30 » pour une vraie ETA
            // de 30 min 30 (pente 0,36 °C/min, écart 10,5 °C).
            var etaS = (21 - phBattMin) / slope * 60
            if (etaS > 5400) return "consigne 21 \u00b0C dans > 1 h 30"
            return "consigne 21 \u00b0C dans \u2248 " + fmtEta(etaS)
        }
        // v48 : 3e repli — preheat actif, rien de mesurable encore : le
        // capteur 0x2FC rapporte des degres ENTIERS, la premiere tranche
        // (ex. 12 -> 13 C) prend 2,8-5,4 min a ~4-5 kW ; ni l'ETA du daemon
        // ni la pente n'existent pendant ce delai (constat 29/12 : preheat
        // AA/Maps, eclair 4,9 kW affiche, ETA absente). Estimation par
        // mini-table du modele appris (preheat_model.tsv, 6 sessions),
        // marquee « estimee » — la mesure reprend la main des que la pente
        // est lisible.
        if (phBattValid && phBattMin > 0 && phBattMin < 21) {
            var etaEst = (21 - phBattMin)
                         * (phBattMin <= 14 ? 3.0 : (phBattMin <= 17 ? 3.7 : 4.5))
                         * 60
            if (etaEst > 5400) return "consigne 21 \u00b0C dans > 1 h 30"
            return "consigne 21 \u00b0C dans \u2248 " + fmtEta(etaEst) + " (estim\u00e9e)"
        }
        return ""
    }
    function phApplyStatus(d) {
        // v47 : l'echantillonnage traction est parti dans BattMon (singleton
        // vivant depuis le boot) — ici on ne pousse plus rien, sinon deux
        // collecteurs a des phases differentes brouillent la courbe.
        phHeaterState = (typeof d.state === "string") ? d.state : "idle"
        // v47 : ETA ouverte aussi sur un preheat du véhicule seul — garde de
        // fraicheur 5 s : une trame CAN morte ne doit pas coller l'ETA.
        phPrecondConfirmed = d.precond_confirmed === true
                && (typeof d.precond_age_ms !== "number" || d.precond_age_ms <= 5000)
        phPrecondRaw = (typeof d.precond_raw === "number") ? d.precond_raw : -1
        // v40 : etat du journal de bord (bloc drive du /status)
        root.driveActive = (d.drive && d.drive.active === true)
        root.driveManual = (d.drive && d.drive.manual === true)
        phDaemonReady = d.ready === true
        phBattValid = d.batt_valid === true
        phBattMin = (typeof d.batt_min_c === "number") ? d.batt_min_c : 0
        // v47 : alimente la pente locale de l'ETA — /status arrive a 2 s,
        // tempHist de BattMon a 30 s a l'arret. Garde anti-doublon 1,9 s
        // (meme regle que pushDrvSample), fenetre glissante 10 min.
        if (d.batt_valid === true) {
            var nowMs = Date.now()
            if (root.phTempHistT.length === 0
                    || nowMs - root.phTempHistT[root.phTempHistT.length - 1] >= 1900) {
                root.phTempHist.push(d.batt_min_c)
                root.phTempHistT.push(nowMs)
            }
            while (root.phTempHistT.length > 0
                   && nowMs - root.phTempHistT[0] > root.phTempKeepMs) {
                root.phTempHist.shift()
                root.phTempHistT.shift()
            }
        }
        phStopUnconfirmed = d.message === "stop_failed"
        doorState = (typeof d.door_state === "number") ? d.door_state : 0
        doorKnown = d.door_known === true
        doorSource = d.door_source || "unknown"
        doorBusy = d.door_busy === true
        doorMessage = d.door_message || ""
        doorAllowedDaemon = d.door_allowed !== false
        doorBlockReason = d.door_block_reason || ""
        if ((phHeaterState === "idle" || phHeaterState === "stopped")
                && phRequested && Date.now() - phRequestedAt > 2000)
            phRequested = false
        if (d.blocked !== true && !phPending)
            phBlockReason = ""
        else if (d.block_reason)
            phBlockReason = d.block_reason
    }
    function phRefresh() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try {
                    root.phApplyStatus(JSON.parse(xhr.responseText))
                    phServiceOk = true
                    return
                } catch (e) {}
            }
            // repli : miroir fichier ecrit par le daemon
            var xf = new XMLHttpRequest()
            xf.onreadystatechange = function() {
                if (xf.readyState !== XMLHttpRequest.DONE) return
                if (xf.status === 200 || xf.status === 0) {
                    try {
                        root.phApplyStatus(JSON.parse(xf.responseText))
                        phServiceOk = true
                    } catch (e) { phServiceOk = false }
                } else {
                    phServiceOk = false
                }
            }
            xf.open("GET", "file:///rw_data/battery/status.json")
            xf.send()
        }
        xhr.open("GET", "http://127.0.0.1:8088/status")
        xhr.send()
    }
    function phPost(path, isStart) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) {
                try {
                    var r = JSON.parse(xhr.responseText)
                    phBlockReason = r.reason || r.error || ("http " + xhr.status)
                } catch (e) {
                    phBlockReason = "http " + xhr.status
                }
                phPending = false
                if (isStart) phRequested = false
            } else {
                phPending = false
                phBlockReason = ""
            }
        }
        xhr.open("POST", "http://127.0.0.1:8088" + path)
        xhr.send()
    }
    function phToggle() {
        if (!phServiceOk || phPending || phHeaterState === "stopping") return
        var wantOn = !phOn
        if (wantOn && (!phReady || phTempHigh)) return
        phPending = true
        phBlockReason = ""
        if (wantOn) {
            phRequested = true
            phRequestedAt = Date.now()
            phPost("/start", true)
        } else {
            phRequested = false
            phPost("/stop", false)
        }
        phPendingTimer.restart()
    }

    function doorButtonText() {
        if (!phServiceOk) return "Charge port"
        if (doorBusy) return doorMessage === "closing" ? "Closing\u2026" : "Opening\u2026"
        if (!doorAllowedDaemon || doorBlockReason !== "") return "Port blocked"
        return doorOpen ? "Close port" : "Open port"
    }
    function doorButtonEnabled() {
        return phServiceOk && doorAllowedDaemon && !doorBusy && doorBlockReason === ""
    }
    function postDoor(path) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) {
                try {
                    var r = JSON.parse(xhr.responseText)
                    doorBlockReason = r.reason || r.error || ("http " + xhr.status)
                } catch (e) {
                    doorBlockReason = "http " + xhr.status
                }
            } else {
                doorBlockReason = ""
            }
        }
        xhr.open("POST", "http://127.0.0.1:8088" + path)
        xhr.send()
    }
    function doorToggle() {
        if (!doorButtonEnabled()) return
        postDoor(doorOpen ? "/chargedoor/close" : "/chargedoor/open")
    }

    // v31.4 : pousse la T° exterieure au daemon (POST /env, fraiche 30 s
    // cote daemon) — elle est loguee dans le CSV des sessions DC.
    function postEnv() {
        if (root.ambTempC <= -50) return
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {}
        xhr.open("POST", "http://127.0.0.1:8088/env?ambient_c=" + root.ambTempC)
        xhr.send()
    }

    Timer {
        id: envPoll
        interval: 10000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.postEnv()
    }

    Timer {
        id: phPendingTimer
        interval: 3000
        onTriggered: root.phPending = false
    }
    Timer {
        id: phPoll
        interval: 2000   // v42.4 : 3 s -> 2 s (le trace traction vit au pas du log)
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: {
            root.phRefresh()
            if (root.preheatEtaActive) root.phModelRefresh()
        }
    }

    function fmtKw(v) {
        return v < 99.9 ? v.toFixed(1) : Math.round(v)
    }

    // couleur temperature : bleu fonce (-10) -> bleu clair (20) -> vert (21)
    // -> jaune (~30) -> rouge (40, et au-dela) ; plafonne hors bornes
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

    // echelle puissance "propre" : multiple de pas 1/2/5/10/20/25/50/100
    function niceKwScale() {
        var peak = 5
        var s = kwHist
        for (var i = 0; i < s.length; i++) if (s[i] > peak) peak = s[i]
        peak = peak * 1.05
        var steps = [1, 2, 5, 10, 15, 20, 25, 30, 40, 50, 60, 80, 100, 150, 250]
        for (var j = 0; j < steps.length; j++) {
            if (peak <= steps[j] * 4) return { step: steps[j], top: steps[j] * 4 }
        }
        return { step: 250, top: 1000 }
    }

    // ---- fond ------------------------------------------------------------
    Q_ThemeImage {
        anchors.fill: parent
        themeSource: AppHomeModel.isWideScr
                      ? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
    }

    // v19 : fond d'ecran filaire — TOUTE la page (etire plein cadre),
    // dessine apres le fond theme et avant la MouseArea et le contenu ;
    // masque la nuit (aspect v17 exact)
    Image {
        anchors.fill: parent
        fillMode: Image.Stretch
        visible: !root.pageNight
        source: "../component/battmon/ioniq5_wire_bg.png"
    }

    MouseArea {
        anchors.fill: parent
        z: 1
        preventStealing: true
        acceptedButtons: Qt.AllButtons
        onPressed: mouse.accepted = true
        onReleased: mouse.accepted = true
        onClicked: mouse.accepted = true
        onWheel: wheel.accepted = true
    }

    // largeur adaptative : toute la largeur d'ecran
    Item {
        id: content
        z: 2
        x: 20
        width: root.width - 40
        height: 630

        QText {
            id: title
            anchors.right: parent.right
            y: 2
            text: "Batterie"
            font.pixelSize: ConstantModel.FONT_SIZE_42
            textBold: true
            color: root.pageNight ? HomeThemeHelper.normalTextColor : "#000000"
        }

        QText {
            id: subtitle
            anchors.right: parent.right
            anchors.rightMargin: 2
            y: 56
            text: (root.serviceOk ? "temp\u00e9rature \u00b7 puissance de recharge"
                                  : "service batterie indisponible")
                  + (root.chgMode !== "" ? " \u00b7 en charge " + root.chgMode : "")
            font.pixelSize: ConstantModel.FONT_SIZE_21
            color: root.pageNight ? HomeThemeHelper.normalTextColor : "#000000"
        }

        // ---- bouton Trappe de charge (style SCOURGE, meme gabarit que preheat) ----
        Rectangle {
            id: doorButton
            property bool pressActive: false
            readonly property bool buttonEnabled: root.doorButtonEnabled()
            // masque pendant un rejeu : le chip Historique occupe la zone
            visible: !root.replayActive
            // centre de la page, entre les boutons de gauche et la colonne droite
            anchors.horizontalCenter: parent.horizontalCenter
            y: 22
            width: 220
            height: 46
            radius: 2
            color: {
                if (!buttonEnabled)
                    return root.btnBgDisabled
                if (root.doorOpen)
                    return doorMouse.pressed && pressActive
                           ? "#4E636B" : "#62797F"
                return doorMouse.pressed && pressActive
                       ? "#068FC0" : "#07A8DF"
            }
            border.width: buttonEnabled ? 0 : 1
            border.color: root.boxBorder

            QText {
                anchors.centerIn: parent
                text: root.doorButtonText()
                font.pixelSize: ConstantModel.FONT_SIZE_24
                textBold: true
                color: !doorButton.buttonEnabled ? root.inkSub
                       : (root.doorOpen ? "#FFFFFF" : root.inkMain)
            }

            MouseArea {
                id: doorMouse
                anchors.fill: parent
                enabled: doorButton.buttonEnabled
                onPressed: doorButton.pressActive = true
                onPositionChanged:
                    if (!containsMouse) doorButton.pressActive = false
                onReleased: {
                    if (doorButton.pressActive) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.doorToggle()
                    }
                    doorButton.pressActive = false
                }
            }
        }

        // ---- bouton Preheat batterie (style SCOURGE, a l'identique) ----
        Rectangle {
            id: preheatButton
            property bool pressActive: false
            readonly property bool buttonEnabled: root.phButtonEnabled()
            // v42.2 : re-ancre sur Home (le Kill log supprime trinait entre les deux)
            anchors.left: homeButton.right
            anchors.leftMargin: 12
            y: 22
            width: 220
            height: 46
            radius: 2
            color: {
                if (!buttonEnabled)
                    return root.btnBgDisabled
                if (root.phOn)
                    return preheatMouse.pressed && pressActive
                           ? "#4E636B" : "#62797F"
                return preheatMouse.pressed && pressActive
                       ? "#068FC0" : "#07A8DF"
            }
            border.width: buttonEnabled ? 0 : 1
            border.color: root.boxBorder

            QText {
                anchors.centerIn: parent
                text: root.phButtonText()
                font.pixelSize: ConstantModel.FONT_SIZE_24
                textBold: true
                color: !preheatButton.buttonEnabled ? root.inkSub
                       : (root.phOn ? "#FFFFFF" : root.inkMain)
            }

            MouseArea {
                id: preheatMouse
                anchors.fill: parent
                enabled: preheatButton.buttonEnabled
                onPressed: preheatButton.pressActive = true
                onPositionChanged:
                    if (!containsMouse) preheatButton.pressActive = false
                onReleased: {
                    if (preheatButton.pressActive) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.phToggle()
                    }
                    preheatButton.pressActive = false
                }
            }
        }

        // info preheat (v13) : machine d'etats complete de la page battery
        // SCOURGE, traduite — la pastille reste affichee en permanence,
        // il y a toujours une info live (vert actif, ambre transitions,
        // gris arrete, rouge service indisponible)
        Item {
            id: phStatusItem
            anchors.left: preheatButton.right
            anchors.leftMargin: 10
            y: 22; width: 230; height: 46
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 0; width: 10; height: 10; radius: 5
                color: root.phStatusDot()
            }
            QText {
                anchors.verticalCenter: parent.verticalCenter
                x: 18
                text: root.phStatusText()
                font.pixelSize: 20; textBold: true
                // v22 : texte du statut colore (jour et nuit) comme la pastille
                color: root.phStatusInk()
            }
        }

        // ---- v31 bouton Rejouer : historique des sessions DC -------------
        // inactif pendant une charge (on ne rejoue jamais en chargeant) ;
        // devient "Stop rejeu" (bleu) pendant un rejeu
        Rectangle {
            id: rejouerButton
            property bool pressActive: false
            readonly property bool buttonEnabled: root.serviceOk && !root.charging
                                                  && !root.sesLoading
            x: 640
            y: 22
            width: 150
            height: 46
            radius: 23
            color: {
                if (!buttonEnabled)
                    return root.btnBgDisabled
                if (root.replayActive)
                    return rejouerMouse.pressed && pressActive
                           ? "#068FC0" : "#07A8DF"
                return rejouerMouse.pressed && pressActive
                       ? root.btnBgPressed : root.btnBg
            }
            border.color: ConstantModel.GENERAL_COLOR_FOCUS_GREY
            border.width: root.replayActive ? 0 : 1

            // v40 : hachurage pleine pilule pendant la lecture du rejeu —
            // le pattern du WifiButton v5 (contour stadium clippe, rayures
            // 45 degres qui defilent sans couture) ; sombre sur bleu =
            // lecture en cours, Stop rejeu pour revenir au direct
            Canvas {
                id: rejouerHatch
                visible: root.replayActive
                anchors.fill: parent
                property real phase: 0
                onPhaseChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onVisibleChanged: requestPaint()

                NumberAnimation on phase {
                    running: root.replayActive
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

                    // fond bleu rejeu + rayures sombres (sens "stop")
                    ctx.fillStyle = "#07A8DF"
                    ctx.fillRect(0, 0, w, h)
                    ctx.strokeStyle = "rgba(0,48,62,0.5)"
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
                text: root.sesLoading ? "\u2026"
                                      : (root.replayActive ? "Stop rejeu" : "Rejouer")
                font.pixelSize: ConstantModel.FONT_SIZE_24
                textBold: true
                color: !rejouerButton.buttonEnabled ? root.inkSub
                       : (root.replayActive ? "#FFFFFF" : root.inkMain)
            }

            MouseArea {
                id: rejouerMouse
                anchors.fill: parent
                enabled: rejouerButton.buttonEnabled
                onPressed: rejouerButton.pressActive = true
                onPositionChanged:
                    if (!containsMouse) rejouerButton.pressActive = false
                onReleased: {
                    if (rejouerButton.pressActive) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        if (root.replayActive) {
                            root.stopReplay()
                        } else {
                            root.sesMenuOpen = !root.sesMenuOpen
                            if (root.sesMenuOpen) {
                                root.sesFetchList()
                                root.driveFetchList()
                            }
                        }
                    }
                    rejouerButton.pressActive = false
                }
            }
        }

        // chip "Historique · session …" a cote du bouton pendant un rejeu
        Rectangle {
            anchors.left: rejouerButton.right
            anchors.leftMargin: 24
            y: 22
            height: 46
            radius: 23
            color: "#E8ECEF"
            visible: root.replayActive
            width: chipText.width + 28
            QText {
                id: chipText
                anchors.centerIn: parent
                text: root.replayChipText()
                font.pixelSize: 14
                color: root.inkDark
            }
            // absorbe les clics : rien ne doit passer au travers du chip
            MouseArea { anchors.fill: parent }
        }

        // ---- v40 bouton session de route manuelle --------------------------
        // v42b : en SYMETRIE CENTRALE avec Rejouer — le centre du bouton est
        // le miroir du centre de Rejouer dans la largeur de la page ; la
        // chip Historique, raccourcie, tient entre les deux. Visible aussi
        // pendant un rejeu. Une session manuelle ignore la fermeture sur P
        // et le filtre manoeuvres : c'est le conducteur qui coupe.
        Rectangle {
            id: driveButton
            property bool pressActive: false
            // v41 : actif des que le service repond — en roulant (D + ready)
            // comme a l'arret. v42b : un seul metier — tuer le log en cours
            // a l'instant t et en ouvrir un neuf ; /drive/start fait les deux
            readonly property bool buttonEnabled: root.serviceOk
            // v42.2 : symetrie des BORDS autour d'Open port (centré) — le
            // meme espace entre Rejouer/Open port qu'entre Open port/Session
            // route. v42b alignait les CENTRES, mais avec 150 px contre
            // 200 px les gaps tombaient a 60 px a gauche contre 35 a droite
            // (ce que l'oeil lit comme un desequilibre, photo du 23/12).
            x: doorButton.x + doorButton.width
               + (doorButton.x - rejouerButton.x - rejouerButton.width)
            y: 22
            // v42.2 : 200 -> 230 px pour l'etiquette « New Road Trip »
            width: 230
            height: 46
            radius: 23
            color: {
                if (!buttonEnabled)
                    return root.btnBgDisabled
                if (root.driveManual)
                    return driveMouse.pressed && pressActive
                           ? "#068FC0" : "#07A8DF"
                return driveMouse.pressed && pressActive
                       ? root.btnBgPressed : root.btnBg
            }
            border.color: root.driveManual
                          ? "transparent"
                          : ConstantModel.GENERAL_COLOR_FOCUS_GREY
            border.width: root.driveManual ? 0 : 1

            QText {
                anchors.centerIn: parent
                // v42b : une seule etiquette — l'action ne change jamais
                // (couper le log en cours + repartir de zero) ; le fond bleu
                // = session manuelle en cours
                // v42.2 : « New Road Trip » (choix proprietaire) — un NOM de
                // resultat : le log courant se ferme, un neuf s'ouvre
                text: "New Road Trip"
                font.pixelSize: ConstantModel.FONT_SIZE_24
                textBold: true
                color: !driveButton.buttonEnabled ? root.inkSub
                       : (root.driveManual ? "#FFFFFF" : root.inkMain)
            }

            MouseArea {
                id: driveMouse
                anchors.fill: parent
                enabled: driveButton.buttonEnabled
                onPressed: driveButton.pressActive = true
                onPositionChanged:
                    if (!containsMouse) driveButton.pressActive = false
                onReleased: {
                    if (driveButton.pressActive) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.driveManualToggle()
                    }
                    driveButton.pressActive = false
                }
            }
        }

        // ---- v31 menu deroulant des sessions (sous le bouton) ------------
        // 10 sessions max (rotation cote daemon), la plus recente d'abord
        // v39 : 2 colonnes — recharge a gauche, ROUTE a droite (journal
        // de bord), memes garde-fous (10 max, rotation daemon)
        Rectangle {
            id: sesMenu
            visible: root.sesMenuOpen
            x: 350
            y: 78
            // v42 : 920 -> 1000 — la place de la croix de suppression par
            // ligne sans ecraser les textes
            width: 1000
            height: Math.max(root.sesMenuItems.length > 10 ? 10 : root.sesMenuItems.length,
                             root.driveMenuItems.length > 10 ? 10 : root.driveMenuItems.length) * 36 + 28
            radius: 12
            color: root.pageNight ? "#3A4046" : "#FFFFFF"
            border.color: "#5A646E"
            border.width: 2
            z: 50

            QText {
                x: 18; y: 5
                text: "Recharge"
                font.pixelSize: 12; textBold: true; color: root.inkSub
            }
            QText {
                x: 518; y: 5
                text: "Route"
                font.pixelSize: 12; textBold: true; color: root.inkSub
            }
            Rectangle {
                x: 500; y: 6; width: 1; height: parent.height - 12
                color: root.pageNight ? "#3A4046" : "#E1E5E9"
            }

            Column {
                x: 4; y: 24; width: 492
                Repeater {
                    model: root.sesMenuItems.length > 10 ? 10 : root.sesMenuItems.length
                    Item {
                        width: parent.width; height: 36
                        property var it: root.sesMenuItems[index]
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 2; radius: 8
                            color: sesRowMouse.pressed ? root.rowPressed : "transparent"
                        }
                        QText {
                            // v42 : largeur bornee + elide (place pour la
                            // croix) ; large, sans elide, sur les lignes
                            // actives (pas de SOC au centre)
                            x: 14; width: it && it.active ? 380 : 160
                            elide: Text.ElideRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.fmtSessionDate(it ? it.start_epoch_ms : 0)
                            font.pixelSize: 15; color: root.inkDark
                        }
                        // v35 : SOC depart -> fin, au centre de la ligne
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            text: (it && !it.active)
                                  ? root.fmtSocRange(it.soc_start, it.soc_end, true) : ""
                            font.pixelSize: 15; color: root.inkDark
                        }
                        QText {
                            anchors.right: parent.right; anchors.rightMargin: 34
                            anchors.verticalCenter: parent.verticalCenter
                            text: it ? (BattMon.fmtDur(it.duration_s / 60.0)
                                        + " \u00b7 "
                                        + (it.kw_max > 0 ? Math.round(it.kw_max) + " kW" : "--"))
                                     : ""
                            font.pixelSize: 15; color: root.inkDark
                        }
                        MouseArea {
                            id: sesRowMouse; anchors.fill: parent
                            onClicked: if (it) root.loadReplay(it.file)
                        }
                        // v42.2 : pastille verte animee sur la ligne active —
                        // remplace le texte "(en cours)" qui debordait sur la
                        // colonne centrale (photo du 23/12) ; coeur blanc ->
                        // bord vert AC (#1FB3A0), pulsation d'opacite 1,6 s
                        Rectangle {
                            visible: it && it.active
                            anchors.right: parent.right; anchors.rightMargin: 7
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20; height: 20; radius: 10
                            color: "transparent"
                            Canvas {
                                anchors.fill: parent
                                Component.onCompleted: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    var r = Math.min(width, height) / 2 - 1
                                    var g = ctx.createRadialGradient(
                                                width / 2, height / 2, 1,
                                                width / 2, height / 2, r)
                                    g.addColorStop(0, "#FFFFFF")
                                    g.addColorStop(0.45, "#7FD8C4")
                                    g.addColorStop(1, "#1FB3A0")
                                    ctx.fillStyle = g
                                    ctx.beginPath()
                                    ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI)
                                    ctx.fill()
                                    ctx.strokeStyle = "#16917F"
                                    ctx.lineWidth = 1
                                    ctx.stroke()
                                }
                            }
                            SequentialAnimation on opacity {
                                running: visible
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.0; duration: 800; easing.type: Easing.InOutQuad }
                                NumberAnimation { to: 0.30; duration: 800; easing.type: Easing.InOutQuad }
                            }
                        }
                        // v42 : croix de suppression — carre bleu, jamais
                        // sur une ligne active (le daemon refuserait 409)
                        Rectangle {
                            visible: it && !it.active
                            anchors.right: parent.right; anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 22; height: 22; radius: 5
                            color: delCrossMouseC.pressed ? "#068FC0" : "#07A8DF"
                            Canvas {
                                anchors.fill: parent
                                Component.onCompleted: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = "#FFFFFF"
                                    ctx.lineWidth = 2
                                    ctx.beginPath()
                                    ctx.moveTo(6, 6); ctx.lineTo(16, 16)
                                    ctx.moveTo(16, 6); ctx.lineTo(6, 16)
                                    ctx.stroke()
                                }
                            }
                            MouseArea {
                                id: delCrossMouseC; anchors.fill: parent
                                onClicked: {
                                    if (!it) return
                                    root.delPendingFile = it.file
                                    root.delAnchorX = 4 + 492 - 6 - 11
                                    root.delAnchorY = 24 + index * 36 + 18
                                }
                            }
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom; anchors.left: parent.left
                            anchors.leftMargin: 8; anchors.right: parent.right
                            anchors.rightMargin: 8; height: 1
                            color: index < 9 ? root.rowDivider : "transparent"
                        }
                    }
                }
            }

            // v39 : colonne ROUTE — un trajet par ligne (date / km · kWh /
            // duree · vitesse moyenne) ; clic = rejeu
            // v42 : x 464->504, largeur 452->492 (menu elargi), croix par
            // ligne comme la colonne Recharge
            Column {
                x: 504; y: 24; width: 492
                Repeater {
                    model: root.driveMenuItems.length > 10 ? 10 : root.driveMenuItems.length
                    Item {
                        width: parent.width; height: 36
                        property var it: root.driveMenuItems[index]
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 2; radius: 8
                            color: drvRowMouse.pressed ? root.rowPressed : "transparent"
                        }
                        QText {
                            // v42 : espace simple avant (manuelle) ; largeur
                            // large sans elide sur les lignes actives
                            x: 14; width: it && it.active ? 380 : 160
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.fmtSessionDate(it ? it.start_epoch_ms : 0)
                                  + (it && it.manual ? " (manuelle)" : "")
                            elide: Text.ElideRight
                            font.pixelSize: 15; color: root.inkDark
                        }
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 140; anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: (it && it.dist_km !== undefined)
                                  ? it.dist_km.toFixed(1) + " km \u00b7 "
                                    + (it.energy_kwh > 0
                                       ? it.energy_kwh.toFixed(1) + " kWh" : "--")
                                  : ""
                            font.pixelSize: 15; color: root.inkDark
                        }
                        QText {
                            anchors.right: parent.right; anchors.rightMargin: 34
                            width: 140; anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideLeft
                            text: it ? (BattMon.fmtDur(it.duration_s / 60.0)
                                        + " \u00b7 "
                                        + (it.avg_kph > 0
                                           ? Math.round(it.avg_kph) + " km/h" : "--"))
                                     : ""
                            font.pixelSize: 15; color: root.inkDark
                        }
                        MouseArea {
                            id: drvRowMouse; anchors.fill: parent
                            onClicked: if (it) root.loadDriveReplay(it.file)
                        }
                        // v42.2 : pastille verte animee sur la ligne active
                        // (meme gabarit que la colonne Recharge)
                        Rectangle {
                            visible: it && it.active
                            anchors.right: parent.right; anchors.rightMargin: 7
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20; height: 20; radius: 10
                            color: "transparent"
                            Canvas {
                                anchors.fill: parent
                                Component.onCompleted: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    var r = Math.min(width, height) / 2 - 1
                                    var g = ctx.createRadialGradient(
                                                width / 2, height / 2, 1,
                                                width / 2, height / 2, r)
                                    g.addColorStop(0, "#FFFFFF")
                                    g.addColorStop(0.45, "#7FD8C4")
                                    g.addColorStop(1, "#1FB3A0")
                                    ctx.fillStyle = g
                                    ctx.beginPath()
                                    ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI)
                                    ctx.fill()
                                    ctx.strokeStyle = "#16917F"
                                    ctx.lineWidth = 1
                                    ctx.stroke()
                                }
                            }
                            SequentialAnimation on opacity {
                                running: visible
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.0; duration: 800; easing.type: Easing.InOutQuad }
                                NumberAnimation { to: 0.30; duration: 800; easing.type: Easing.InOutQuad }
                            }
                        }
                        // v42 : croix de suppression (colonne Route)
                        Rectangle {
                            visible: it && !it.active
                            anchors.right: parent.right; anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 22; height: 22; radius: 5
                            color: delCrossMouseD.pressed ? "#068FC0" : "#07A8DF"
                            Canvas {
                                anchors.fill: parent
                                Component.onCompleted: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = "#FFFFFF"
                                    ctx.lineWidth = 2
                                    ctx.beginPath()
                                    ctx.moveTo(6, 6); ctx.lineTo(16, 16)
                                    ctx.moveTo(16, 6); ctx.lineTo(6, 16)
                                    ctx.stroke()
                                }
                            }
                            MouseArea {
                                id: delCrossMouseD; anchors.fill: parent
                                onClicked: {
                                    if (!it) return
                                    root.delPendingFile = it.file
                                    root.delAnchorX = 504 + 492 - 6 - 11
                                    root.delAnchorY = 24 + index * 36 + 18
                                }
                            }
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom; anchors.left: parent.left
                            anchors.leftMargin: 8; anchors.right: parent.right
                            anchors.rightMargin: 8; height: 1
                            color: index < 9 ? root.rowDivider : "transparent"
                        }
                    }
                }
                QText {
                    visible: root.driveMenuItems.length === 0 && !root.driveLoading
                    x: 14; y: 8
                    text: "aucun trajet enregistre"
                    font.pixelSize: 14; color: "#8A949E"
                }
            }

            // v42 : rideau anti-clic derriere le sur-menu — un clic ailleurs
            // dans le menu referme la demande sans rien supprimer
            MouseArea {
                anchors.fill: parent
                z: 55
                enabled: root.delPendingFile !== ""
                onClicked: root.delPendingFile = ""
            }
            // v42 : sur-menu de confirmation (demande du proprietaire :
            // une croix ne supprime jamais seule)
            Rectangle {
                id: delConfirm
                visible: root.delPendingFile !== ""
                z: 60
                width: 248; height: 76; radius: 10
                color: root.pageNight ? "#3A4046" : "#FFFFFF"
                border.color: "#5A646E"; border.width: 2
                x: Math.max(8, Math.min(parent.width - width - 8,
                                        root.delAnchorX - width - 8))
                y: Math.max(6, Math.min(parent.height - height - 6,
                                        root.delAnchorY - height / 2))
                QText {
                    x: 14; y: 8
                    text: "Supprimer ce log ?"
                    font.pixelSize: 14; textBold: true; color: root.inkDark
                }
                Rectangle {
                    x: 14; y: 36; width: 104; height: 30; radius: 15
                    color: delYesMouse.pressed ? "#068FC0" : "#07A8DF"
                    QText {
                        anchors.centerIn: parent
                        text: "Supprimer"; font.pixelSize: 14
                        textBold: true; color: "#FFFFFF"
                    }
                    MouseArea {
                        id: delYesMouse; anchors.fill: parent
                        onClicked: root.deleteSessionFile(root.delPendingFile)
                    }
                }
                Rectangle {
                    anchors.right: parent.right; anchors.rightMargin: 14
                    y: 36; width: 104; height: 30; radius: 15
                    color: root.pageNight ? "#4A5056" : "#E1E5E9"
                    border.color: "#5A646E"; border.width: 1
                    QText {
                        anchors.centerIn: parent
                        text: "Annuler"; font.pixelSize: 14; color: root.inkDark
                    }
                    MouseArea {
                        id: delNoMouse; anchors.fill: parent
                        onClicked: root.delPendingFile = ""
                    }
                }
            }
        }

        // v42.2 : bouton Kill log SUPPRIME (decision proprietaire) — c'etait
        // un vestige de debug : il ne purgeait que l'affichage de la tuile
        // (aucun fichier daemon), role couvert par l'auto-clean 90 s apres
        // la fin de charge et par la croix du menu rejeu.
        Rectangle {
            id: homeButton
            property bool pressActive: false
            x: 0
            y: 22
            width: 140
            height: 46
            radius: 23
            color: homeMouse.pressed && pressActive
                   ? root.btnBgPressed
                   : root.btnBg
            border.color: ConstantModel.GENERAL_COLOR_FOCUS_GREY
            border.width: 1

            QText {
                anchors.centerIn: parent
                text: "Home"
                font.pixelSize: ConstantModel.FONT_SIZE_24
                color: root.inkMain
            }

            MouseArea {
                id: homeMouse
                anchors.fill: parent
                onPressed: homeButton.pressActive = true
                onPositionChanged:
                    if (!containsMouse) homeButton.pressActive = false
                onReleased: {
                    if (homeButton.pressActive) {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.close()
                    }
                    homeButton.pressActive = false
                }
            }
        }

        // ---- colonne gauche : SoC / Puissance / Temperature --------------
        readonly property real sideW: 260
        readonly property real sideTileH: 158
        readonly property real graphX: 280
        // v11 : colonne droite 500 px, session 200 px, cout 286 px,
        // graphes retrecis en consequence
        readonly property real rightW: 500
        readonly property real rightTopH: 200
        readonly property real rightBotH: 286
        readonly property real graphW: width - 280 - rightW - 20
        // v47 : les deux graphes n'ont plus la même hauteur — le graphe T°
        // s'aligne sur les boxes de la colonne gauche (sideTileH, lié : si la
        // colonne gauche change, il suit), le graphe puissance regagne
        // l'écart (332) ; haut aligné carte SOC, bas de page inchangé.
        readonly property real graphTempH: sideTileH
        readonly property real graphH: 332

        Rectangle {
            x: 0; y: 284; width: content.sideW; height: content.sideTileH
            radius: 14; color: root.boxColor; border.color: root.boxBorder; border.width: 1

            // v11 : valeur petite a GAUCHE du label SOC, capacite a droite
            QText {
                id: socVal
                x: 20; y: 10
                text: root.socShownText()
                font.pixelSize: 20; textBold: true; color: "#1EC1D1"
            }
            QText {
                anchors.left: socVal.right
                anchors.leftMargin: 10
                anchors.verticalCenter: socVal.verticalCenter
                text: "SOC"
                font.pixelSize: 17; color: root.inkMain
            }
            QText {
                id: socCap
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 14
                text: root.capacityKwh > 0 ? root.capacityKwh.toFixed(1) + " kWh" : "--"
                font.pixelSize: 13; color: root.inkMain
            }
            // v22 : retour Direct apres balayage (comme les grands graphes)
            // v48 : y:0 — le chip ne chevauche plus la valeur SOC
            QText {
                anchors.right: socCap.left
                anchors.rightMargin: 12
                y: 0
                visible: !root.socFollowLive
                text: root.replayActive ? "\u25cf  fin" : "\u25cf  Direct"
                font.pixelSize: 15; textBold: true; color: root.inkMain

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.socGoLive()
                }
            }

            // mini-graphe SOC : trace permanent (v22), fenetre glissante 2 h
            // cote BattMon — l'axe X s'etire sur l'historique disponible
            Canvas {
                id: socCanvas
                x: 20
                y: 40
                width: parent.width - 40
                height: parent.height - 52

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    // ---- v31 rejeu : SOC de la session en gris ------------
                    if (root.replayActive) {
                        var srs = root.replaySamples
                        var sAxisW = 30
                        var sPlotW = width - sAxisW
                        var sY0 = 8, sY1 = height - 8
                        var sLo = 0, sHi = 100, sOk = 0
                        var si
                        for (si = 0; si < srs.length; si++) {
                            var sv = srs[si][1]
                            if (sv < 0) continue
                            if (sOk === 0) { sLo = sv; sHi = sv }
                            else {
                                if (sv < sLo) sLo = sv
                                if (sv > sHi) sHi = sv
                            }
                            sOk++
                        }
                        if (sOk >= 2) {
                            sLo -= 1; sHi += 1
                            if (sHi - sLo < 4) { sLo -= 2; sHi += 2 }
                            ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                            ctx.fillStyle = root.inkMain; ctx.font = "10px sans-serif"
                            for (var sg = 0; sg <= 4; sg++) {
                                var sgy = sY1 - sg * (sY1 - sY0) / 4
                                ctx.beginPath(); ctx.moveTo(sAxisW, sgy); ctx.lineTo(width, sgy); ctx.stroke()
                                var sval = sLo + sg * (sHi - sLo) / 4
                                ctx.fillText(Math.round(sval) + "%", 2, sgy + 3)
                            }
                            ctx.strokeStyle = root.gridLine
                            ctx.strokeRect(sAxisW, sY0, sPlotW, sY1 - sY0)
                            var sTMax = srs[srs.length - 1][0]
                            // v31.2 : fenetre defilante de 600 s (mini SOC)
                            // v41 : session courte affichee entiere (idem kW)
                            var sTRight, sTLeft
                            if (srs.length <= root.replayViewSoc) {
                                sTLeft = 0
                                sTRight = Math.max(sTMax, 60)
                            } else {
                                sTRight = sTMax - root.socBackOffset * 30
                                sTLeft = sTRight - root.replayViewSoc * 30
                                if (sTLeft < 0) {
                                    sTLeft = 0
                                    if (sTRight < 60) sTRight = 60
                                }
                            }
                            if (sTMax > 0 && sTRight > sTLeft) {
                                var sX = function(ix) {
                                    return sAxisW + (srs[ix][0] - sTLeft)
                                           / (sTRight - sTLeft) * sPlotW
                                }
                                var sY = function(iy) {
                                    return sY1 - ((srs[iy][1] - sLo) / (sHi - sLo)) * (sY1 - sY0)
                                }
                                ctx.lineJoin = "round"; ctx.lineCap = "round"
                                ctx.strokeStyle = root.replayStrokeColor(); ctx.lineWidth = 2
                                ctx.save()
                                ctx.beginPath()
                                ctx.rect(sAxisW, 0, sPlotW, height)
                                ctx.clip()
                                var sPts = []
                                for (si = 0; si < srs.length; si++) {
                                    if (srs[si][1] < 0) continue
                                    if (srs[si][0] < sTLeft || srs[si][0] > sTRight)
                                        continue
                                    sPts.push([sX(si), sY(si), srs[si][0],
                                               root.replaySrcOf(srs[si])])
                                }
                                root.strokeReplayPath(ctx, sPts)
                                ctx.restore()
                            }
                        }
                        return
                    }
                    var axisW = 30
                    var s = root.socHist
                    var t = root.socHistT
                    var topPad = 8
                    var botPad = 8
                    var plotW = width - axisW
                    var plotY0 = topPad
                    var plotY1 = height - botPad
                    var lo = 0, hi = 100
                    if (s.length >= 2) {
                        lo = Math.min.apply(null, s); hi = Math.max.apply(null, s)
                        lo -= 1; hi += 1
                        if (hi - lo < 4) { lo -= 2; hi += 2 }
                    }
                    // grille + etiquettes ordonnees
                    ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                    ctx.fillStyle = root.inkMain; ctx.font = "10px sans-serif"
                    for (var g = 0; g <= 4; g++) {
                        var gy = plotY1 - g * (plotY1 - plotY0) / 4
                        ctx.beginPath(); ctx.moveTo(axisW, gy); ctx.lineTo(width, gy); ctx.stroke()
                        var val = lo + g * (hi - lo) / 4
                        ctx.fillText(Math.round(val) + "%", 2, gy + 3)
                    }
                    ctx.strokeStyle = root.gridLine
                    ctx.strokeRect(axisW, plotY0, plotW, plotY1 - plotY0)
                    if (s.length < 2 || t.length < s.length) return
                    // balayage v22 : fenetre = [0 .. len-1-offset], etiree
                    var off = Math.min(root.socBackOffset, Math.max(0, s.length - 2))
                    var end = s.length - off
                    if (end < 2) return
                    // abscisses horodatees : age reel des echantillons (2 h
                    // glissantes, pas variable : 4 s en charge, 30 s a l'arret)
                    var t0 = t[0], t1 = t[end - 1]
                    if (t1 <= t0) return
                    var xOf = function(i) {
                        return axisW + (t[i] - t0) / (t1 - t0) * plotW
                    }
                    var yOf = function(i) {
                        return plotY1 - ((s[i] - lo) / (hi - lo)) * (plotY1 - plotY0)
                    }
                    // remplissage doux sous la courbe (teal -> bleu, alpha faible)
                    var fill = ctx.createLinearGradient(0, plotY0, 0, plotY1)
                    fill.addColorStop(0, "rgba(31,179,160,0.30)")
                    fill.addColorStop(1, "rgba(19,177,225,0.04)")
                    ctx.beginPath()
                    ctx.moveTo(xOf(0), yOf(0))
                    for (var i = 1; i < end; i++) ctx.lineTo(xOf(i), yOf(i))
                    ctx.lineTo(xOf(end - 1), plotY1)
                    ctx.lineTo(xOf(0), plotY1)
                    ctx.closePath()
                    ctx.fillStyle = fill
                    ctx.fill()
                    // courbe : bleu de la valeur "cout estime", trait doux
                    ctx.lineJoin = "round"; ctx.lineCap = "round"
                    ctx.strokeStyle = "#13B1E1"; ctx.lineWidth = 2.5
                    ctx.beginPath()
                    ctx.moveTo(xOf(0), yOf(0))
                    for (var j = 1; j < end; j++) ctx.lineTo(xOf(j), yOf(j))
                    ctx.stroke()
                }

                // glisser horizontalement = parcourir l'historique 2 h (v22)
                MouseArea {
                    anchors.fill: parent
                    property real lastX: -1
                    onPressed: { lastX = mouse.x; mouse.accepted = true }
                    onPositionChanged: {
                        if (lastX < 0) return
                        var dx = mouse.x - lastX
                        lastX = mouse.x
                        if (dx !== 0)
                            root.panSocBy(dx / (parent.width - 90))
                    }
                    onReleased: lastX = -1
                    onCanceled: lastX = -1
                }
            }
        }

        Rectangle {
            x: 0; y: 458; width: content.sideW; height: content.sideTileH
            radius: 14; color: root.boxColor; border.color: root.boxBorder; border.width: 1

            QText { x: 20; y: 12; text: "Puissance de recharge"; font.pixelSize: 17; color: root.inkMain }
            QText {
                x: 20; y: 48
                text: (root.charging && root.kwShown > 0)
                      ? root.fmtKw(root.kwShown) + " kW" : "--"
                font.pixelSize: 48; textBold: true
                color: "#13B1E1"
            }
            QText {
                x: 20; y: 118
                text: root.chgMode !== ""
                      ? "en charge " + root.chgMode
                      : "pas en charge"
                font.pixelSize: 13; color: root.inkMain
            }
        }

        Rectangle {
            x: 0; y: 110; width: content.sideW; height: content.sideTileH
            radius: 14; color: root.boxColor; border.color: root.boxBorder; border.width: 1

            QText { x: 20; y: 12; text: "Temp\u00e9rature batterie"; font.pixelSize: 17; color: root.inkMain }
            QText {
                x: 20; y: 48
                text: root.battValid ? root.battMinC + " \u00b0C" : "--"
                font.pixelSize: 48; textBold: true
                color: root.battValid ? root.tempColor(root.battMinC) : "#000000"
            }
            // v31.4 : temperature exterieure (appClimateModel, comme cluster)
            QText {
                anchors.right: parent.right; anchors.rightMargin: 14
                y: 64
                text: root.ambTempC > -50
                      ? "T\u00b0 ext : " + root.fmtAmbTemp(root.ambTempC) + " \u00b0C"
                      : "T\u00b0 ext : --"
                font.pixelSize: 15
                color: root.ambTempC > -50 ? root.tempColor(root.ambTempC)
                                           : "#8A949E"
            }
            QText {
                x: 20; y: 118
                text: "cellule la plus froide \u00b7 0x2FC"
                font.pixelSize: 13; color: root.inkMain
            }
        }

        // ---- graphique temperature : fond clair, axes valeurs -----------
        Rectangle {
            x: content.graphX
            y: 110
            width: content.graphW
            height: content.graphTempH
            radius: 14
            color: root.boxColor
            border.color: root.boxBorder
            border.width: 1

            QText {
                x: 20; y: 8
                text: "Temp\u00e9rature batterie (\u00b0C) \u00b7 2 h"
                font.pixelSize: 17; color: root.inkMain
            }

            // v15 : ETA consigne preheat — centre sur la ligne de titre,
            // affiche seulement si le preheat est effectivement actif
            // v41 (mockup « puissance preheat », cercle plein) : le cluster
            // gagne l'eclair puissance — |pwrInstantBattery|/1000 lue tant
            // que le preheat tourne hors charge ; 0,0 kW au demarrage =
            // normal (le mockup l'assume : « 0 W lu pendant les premieres
            // secondes »).  Le gradient min/°C (cercle pointille du mockup)
            // : dedouane plus tard, demande du proprietaire.
            Row {
                // v42.2 : x FIXE — l'ancrage horizontalCenter recentrait le
                // Row quand le texte consigne disparaissait (la puissance
                // sautait au milieu de l'ecran). Le bloc eclair+kW reste aux
                // coordonnees de la photo (x carte 400 = ~680 ecran) ; le
                // texte consigne apparait APRES lui sans jamais le deplacer.
                x: 400
                y: 9
                height: 20
                spacing: 8
                Canvas {
                    visible: root.preheatEtaActive && !BattMon.charging
                    width: 14; height: 18; y: 1
                    Component.onCompleted: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.fillStyle = "#D97706"
                        ctx.beginPath()
                        ctx.moveTo(8, 0)
                        ctx.lineTo(2, 10)
                        ctx.lineTo(6, 10)
                        ctx.lineTo(4, 18)
                        ctx.lineTo(12, 7)
                        ctx.lineTo(7, 7)
                        ctx.closePath()
                        ctx.fill()
                    }
                }
                QText {
                    visible: root.preheatEtaActive && !BattMon.charging
                    y: 2
                    // v42.2 : heaterKw (chauffe dedicate) remplace modelKw —
                    // pwrInstantBattery vaut 0 pendant le preheat
                    text: visible
                          ? ((BattMon.heaterKw >= 0
                              ? BattMon.heaterKw.toFixed(1) : "--") + " kW")
                          : ""
                    font.pixelSize: 15; textBold: true
                    color: "#D97706"
                }
                QText {
                    y: 2
                    text: {
                        var t = root.etaTick                  // rafraichit chaque seconde
                        return root.preheatEtaText()
                    }
                    visible: text !== ""
                    font.pixelSize: 15; textBold: true
                    color: "#D97706"
                }
            }

            // (v42.6 : le bouton Tetris quitte la carte temperature —
            // il devient la tuile Tetris de l'ecran d'accueil, QHMI)

            Canvas {
                id: tempCanvas
                x: 20
                y: 32
                width: parent.width - 40
                height: parent.height - 42

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    // ---- v31 rejeu : temperature de la session en gris ---
                    if (root.replayActive) {
                        var trs = root.replaySamples
                        var tAxisW = 44, tBotH = 26
                        var tPlotW = width - tAxisW
                        var tPlotH = height - 16 - tBotH
                        var tLo = 20, tHi = 30, tOk = 0
                        var ti
                        for (ti = 0; ti < trs.length; ti++) {
                            var tv = trs[ti][3]
                            if (tv < 0) continue              // -1 = invalide
                            if (tOk === 0) { tLo = tv; tHi = tv }
                            else {
                                if (tv < tLo) tLo = tv
                                if (tv > tHi) tHi = tv
                            }
                            tOk++
                        }
                        if (tOk >= 2) {
                            if (tHi - tLo < 4) { tLo -= 2; tHi += 2 }
                            else { tLo -= 1; tHi += 1 }
                            ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                            ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                            for (var tg = 0; tg <= 4; tg++) {
                                var tgy = height - tBotH - tg * tPlotH / 4
                                ctx.beginPath(); ctx.moveTo(tAxisW, tgy); ctx.lineTo(width, tgy); ctx.stroke()
                                var tval = tLo + tg * (tHi - tLo) / 4
                                ctx.fillText(Math.round(tval) + "\u00b0", 2, tgy + 4)
                            }
                            ctx.strokeStyle = root.gridLine
                            ctx.strokeRect(tAxisW, 16, tPlotW, tPlotH)
                            var tTMax = trs[trs.length - 1][0]
                            if (tTMax > 0) {
                                var tX = function(ix) { return tAxisW + trs[ix][0] / tTMax * tPlotW }
                                var tY = function(iy) {
                                    return height - tBotH
                                           - ((trs[iy][3] - tLo) / (tHi - tLo)) * tPlotH
                                }
                                ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                                for (var tk = 0; tk <= 4; tk++) {
                                    var tkx = tAxisW + tk * tPlotW / 4
                                    var tAgeMin = Math.round((tTMax - tTMax * tk / 4) / 60)
                                    ctx.fillText(tAgeMin <= 0 ? "fin" : "-" + tAgeMin + " min",
                                                 tkx - (tAgeMin <= 0 ? 12 : 16), height - 8)
                                }
                                var tPts = []
                                for (ti = 0; ti < trs.length; ti++) {
                                    if (trs[ti][3] < 0) continue
                                    tPts.push([tX(ti), tY(ti), trs[ti][0],
                                               root.replaySrcOf(trs[ti]),
                                               trs[ti][3]])
                                }
                                // v47.4 : rendu du rejeu T° = rendu live
                                // (demande du 29/12) — remplissage doux v26
                                // + courbe coloree par tempColor (degrade
                                // defini : bleu -10 -> bleu clair 20 ->
                                // vert 21 -> jaune ~30 -> rouge 40), points
                                // colores ; avant : trait unique ambre
                                // (route) / gris (charge). Ponts pointilles
                                // conserves (trous > 180 s / reconstruits).
                                if (tPts.length >= 2) {
                                    var tBaseY = height - tBotH
                                    // v47.6 : fill qui suit la donnee (P2,
                                    // comme le live) — tranches decimees a la
                                    // tempColor de la section
                                    var tfstep = Math.max(1, Math.ceil(tPts.length / (tPlotW / 2)))
                                    for (var tf = 0; tf < tPts.length - 1; tf += tfstep) {
                                        var tf2 = tf + tfstep < tPts.length
                                                  ? tf + tfstep : tPts.length - 1
                                        ctx.fillStyle = root.tempColor(tPts[tf2][4])
                                        ctx.beginPath()
                                        ctx.moveTo(tPts[tf][0], tPts[tf][1])
                                        ctx.lineTo(tPts[tf2][0], tPts[tf2][1])
                                        ctx.lineTo(tPts[tf2][0], tBaseY)
                                        ctx.lineTo(tPts[tf][0], tBaseY)
                                        ctx.closePath()
                                        ctx.globalAlpha = 0.16
                                        ctx.fill()
                                        ctx.globalAlpha = 1
                                    }
                                    ctx.lineWidth = 2
                                    // v47.7 : tracé T° décimé (~1 segment / 2 px)
                                    var tcstep = Math.max(1, Math.ceil(tPts.length / (tPlotW / 2)))
                                    for (var ts2 = 0; ts2 < tPts.length - 1; ts2 += tcstep) {
                                        var ts2b = ts2 + tcstep < tPts.length
                                                   ? ts2 + tcstep : tPts.length - 1
                                        var tGapNow = tPts[ts2b][2] - tPts[ts2][2] > 180
                                                      || tPts[ts2b][3] >= 1
                                                      || tPts[ts2][3] >= 1
                                        if (tGapNow) {
                                            ctx.strokeStyle = root.replayGapColor()
                                            dashSeg(ctx, tPts[ts2][0], tPts[ts2][1],
                                                    tPts[ts2b][0], tPts[ts2b][1])
                                        } else {
                                            ctx.strokeStyle = root.tempColor(tPts[ts2b][4])
                                            ctx.beginPath()
                                            ctx.moveTo(tPts[ts2][0], tPts[ts2][1])
                                            ctx.lineTo(tPts[ts2b][0], tPts[ts2b][1])
                                            ctx.stroke()
                                        }
                                    }
                                }
                            }
                        }
                        return
                    }
                    var axisW = 44
                    var botH = 26
                    var s = root.tempHist
                    var t = root.tempHistT
                    var plotW = width - axisW
                    var plotH = height - 16 - botH
                    // v42.2 : la fenetre AVANT l'echelle — l'echelle etait
                    // calculee sur TOUT l'historique 2 h (la montee du preheat
                    // ecrasait la courbe recente en haut du cadre, flottant
                    // entre deux lignes de grille, photo 13:03) ; l'echelle
                    // epouse ce qui est VISIBLE : courbe pleine hauteur,
                    // temperature plate posee sur une ligne de grille
                    var win = root.viewW
                    var end = Math.min(s.length, s.length - root.tempBackOffset)
                    var start = Math.max(0, end - win)
                    var lo = 0, hi = 10
                    if (end - start >= 2) {
                        var wv = s.slice(start, end)
                        lo = Math.min.apply(null, wv)
                        hi = Math.max.apply(null, wv)
                        if (hi - lo < 4) { lo -= 2; hi += 2 }
                        else { lo -= 1; hi += 1 }
                    }
                    // grille + etiquettes ordonnees
                    ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                    ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                    for (var g = 0; g <= 4; g++) {
                        var gy = height - botH - g * plotH / 4
                        ctx.beginPath(); ctx.moveTo(axisW, gy); ctx.lineTo(width, gy); ctx.stroke()
                        var val = lo + g * (hi - lo) / 4
                        ctx.fillText(Math.round(val) + "\u00b0", 2, gy + 4)
                    }
                    // abscisses horodatees : age reel des echantillons (2 h
                    // glissantes, pas variable : 4 s en charge, 30 s a l'arret)
                    // (v42.2 : win/end/start calcules plus haut, avant l'echelle)
                    var t0 = 0, t1 = 0
                    if (end - start >= 2 && t.length >= end) {
                        t0 = t[start]; t1 = t[end - 1]
                    }
                    var timeOk = t1 > t0
                    if (timeOk) {
                        // ages absolus depuis le dernier point (meme en balayage)
                        var tNow = t[t.length - 1]
                        for (var k = 0; k <= 4; k++) {
                            var kx = axisW + k * plotW / 4
                            ctx.beginPath(); ctx.moveTo(kx, 16); ctx.lineTo(kx, height - botH); ctx.stroke()
                            var ageMin = (tNow - (t0 + k * (t1 - t0) / 4)) / 60000
                            var lx = kx - (ageMin < 1 ? 30 : 14)
                            if (lx > width - 58) lx = width - 58
                            ctx.fillText(root.fmtAgeMin(ageMin), lx, height - 8)
                        }
                    }
                    ctx.strokeStyle = root.gridLine
                    ctx.strokeRect(axisW, 16, plotW, plotH)
                    if (end - start < 2 || !timeOk) return
                    // v47.6 : remplissage qui SUIT la couleur de la donnee
                    // (QCM du 29/12, P2) — tranches verticales decimees
                    // (~1 / 2 px), chacune peinte a la tempColor de sa
                    // portion de courbe, alpha 0.16. Avant : fill fixe
                    // teal -> bleu (v26), sans lien avec la T°.
                    var baseY = height - botH
                    var fstep = Math.max(1, Math.ceil((end - start) / (plotW / 2)))
                    for (var fi = start; fi < end - 1; fi += fstep) {
                        var fj = fi + fstep < end ? fi + fstep : end - 1
                        ctx.fillStyle = root.tempColor(s[fj])
                        ctx.beginPath()
                        ctx.moveTo(axisW + (t[fi] - t0) * plotW / (t1 - t0),
                                   baseY - ((s[fi] - lo) / (hi - lo)) * plotH)
                        ctx.lineTo(axisW + (t[fj] - t0) * plotW / (t1 - t0),
                                   baseY - ((s[fj] - lo) / (hi - lo)) * plotH)
                        ctx.lineTo(axisW + (t[fj] - t0) * plotW / (t1 - t0), baseY)
                        ctx.lineTo(axisW + (t[fi] - t0) * plotW / (t1 - t0), baseY)
                        ctx.closePath()
                        ctx.globalAlpha = 0.16
                        ctx.fill()
                        ctx.globalAlpha = 1
                    }
                    // courbe : x horodate, chaque segment prend la couleur
                    // de sa temperature
                    ctx.lineWidth = 2
                    for (var i = start; i < end - 1; i++) {
                        var xa = axisW + (t[i] - t0) * plotW / (t1 - t0)
                        var ya = height - botH - ((s[i] - lo) / (hi - lo)) * plotH
                        var xb = axisW + (t[i + 1] - t0) * plotW / (t1 - t0)
                        var yb = height - botH - ((s[i + 1] - lo) / (hi - lo)) * plotH
                        ctx.strokeStyle = root.tempColor(s[i])
                        ctx.beginPath()
                        ctx.moveTo(xa, ya)
                        ctx.lineTo(xb, yb)
                        ctx.stroke()
                    }
                }

            // glisser horizontalement = parcourir l'historique
            MouseArea {
                anchors.fill: parent
                property real lastX: -1
                onPressed: { lastX = mouse.x; mouse.accepted = true }
                onPositionChanged: {
                    if (lastX < 0) return
                    var dx = mouse.x - lastX
                    lastX = mouse.x
                    if (dx !== 0) root.panTempBy(dx / (parent.width - 90))
                }
                onReleased: lastX = -1
                onCanceled: lastX = -1
            }

            }

            // valeur live + hint sur la ligne du titre, hors du trace
            // v22 : valeur en degrade (haut teal -> bas bleu, "Memos vocaux")
            // — QText ne sait pas faire de degradé, texte dessine sur Canvas ;
            // QText invisible en mesureur pour garder le hint colle a gauche
            QText {
                id: tempValM
                visible: false
                text: (root.tempFollowLive && root.battValid) ? root.battMinC + "\u00b0C" : ""
                font.pixelSize: 15
                textBold: true
            }
            Canvas {
                id: tempVal
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 10
                width: tempValM.width + 4
                height: 20
                property string valText: tempValM.text
                onValTextChanged: requestPaint()
                onWidthChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (valText === "") return
                    var g = ctx.createLinearGradient(0, 3, 0, height - 5)
                    g.addColorStop(0.0, "#1FB3A0")
                    g.addColorStop(0.5, "#1EC1D1")
                    g.addColorStop(1.0, "#13B1E1")
                    ctx.fillStyle = g
                    ctx.font = "bold 15px sans-serif"
                    ctx.textAlign = "right"
                    ctx.textBaseline = "alphabetic"
                    ctx.fillText(valText, width - 2, height - 4)
                }
            }
            QText {
                anchors.right: tempVal.left
                anchors.rightMargin: 14
                y: 10
                // v37 : le hint n'a de sens que si le pan a du recul —
                // avant la fenetre live (v38 : 60 pts = 30 min a l'arret,
                // 150 pts = 10 min en charge), glisser ne peut rien montrer
                visible: root.replayActive ? false
                         : (root.tempFollowLive ? root.tempHist.length > root.viewW : true)
                text: root.replayActive ? ""
                      : (root.tempFollowLive ? "\u2192 glisser : historique" : "\u25cf  Direct")
                font.pixelSize: 15
                textBold: root.tempFollowLive ? false : true
                color: root.inkMain

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.tempFollowLive
                    onClicked: root.tempGoLive()
                }
            }
        }

        // ---- graphique puissance : fond clair, axes valeurs -------------
        Rectangle {
            x: content.graphX
            y: 284
            width: content.graphW
            height: content.graphH
            radius: 14
            color: root.boxColor
            border.color: root.boxBorder
            border.width: 1

            // v22 : legendes colorisees — "AC vert" = #1FB3A0 (courbe AC),
            // "DC bleu" = #13B1E1 (courbe DC), reste du titre en noir
            Row {
                x: 20; y: 8
                QText {
                    // v38 : fenetre live 10 min en charge (rejeu : 600 s),
                    // 30 min hors charge
                    // v42.2 : traction (ambre) en direct hors charge ET en
                    // rejeu de session route (demande du 23/12) ; la charge
                    // garde son titre
                    text: root.powerTractionMode
                          ? "Puissance instantan\u00e9e (kW) \u00b7 "
                            + (root.kmZoomVisible
                               ? root.kmView + " km \u00b7 " : "10 min \u00b7 ")
                          : "Puissance de recharge (kW) \u00b7 10 min \u00b7 "
                    font.pixelSize: 17; color: root.inkMain
                }
                QText { visible: !root.powerTractionMode
                        text: "AC vert"; font.pixelSize: 17; color: "#1FB3A0" }
                QText { visible: !root.powerTractionMode
                        text: " \u00b7 "; font.pixelSize: 17; color: root.inkMain }
                QText { visible: !root.powerTractionMode
                        text: "DC bleu"; font.pixelSize: 17; color: "#13B1E1" }
                QText { visible: root.powerTractionMode
                        text: "traction"; font.pixelSize: 17
                        color: root.replayDriveStroke }
            }

            // v47 : zoom fenetre traction — 20 / 50 / 100 km (boutons dans
            // la barre de titre, esprit Tesla, photo du 29/12). v47.2 :
            // visible aussi en rejeu d'une session route ; charge et rejeu
            // de charge : caches (leur fenetre reste en temps).
            Row {
                id: kmZoomRow
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 6
                spacing: 6
                visible: root.kmZoomVisible
                Repeater {
                    model: [20, 50, 100]
                    Rectangle {
                        width: 64; height: 26; radius: 13
                        color: root.kmView === modelData ? "#16325C" : "#E4E7EB"
                        border.color: root.kmView === modelData ? "#16325C" : "#9AA6B5"
                        border.width: 1
                        QText {
                            anchors.centerIn: parent
                            text: modelData + " km"
                            font.pixelSize: 13
                            color: root.kmView === modelData ? "#FFFFFF" : "#3D4757"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPressed: root.kmView = modelData
                        }
                    }
                }
            }

            Canvas {
                id: chargeCanvas
                x: 20
                y: 32
                width: parent.width - 40
                height: parent.height - 42

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    // ---- v31 rejeu : courbe grise de la session DC -------
                    if (root.replayActive) {
                        // v47.2 : rejeu d'une session de ROUTE — meme look
                        // v47 que le temps reel (deux tons degrades, moyenne,
                        // abscisses km, zoom 20/50/100). Le rejeu de CHARGE
                        // garde son habillage d'origine ci-dessous.
                        if (root.replayMeta
                                && root.replayMeta.mode === "DRIVE") {
                            root.paintDrvReplayKw(ctx, width, height)
                            return
                        }
                        var rrs = root.replaySamples
                        var rAxisW = 52, rBotH = 26
                        var rPlotW = width - rAxisW
                        var rPlotH = height - 16 - rBotH
                        var rPeak = 5
                        var ri
                        // v42.2 : pic en VALEUR ABSOLUE — la traction loggee
                        // est signee (+ traction / - regen), la regen
                        // participe a l'echelle comme le live hors charge
                        for (ri = 0; ri < rrs.length; ri++)
                            if (Math.abs(rrs[ri][2]) > rPeak)
                                rPeak = Math.abs(rrs[ri][2])
                        rPeak = rPeak * 1.05
                        // v42.4 : axe SIGNE si la session contient de la
                        // regen (kw < -1.5, hors sentinelle -1.0) — plage
                        // [-rTop, +rTop] symetrique ; la charge (kw >= 0)
                        // garde son axe 0-based a tete haute
                        var rSigned = false
                        for (ri = 0; ri < rrs.length; ri++)
                            if (rrs[ri][2] < -1.5) { rSigned = true; break }
                        var rTop = 1000
                        if (rSigned) {
                            var rStepsS = [5, 10, 20, 25, 50, 75, 100, 150, 200, 250]
                            for (ri = 0; ri < rStepsS.length; ri++)
                                if (rPeak <= rStepsS[ri]) { rTop = rStepsS[ri]; break }
                        } else {
                            var rSteps = [1, 2, 5, 10, 15, 20, 25, 30, 40, 50,
                                          60, 80, 100, 150, 250]
                            for (ri = 0; ri < rSteps.length; ri++)
                                if (rPeak <= rSteps[ri] * 4) { rTop = rSteps[ri] * 4; break }
                        }
                        ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                        ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                        for (var rg = 0; rg <= 4; rg++) {
                            var rgy = height - rBotH - rg * rPlotH / 4
                            ctx.strokeStyle = (rSigned && rg === 2)
                                    ? root.gridZero : root.gridLine   // l'axe zero se demarque
                            ctx.beginPath(); ctx.moveTo(rAxisW, rgy); ctx.lineTo(width, rgy); ctx.stroke()
                            var rval = rSigned ? (-rTop + rg * rTop / 2) : (rg * rTop / 4)
                            ctx.fillText((rval % 1 === 0 ? rval : rval.toFixed(1)) + "", 2, rgy + 4)
                        }
                        ctx.strokeStyle = root.gridLine
                        ctx.strokeRect(rAxisW, 16, rPlotW, rPlotH)
                        var rTMax = rrs.length ? rrs[rrs.length - 1][0] : 1
                        // v31.2 : fenetre defilante de 600 s dans la session ;
                        // backOffset (ech. de 30 s) = recul depuis la fin.
                        // v41 : session courte (<= 20 ech.) affichee ENTIÈRE —
                        // l'ancien calcul en echantillons verrouillait le pan
                        // (le 23/12 09:09 : 11 ech. sur 1236 s = fenetre de
                        // fin vide, pan a 0, courbe de puissance invisible)
                        var rTRight, rTLeft
                        // v42.4 : pas MOYEN reel des echantillons (les vieux
                        // logs route = 10 s, les nouveaux = 2 s depuis ce soir,
                        // la charge = 30 s) — plus robuste qu'un pitch par mode
                        var rPitch = 30
                        if (rrs.length > 1)
                            rPitch = Math.max(1, Math.round((rrs[rrs.length - 1][0]
                                       - rrs[0][0]) / (rrs.length - 1)))
                        if (rrs.length <= root.replayViewPow) {
                            rTLeft = 0
                            rTRight = Math.max(rTMax, 60)
                        } else {
                            rTRight = rTMax - root.backOffset * rPitch
                            rTLeft = rTRight - root.replayViewPow * 30
                            if (rTLeft < 0) {
                                rTLeft = 0
                                if (rTRight < 60) rTRight = 60
                            }
                        }
                        if (rrs.length >= 2 && rTRight > rTLeft) {
                            var rX = function(ix) {
                                return rAxisW + (rrs[ix][0] - rTLeft)
                                       / (rTRight - rTLeft) * rPlotW
                            }
                            var rY = function(iy) {
                                // v42.4 : SIGNE — la regen descend sous l'axe
                                // zero (axe symetrique), comme le live hors
                                // charge ; l'axe 0-based reste pour la charge
                                if (rSigned)
                                    return height - rBotH
                                           - ((rrs[iy][2] + rTop) / (2 * rTop)) * rPlotH
                                return height - rBotH - (rrs[iy][2] / rTop) * rPlotH
                            }
                            ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                            for (var rk = 0; rk <= 4; rk++) {
                                var rkx = rAxisW + rk * rPlotW / 4
                                var rkT = rTLeft + (rTRight - rTLeft) * rk / 4
                                var rAgeMin = Math.round((rTMax - rkT) / 60)
                                ctx.fillText(rAgeMin <= 0 ? "fin" : "-" + rAgeMin + " min",
                                             rkx - (rAgeMin <= 0 ? 12 : 16), height - 8)
                            }
                            ctx.save()
                            ctx.beginPath()
                            ctx.rect(rAxisW, 0, rPlotW, height)
                            ctx.clip()
                            var rStart = 0
                            while (rStart < rrs.length - 1
                                   && rrs[rStart + 1][0] < rTLeft) rStart++
                            var rPts = []
                            // v42.2 : plus de saut des kw negatifs — en route
                            // la regen est une mesure reelle, on la trace ; le
                            // skip n'avait de sens que pour la charge (kw >= 0)
                            for (ri = rStart; ri < rrs.length; ri++) {
                                if (rrs[ri][0] > rTRight) break
                                // v41 : 5e element = kw_src (pointille si 1)
                                rPts.push([rX(ri), rY(ri), rrs[ri][0],
                                           root.replaySrcOf(rrs[ri])])
                            }
                            root.strokeReplayPath(ctx, rPts)
                            // legende des segments reconstruits (si gap visible)
                            var rGap = false
                            var rgi
                            for (rgi = 1; rgi < rPts.length; rgi++)
                                if (rPts[rgi][2] - rPts[rgi - 1][2] > 180
                                        || rPts[rgi][3] >= 1
                                        || rPts[rgi - 1][3] >= 1) rGap = true
                            if (rGap) {
                                ctx.fillStyle = root.inkSub; ctx.font = "11px sans-serif"
                                ctx.fillText("\u2500 \u2500 reconstruction",
                                             rAxisW + 10, 28)
                            }
                            ctx.fillStyle = root.replayStrokeColor()
                            for (ri = rStart; ri < rrs.length; ri += 6) {
                                if (rrs[ri][0] < rTLeft || rrs[ri][0] > rTRight) continue
                                ctx.beginPath()
                                ctx.arc(rX(ri), rY(ri), 3, 0, 2 * Math.PI)
                                ctx.fill()
                            }
                            ctx.restore()
                        }
                        return
                    }
                    // v42.2 : hors charge — tracé traction (drvKwHist).
                    // v47 : plus de condition sur le contenu — la fonction
                    // dessine elle-meme le cadre vide ("aucune route")
                    // tant qu'aucune session n'a ete tracee.
                    if (root.powerTractionMode) {
                        root.paintDrvKw(ctx, width, height)
                        return
                    }
                    var axisW = 52
                    var botH = 26
                    var s = root.kwHist
                    var m = root.chgModeHist
                    var plotW = width - axisW
                    var sc = root.niceKwScale()
                    var plotH = height - 16 - botH
                    var top = sc.top
                    // grille + etiquettes ordonnees
                    ctx.strokeStyle = root.gridLine; ctx.lineWidth = 1
                    ctx.fillStyle = root.inkMain; ctx.font = "12px sans-serif"
                    for (var g = 0; g <= 4; g++) {
                        var gy = height - botH - g * plotH / 4
                        ctx.beginPath(); ctx.moveTo(axisW, gy); ctx.lineTo(width, gy); ctx.stroke()
                        var val = g * sc.step
                        ctx.fillText((val % 1 === 0 ? val : val.toFixed(1)) + "", 2, gy + 4)
                    }
                    // abscisses : age des echantillons de la fenetre visible
                    // (v42.4 : kwViewW — la fenetre kw, distincte de viewW)
                    var win = root.kwViewW
                    var end = Math.min(s.length, s.length - root.backOffset)
                    var start = Math.max(0, end - win)
                    if (s.length > 0) {
                        for (var k = 0; k <= 4; k++) {
                            var kx = axisW + k * plotW / 4
                            ctx.beginPath(); ctx.moveTo(kx, 16); ctx.lineTo(kx, height - botH); ctx.stroke()
                            var idx = start + k * (end - 1 - start) / 4
                            var ageMin = Math.round((s.length - 1 - idx) * 4 / 60)
                            ctx.fillText(ageMin <= 0 ? "maintenant" : "-" + ageMin + " min",
                                         kx - (ageMin <= 0 ? 30 : 14), height - 8)
                        }
                    }
                    ctx.strokeStyle = root.gridLine
                    ctx.strokeRect(axisW, 16, plotW, plotH)
                    if (end - start < 2) return
                    var bw = plotW / (win - 1)
                    var baseY = height - botH
                    // v26 : style mini-graphe SOC — silhouette remplie en
                    // degrade doux (teal -> bleu, alpha faible) + ligne de
                    // crete coloree par mode (AC teal / DC bleu)
                    var xOf = function(j) { return axisW + (j - start) * bw }
                    var yOf = function(j) { return baseY - (s[j] / top) * plotH }
                    var fill = ctx.createLinearGradient(0, 16, 0, baseY)
                    fill.addColorStop(0, "rgba(31,179,160,0.30)")
                    fill.addColorStop(1, "rgba(19,177,225,0.04)")
                    var runs = [], rs = -1
                    for (var j = start; j < end; j++) {
                        var ok = s[j] > 0 && m[j] !== ""
                        if (ok && rs < 0) rs = j
                        if ((!ok || j === end - 1) && rs >= 0) {
                            var re = ok ? j : j - 1
                            if (re > rs) runs.push([rs, re])
                            rs = -1
                        }
                    }
                    ctx.fillStyle = fill
                    for (var r = 0; r < runs.length; r++) {
                        var a = runs[r][0], b = runs[r][1]
                        ctx.beginPath()
                        ctx.moveTo(xOf(a), yOf(a))
                        for (var j2 = a + 1; j2 <= b; j2++) ctx.lineTo(xOf(j2), yOf(j2))
                        ctx.lineTo(xOf(b), baseY)
                        ctx.lineTo(xOf(a), baseY)
                        ctx.closePath()
                        ctx.fill()
                    }
                    ctx.lineJoin = "round"; ctx.lineCap = "round"; ctx.lineWidth = 2.5
                    for (var r2 = 0; r2 < runs.length; r2++) {
                        var a2 = runs[r2][0], b2 = runs[r2][1]
                        for (var j3 = a2; j3 < b2; j3++) {
                            ctx.strokeStyle = m[j3 + 1] === "DC" ? "#13B1E1" : "#1FB3A0"
                            ctx.beginPath()
                            ctx.moveTo(xOf(j3), yOf(j3))
                            ctx.lineTo(xOf(j3 + 1), yOf(j3 + 1))
                            ctx.stroke()
                        }
                    }
                }

            // glisser horizontalement = parcourir l'historique
            MouseArea {
                anchors.fill: parent
                property real lastX: -1
                onPressed: { lastX = mouse.x; mouse.accepted = true }
                onPositionChanged: {
                    if (lastX < 0) return
                    var dx = mouse.x - lastX
                    lastX = mouse.x
                    if (dx !== 0) root.panBy(dx / (parent.width - 90))
                }
                onReleased: lastX = -1
                onCanceled: lastX = -1
            }

            }

            // valeur live + hint sur la ligne du titre, hors du trace
            // v22 : valeur en degrade (haut teal -> bas bleu, "Memos vocaux"),
            // QText invisible en mesureur (voir tempVal)
            QText {
                id: chargeValM
                visible: false
                text: (root.followLive && root.charging && root.kwShown > 0)
                      ? root.fmtKw(root.kwShown) + " kW" : ""
                font.pixelSize: 15
                textBold: true
            }
            Canvas {
                id: chargeVal
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 10
                width: chargeValM.width + 4
                height: 20
                property string valText: chargeValM.text
                onValTextChanged: requestPaint()
                onWidthChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    if (valText === "") return
                    var g = ctx.createLinearGradient(0, 3, 0, height - 5)
                    g.addColorStop(0.0, "#1FB3A0")
                    g.addColorStop(0.5, "#1EC1D1")
                    g.addColorStop(1.0, "#13B1E1")
                    ctx.fillStyle = g
                    ctx.font = "bold 15px sans-serif"
                    ctx.textAlign = "right"
                    ctx.textBaseline = "alphabetic"
                    ctx.fillText(valText, width - 2, height - 4)
                }
            }
            QText {
                // v47.2 : ancre a GAUCHE des boutons km quand ils sont la
                // (sinon ils se chevauchent — constate en reel le 29/12) ;
                // sans boutons (charge, rejeu charge) : l'ancrage d'origine
                anchors.right: root.kmZoomVisible ? kmZoomRow.left : chargeVal.left
                anchors.rightMargin: 12
                y: 10
                // v37 : idem temperature — pas de hint sans recul possible
                // (live v38 : 150 pts en charge = 10 min, 60 pts hors charge
                // = 30 min ; rejeu : fenetre 600 s)
                visible: root.replayActive ? root.replaySamples.length > root.replayViewPow
                         : (root.followLive ? root.kwHist.length > root.viewW : true)
                text: root.replayActive
                      ? (root.followLive ? "\u2192 glisser : session" : "\u25cf  fin")
                      : (root.followLive ? "\u2192 glisser : historique" : "\u25cf  Direct")
                font.pixelSize: 15
                textBold: root.followLive ? false : true
                color: root.inkMain

                MouseArea {
                    anchors.fill: parent
                    enabled: !root.followLive
                    onClicked: root.goLive()
                }
            }
        }

        // ---- v11 etape 3 : box session de recharge (colonne droite 1) ----
        Rectangle {
            anchors.right: parent.right
            y: 110
            width: content.rightW
            height: content.rightTopH
            radius: 14; color: root.boxColor; border.color: root.boxBorder; border.width: 1

            QText { x: 20; y: 12; text: "Session de recharge"; font.pixelSize: 17; color: root.inkMain }
            // statut en haut a droite (v14 : + heure de fin estimee en AC)
            // v22 : "fin ~ hh h mm" en texte degrade (haut teal -> bas bleu,
            // degrade "Memos vocaux") — QText ne sait pas faire de degradé,
            // le texte est donc dessine sur Canvas ; le statut reste noir
            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 14
                width: 300
                height: 20
                // v22 : seul le "fin ~ hh h mm" (valeur calculee) reste en
                // degrade vertical — le statut ("en charge AC", etc.) est noir
                property string stBase: {
                    var t = BattMon.tick                 // rafraichit le statut a chaque tick
                    if (root.replayActive) return "rejeu"
                    return root.charging ? "en charge " + root.chgMode
                                         : (BattMon.lastSessMin >= 0 ? "session termin\u00e9e" : "hors charge")
                }
                property string stFin: BattMon.acFinTimeText()   // AC uniquement ("" sinon)
                onStBaseChanged: requestPaint()
                onStFinChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.font = "15px sans-serif"
                    ctx.textBaseline = "alphabetic"
                    var g = ctx.createLinearGradient(0, 3, 0, height - 5)
                    g.addColorStop(0.0, "#1FB3A0")
                    g.addColorStop(0.5, "#1EC1D1")
                    g.addColorStop(1.0, "#13B1E1")
                    ctx.textAlign = "right"
                    if (stFin !== "") {
                        // suffixe "fin ~ ..." en degrade, prefixe en noir
                        var wFin = ctx.measureText(stFin).width
                        ctx.fillStyle = g
                        ctx.fillText(stFin, width, height - 4)
                        ctx.fillStyle = root.inkMain
                        ctx.fillText(stBase + " \u00b7 ", width - wFin, height - 4)
                    } else {
                        // v31 : "rejeu" en gris, statuts live en noir
                        ctx.fillStyle = root.replayActive ? root.inkSub : root.inkMain
                        ctx.fillText(stBase, width, height - 4)
                    }
                }
            }

            // colonne gauche : temps + energie de session
            QText { x: 20; y: 48; text: "Temps"; font.pixelSize: 15; color: root.inkMain }
            QText {
                x: 20; y: 70
                text: {
                    var t = BattMon.tick                  // rafraichit la duree a chaque tick
                    if (root.replayActive && root.replayMeta)
                        return BattMon.fmtDur(root.replayMeta.duration_s / 60.0)
                    if (root.charging && BattMon.sessRelS >= 0)
                        return BattMon.fmtDur(BattMon.sessRelS / 60.0)
                    return BattMon.lastSessMin >= 0 ? BattMon.fmtDur(BattMon.lastSessMin) : "--"
                }
                font.pixelSize: 34; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }
            QText { x: 20; y: 126; text: "Energie"; font.pixelSize: 15; color: root.inkMain }
            QText {
                x: 20; y: 148
                text: {
                    if (root.replayActive)
                        return (root.replayMeta && root.replayMeta.energy_kwh >= 0)
                               ? root.replayMeta.energy_kwh.toFixed(1) + " kWh" : "--"
                    return root.charging
                          ? (BattMon.sessKwh > 0 ? BattMon.sessKwh.toFixed(1) + " kWh" : "--")
                          : (BattMon.lastSessKwh >= 0 ? BattMon.lastSessKwh.toFixed(1) + " kWh" : "--")
                }
                font.pixelSize: 34; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }

            // colonne centrale : puissance moyenne depuis le debut de charge
            // v35 : SOC de la session (depart -> fin) dans le creux du bas
            QText { x: 195; y: 48; text: "Puissance moyenne"; font.pixelSize: 15; color: root.inkMain }
            QText { x: 195; y: 126; text: "SOC"; font.pixelSize: 15; color: root.inkMain }
            QText {
                x: 195; y: 148
                text: {
                    var s = (root.replayActive && root.replayMeta)
                            ? root.fmtSocRange(root.replayMeta.soc_start,
                                               root.replayMeta.soc_end, false) : ""
                    // v46 : plage SOC live (debut de session -> maintenant) —
                    // les photos montraient "SOC --" en pleine charge DC
                    if (s === "" && root.charging && BattMon.sessStartSoc >= 0)
                        s = root.fmtSocRange(BattMon.sessStartSoc,
                                             root.socPct, false)
                    return s !== "" ? s : "--"
                }
                // v42.2 : 34 -> 28 px — "65 -> 93 %" en 34 px percutait la
                // colonne Estime 100 % (x 365, photo du 23/12 « PAS BEAU ») ;
                // 28 px tient meme le pire cas "100 -> 100 %"
                font.pixelSize: 28; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }
            QText {
                x: 195; y: 70
                text: {
                    var t = BattMon.tick                  // rafraichit la moyenne a chaque tick
                    if (root.replayActive && root.replayMeta)
                        return root.replayMeta.avg_kw >= 0
                               ? root.fmtKw(root.replayMeta.avg_kw) + " kW" : "--"
                    if (root.charging && BattMon.sessRelS > 0) {
                        var h = BattMon.sessRelS / 3600.0
                        if (h > 0 && BattMon.sessKwh > 0)
                            return root.fmtKw(BattMon.sessKwh / h) + " kW"
                        return "--"
                    }
                    if (BattMon.lastSessKwh >= 0 && BattMon.lastSessMin > 0)
                        return root.fmtKw(BattMon.lastSessKwh / (BattMon.lastSessMin / 60.0)) + " kW"
                    return "--"
                }
                font.pixelSize: 34; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }

            // colonne droite : estimations 80 % / 100 %
            // (v14 : en AC, decompte temps-reel — re-evalue a chaque tick 2 s)
            // v31 : pendant un rejeu, "atteint" si le SOC final l'a atteint
            QText { x: 365; y: 48; text: "Estim\u00e9 80 %"; font.pixelSize: 15; color: root.inkMain }
            QText {
                x: 365; y: 70
                text: {
                    var t = BattMon.tick
                    if (root.replayActive && root.replayMeta)
                        return root.replayMeta.soc_end >= 80 ? "atteint" : "--"
                    var e = BattMon.estMinTo(80)
                    return e === -2 ? "atteint" : BattMon.fmtDur(e)
                }
                font.pixelSize: 34; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }
            QText { x: 365; y: 126; text: "Estim\u00e9 100 %"; font.pixelSize: 15; color: root.inkMain }
            QText {
                x: 365; y: 148
                text: {
                    var t = BattMon.tick
                    if (root.replayActive && root.replayMeta)
                        return root.replayMeta.soc_end >= 99.5 ? "atteint" : "--"
                    return BattMon.fmtDur(BattMon.estMinTo100())
                }
                font.pixelSize: 34; textBold: true
                color: root.replayActive ? root.inkSub : "#1FB3A0"
            }
        }

        // ---- v11 etape 4 : box cout de la recharge (colonne droite 2) ----
        Rectangle {
            id: costBox
            // v49 : correctif bug v48 — la propriete n'etait jamais declaree,
            // pullPrice() echouait donc silencieusement (prix jamais restaure)
            property bool priceRestored: false
            anchors.right: parent.right
            y: 330
            width: content.rightW
            height: content.rightBotH
            radius: 14; color: root.boxColor; border.color: root.boxBorder; border.width: 1
            clip: true

            readonly property real priceKwh: wUnit.item && wDix.item && wCen.item
                        ? wUnit.item.digit + wDix.item.digit / 10.0 + wCen.item.digit / 100.0
                        : 0.59

            // v48 : kWh restants jusqu'a la cible de charge (80 %, ou 100 %
            // si SOC deja >= 80) — base de la projection hors charge
            readonly property real kwhToTarget: (root.socPct >= 0 && root.capacityKwh > 0)
                ? Math.max(0, ((root.socPct < 80 ? 80 : 100) - root.socPct)
                              / 100.0 * root.capacityKwh)
                : -1

            QText { x: 20; y: 12; text: "Co\u00fbt de la recharge  \u20ac/kW"; font.pixelSize: 17; color: root.inkMain }
            QText {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 12
                text: "Co\u00fbt estim\u00e9"
                font.pixelSize: 15; color: root.inkMain
            }
            QText {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 32
                text: {
                    // v48 : hors charge → projection du prochain branchement
                    if (!root.replayActive && !root.charging) {
                        if (costBox.kwhToTarget < 0)
                            return "-- \u20ac"
                        return (costBox.kwhToTarget * costBox.priceKwh).toFixed(2) + " \u20ac"
                    }
                    // v31 : pendant un rejeu, energie de la session rejouee
                    // v38 : energie compensee du daemon (energy_total_kwh =
                    // logge + gap SOC des coupures contact) si present
                    var kwh = root.replayActive
                              ? (root.replayMeta && root.replayMeta.energy_total_kwh >= 0
                                 ? root.replayMeta.energy_total_kwh
                                 : (root.replayMeta && root.replayMeta.energy_kwh >= 0
                                    ? root.replayMeta.energy_kwh : -1))
                              : (root.charging
                                 ? (BattMon.sessKwh > 0 ? BattMon.sessKwh : -1)
                                 : (BattMon.lastSessKwh >= 0 ? BattMon.lastSessKwh : -1))
                    if (kwh < 0)
                        return "-- \u20ac"
                    // v31.2 : en rejeu, prix fige (enregistre si present)
                    var p = root.replayActive && root.replayPrice >= 0
                            ? root.replayPrice : costBox.priceKwh
                    return (kwh * p).toFixed(2) + " \u20ac"
                }
                font.pixelSize: 42; textBold: true
                color: root.replayActive ? "#5F747D" : "#13B1E1"
            }
            // v31 : legende du rejeu sous le cout (molette x energie session)
            QText {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 84
                visible: root.replayActive && root.replayMeta !== null
                // v32 : legende reduite — le prefixe energie (avec le detail
                // logges/compenses de la v38) debordait sous les molettes ;
                // on garde "x,xx EUR/kWh - enregistre/prix actuel"
                text: root.replayMeta
                      ? ((root.replayPrice >= 0
                         ? root.replayPrice : costBox.priceKwh).toFixed(2)
                         + " \u20ac/kWh"
                         + (root.replayMeta.price_eur_kwh !== undefined
                            && root.replayMeta.price_eur_kwh >= 0
                            ? " \u00b7 enregistr\u00e9" : " \u00b7 prix actuel"))
                      : ""
                font.pixelSize: 13; color: root.inkSub
            }

            // v31.2 : archive le prix aupres du daemon (price.txt + en-tete
            // des nouvelles sessions) a chaque changement de molette
            function pushPrice() {
                try {
                    var xhr = new XMLHttpRequest()
                    xhr.open("GET", "http://127.0.0.1:8088/price?v="
                             + costBox.priceKwh.toFixed(2), true)
                    xhr.send(null)
                } catch (e) {}
            }
            // v48 : au demarrage, restaure le dernier prix archive avant
            // toute interaction (les molettes ne partent plus de 0.59 en dur)
            function pullPrice() {
                var xhr = new XMLHttpRequest()
                xhr.open("GET", "http://127.0.0.1:8088/price", true)
                xhr.onreadystatechange = function() {
                    if (xhr.readyState !== XMLHttpRequest.DONE)
                        return
                    costBox.priceRestored = true
                    if (xhr.status === 200) {
                        try {
                            var v = JSON.parse(xhr.responseText).price_eur_kwh
                            if (v >= 0) {
                                wUnit.item.digit = Math.floor(v) % 10
                                wDix.item.digit = Math.floor(v * 10) % 10
                                wCen.item.digit = Math.round(v * 100) % 10
                            }
                        } catch (e) {}
                    }
                }
                xhr.send(null)
            }
            onPriceKwhChanged: pushPriceTimer.restart()
            Timer {
                id: pushPriceTimer
                interval: 400
                onTriggered: costBox.pushPrice()
            }
            Timer {
                id: pullRetry
                interval: 4000
                running: !costBox.priceRestored
                repeat: true
                onTriggered: costBox.pullPrice()
            }
            Component.onCompleted: pullPrice()

            // ---- molette tambour 3D : tambour + glisser vertical ----
            Component {
                id: drumColumn
                Item {
                    id: col
                    property int digit: 0
                    width: 48; height: 150

                    function rr(ctx, x, y, w, h, r) {
                        ctx.beginPath()
                        ctx.moveTo(x + r, y)
                        ctx.lineTo(x + w - r, y)
                        ctx.quadraticCurveTo(x + w, y, x + w, y + r)
                        ctx.lineTo(x + w, y + h - r)
                        ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
                        ctx.lineTo(x + r, y + h)
                        ctx.quadraticCurveTo(x, y + h, x, y + h - r)
                        ctx.lineTo(x, y + r)
                        ctx.quadraticCurveTo(x, y, x + r, y)
                        ctx.closePath()
                    }

                    // tambour agrandi : 48 x 150
                    Item {
                        id: drum
                        y: 0
                        width: 48; height: 150
                        Canvas {
                            anchors.fill: parent
                            Component.onCompleted: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                // v24 : tambour decoupe en capsule (coins
                                // transparents) comme l'apercu v47 — sinon le
                                // rectangle plein ressort sur le fond filaire
                                ctx.save()
                                col.rr(ctx, 0, 0, width, height, 9)
                                ctx.clip()
                                // tambour : degrade vertical de l'icone
                                // "Memos vocaux" (couleurs mesurees)
                                var g = ctx.createLinearGradient(0, 0, 0, height)
                                g.addColorStop(0.0, "#1FB3A0")
                                g.addColorStop(0.5, "#1EC1D1")
                                g.addColorStop(1.0, "#13B1E1")
                                ctx.fillStyle = g
                                ctx.fillRect(0, 0, width, height)
                                // ombrage cylindrique lateral
                                var sh = ctx.createLinearGradient(0, 0, width, 0)
                                sh.addColorStop(0.0, "rgba(6,60,52,0.37)")
                                sh.addColorStop(0.5, "rgba(6,60,52,0)")
                                sh.addColorStop(1.0, "rgba(6,60,52,0.37)")
                                ctx.fillStyle = sh
                                ctx.fillRect(0, 0, width, height)
                                // reflet vertical brillant
                                var hi = ctx.createLinearGradient(0, 0, width, 0)
                                hi.addColorStop(0.16, "rgba(255,255,255,0)")
                                hi.addColorStop(0.36, "rgba(255,255,255,0.24)")
                                hi.addColorStop(0.56, "rgba(255,255,255,0)")
                                ctx.fillStyle = hi
                                ctx.fillRect(0, 0, width, height)
                                // fenetre centrale sombre (compteur)
                                var wTop = (height - 40) / 2
                                ctx.fillStyle = "rgba(8,70,62,0.82)"
                                col.rr(ctx, 1, wTop, width - 2, 40, 6)
                                ctx.fill()
                                // filets clairs haut/bas de la fenetre
                                ctx.strokeStyle = "rgba(190,235,228,0.5)"
                                ctx.lineWidth = 1
                                ctx.beginPath()
                                ctx.moveTo(2, wTop + 0.5); ctx.lineTo(width - 2, wTop + 0.5)
                                ctx.moveTo(2, wTop + 39.5); ctx.lineTo(width - 2, wTop + 39.5)
                                ctx.stroke()
                                ctx.restore()
                                // bord (hors clip, trait complet)
                                ctx.strokeStyle = "#0B584E"
                                col.rr(ctx, 0.5, 0.5, width - 1, height - 1, 9)
                                ctx.stroke()
                            }
                        }
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -40
                            text: String((col.digit + 9) % 10)
                            font.pixelSize: 18; color: "#C6EAE3"
                        }
                        // ombre puis chiffre courant
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 1
                            text: String(col.digit)
                            font.pixelSize: 33; textBold: true; color: "#08423A"
                        }
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            text: String(col.digit)
                            font.pixelSize: 33; textBold: true; color: "#FFFFFF"
                        }
                        QText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 40
                            text: String((col.digit + 1) % 10)
                            font.pixelSize: 18; color: "#C6EAE3"
                        }
                        MouseArea {
                            anchors.fill: parent
                            property real lastY: 0
                            property real acc: 0
                            onPressed: { lastY = mouse.y; acc = 0 }
                            onPositionChanged: {
                                acc += mouse.y - lastY
                                lastY = mouse.y
                                while (acc <= -18) {
                                    col.digit = (col.digit + 1) % 10
                                    acc += 18
                                }
                                while (acc >= 18) {
                                    col.digit = (col.digit + 9) % 10
                                    acc -= 18
                                }
                            }
                        }
                    }

                    // fleches-boutons (ombre portee) : + / - de la molette,
                    // centrees sur la colonne ; le glisser du tambour reste actif
                    Item {
                        id: btnUp
                        width: 36; height: 22
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: -28
                        Rectangle {                                 // ombre portee
                            y: 2; width: parent.width; height: parent.height
                            radius: 11; color: "#232B2F"; opacity: 0.35
                        }
                        Rectangle {                                 // face grise
                            anchors.fill: parent
                            radius: 11
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#5E676C" }
                                GradientStop { position: 1.0; color: "#464E53" }
                            }
                            border.color: "#394145"; border.width: 1
                        }
                        Canvas {
                            anchors.fill: parent
                            Component.onCompleted: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.fillStyle = "#FFFFFF"
                                ctx.beginPath()
                                ctx.moveTo(12, 13.5)
                                ctx.lineTo(18, 7.5)
                                ctx.lineTo(24, 13.5)
                                ctx.lineTo(24, 16.5)
                                ctx.lineTo(18, 10.5)
                                ctx.lineTo(12, 16.5)
                                ctx.closePath()
                                ctx.fill()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPressed: btnUp.opacity = 0.6
                            onReleased: btnUp.opacity = 1
                            onCanceled: btnUp.opacity = 1
                            onClicked: col.digit = (col.digit + 1) % 10
                        }
                    }
                    Item {
                        id: btnDown
                        width: 36; height: 22
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 156
                        Rectangle {                                 // ombre portee
                            y: 2; width: parent.width; height: parent.height
                            radius: 11; color: "#232B2F"; opacity: 0.35
                        }
                        Rectangle {                                 // face grise
                            anchors.fill: parent
                            radius: 11
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#5E676C" }
                                GradientStop { position: 1.0; color: "#464E53" }
                            }
                            border.color: "#394145"; border.width: 1
                        }
                        Canvas {
                            anchors.fill: parent
                            Component.onCompleted: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.fillStyle = "#FFFFFF"
                                ctx.beginPath()
                                ctx.moveTo(12, 8.5)
                                ctx.lineTo(18, 14.5)
                                ctx.lineTo(24, 8.5)
                                ctx.lineTo(24, 5.5)
                                ctx.lineTo(18, 11.5)
                                ctx.lineTo(12, 5.5)
                                ctx.closePath()
                                ctx.fill()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPressed: btnDown.opacity = 0.6
                            onReleased: btnDown.opacity = 1
                            onCanceled: btnDown.opacity = 1
                            onClicked: col.digit = (col.digit + 9) % 10
                        }
                    }
                }
            }
            Loader { id: wUnit; sourceComponent: drumColumn; x: 24; y: 64; onLoaded: item.digit = 0 }
            // point decimal : disque centre au pixel sur le tambour (y=139),
            // le centrage par boite de ligne du glyph "." n'est pas fiable
            Rectangle {
                x: 78; y: 135; width: 8; height: 8; radius: 4
                color: "#222222"
            }
            Loader { id: wDix; sourceComponent: drumColumn; x: 92; y: 64; onLoaded: item.digit = 5 }
            Loader { id: wCen; sourceComponent: drumColumn; x: 150; y: 64; onLoaded: item.digit = 9 }
            // ---- voiture 3D animee : halo + cable + pulses + voiture (SOC) ----
            Rectangle {
                visible: root.charging
                x: 206; y: 262; width: 288; height: 17; radius: 8
                color: "#96DED2"
                SequentialAnimation on opacity {
                    running: root.charging; loops: Animation.Infinite
                    NumberAnimation { from: 0.22; to: 0.57; duration: 1200; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.57; to: 0.22; duration: 1200; easing.type: Easing.InOutSine }
                }
            }
            // v51 : voiture 3D STATIQUE, tournee au doigt — 36 trames PNG 260x154
            // (modele extrait de l'APK evDash, CC-BY 4.0 dannzjs/Sketchfab) ;
            // glisser horizontalement = tourner, relacher = reste en place ;
            // Image + Repeater + MouseArea uniquement (pas de Canvas, pas de
            // texture geante, pas de Timer) : risque ecran noir minimal
            Item {
                id: carWrap
                x: 210; y: 112; width: 280; height: 166
                property int frame: 15
                property real acc: 0
                MouseArea {
                    anchors.fill: parent
                    property real lastX: 0
                    onPressed: {
                        lastX = mouse.x
                        carWrap.acc = 0
                    }
                    onPositionChanged: {
                        if (!pressed)
                            return
                        carWrap.acc += mouse.x - lastX
                        lastX = mouse.x
                        var step = Math.floor(carWrap.acc / 5)
                        if (step !== 0) {
                            carWrap.acc -= step * 5
                            carWrap.frame = ((carWrap.frame - step) % 36 + 36) % 36
                        }
                    }
                }
                Repeater {
                    model: 36
                    Image {
                        source: "../component/battmon/rot3d/rot" + index + ".png"
                        visible: index === carWrap.frame
                        width: 280; height: 166
                        fillMode: Image.Stretch
                        cache: true
                    }
                }
            }
            Canvas {
                id: cableCv
                x: 426; y: 164; width: 76; height: 114
                visible: root.charging
                property real ax: 71
                property real ay: 108
                property real cx1: 44
                property real cy1: 88
                property real bx: 53
                property real by: 9
                function bfx(u) {
                    var v = 1 - u
                    return v * v * ax + 2 * v * u * cx1 + u * u * bx
                }
                function bfy(u) {
                    var v = 1 - u
                    return v * v * ay + 2 * v * u * cy1 + u * u * by
                }
                onVisibleChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#696E73"
                    ctx.lineWidth = 3
                    ctx.beginPath()
                    ctx.moveTo(ax, ay)
                    for (var i = 1; i <= 20; i++) {
                        var u = i / 20
                        ctx.lineTo(bfx(u), bfy(u))
                    }
                    ctx.stroke()
                    ctx.fillStyle = "#50555A"
                    ctx.beginPath()
                    ctx.arc(bx, by, 4, 0, 2 * Math.PI)
                    ctx.fill()
                }
            }
            Item {
                id: pulseA
                visible: root.charging
                width: 14; height: 14
                property real t: 0
                x: cableCv.x + cableCv.bfx(t) - 7
                y: cableCv.y + cableCv.bfy(t) - 7
                NumberAnimation on t {
                    from: 0; to: 1; duration: 2400
                    loops: Animation.Infinite; running: root.charging
                }
                Rectangle { anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: "#50E696"; opacity: 0.4 }
                Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: "#78F0AF"; opacity: 0.59 }
                Rectangle { anchors.centerIn: parent; width: 4; height: 4; radius: 2; color: "#EBFFF5" }
            }
            Item {
                id: pulseB
                visible: root.charging
                width: 14; height: 14
                property real t: (pulseA.t + 0.5) % 1.0
                x: cableCv.x + cableCv.bfx(t) - 7
                y: cableCv.y + cableCv.bfy(t) - 7
                Rectangle { anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: "#50E696"; opacity: 0.4 }
                Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: "#78F0AF"; opacity: 0.59 }
                Rectangle { anchors.centerIn: parent; width: 4; height: 4; radius: 2; color: "#EBFFF5" }
            }
            Canvas {
                id: badgeCv
                x: 210; y: 138; width: 44; height: 44
                visible: root.charging
                property real glowK: 0
                Timer {
                    interval: 50; running: root.charging; repeat: true
                    onTriggered: parent.glowK = (parent.glowK + 0.1309) % 1.0
                }
                onVisibleChanged: requestPaint()
                onGlowKChanged: requestPaint()
                Component.onCompleted: requestPaint()
                function boltPath(ctx, dx, dy) {
                    var c = 22, r = 15
                    var pts = [[0.27, -0.60], [-0.40, 0.07], [-0.07, 0.07],
                               [-0.27, 0.60], [0.40, -0.07], [0.07, -0.07]]
                    ctx.beginPath()
                    ctx.moveTo(c + pts[0][0] * r + dx, c + pts[0][1] * r + dy)
                    for (var i = 1; i < pts.length; i++)
                        ctx.lineTo(c + pts[i][0] * r + dx, c + pts[i][1] * r + dy)
                    ctx.closePath()
                }
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var c = 22
                    var ga = Math.max(0, 120 + 60 * Math.sin(2 * Math.PI * glowK + 0.9)) / 255
                    var glows = [[1.5, 0.30], [1.3, 0.50], [1.14, 0.80]]
                    for (var i = 0; i < glows.length; i++) {
                        ctx.fillStyle = "rgba(60,200,120," + (ga * glows[i][1]).toFixed(3) + ")"
                        ctx.beginPath()
                        ctx.arc(c, c, 15 * glows[i][0], 0, 2 * Math.PI)
                        ctx.fill()
                    }
                    var g = ctx.createLinearGradient(0, c - 15, 0, c + 15)
                    g.addColorStop(0, "#80E8AA"); g.addColorStop(0.5, "#34C47C")
                    g.addColorStop(1, "#128A4C")
                    ctx.fillStyle = g
                    ctx.beginPath()
                    ctx.arc(c, c, 15, 0, 2 * Math.PI)
                    ctx.fill()
                    ctx.strokeStyle = "rgba(225,255,238,0.8)"
                    ctx.lineWidth = 2
                    ctx.beginPath()
                    ctx.arc(c, c, 13, Math.PI * 1.14, Math.PI * 1.86)
                    ctx.stroke()
                    ctx.fillStyle = "rgba(14,96,54,0.6)"
                    boltPath(ctx, 1.2, 1.2)
                    ctx.fill()
                    ctx.fillStyle = "#FFFFFF"
                    boltPath(ctx, 0, 0)
                    ctx.fill()
                }
                SequentialAnimation on scale {
                    running: root.charging; loops: Animation.Infinite
                    NumberAnimation { from: 1.08; to: 0.92; duration: 1200; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.92; to: 1.08; duration: 1200; easing.type: Easing.InOutSine }
                }
            }

            // fin de charge : plus de balancement (retire, demande utilisateur)
            // badge et pulses cable continuent de pulser
        }
    }

}
