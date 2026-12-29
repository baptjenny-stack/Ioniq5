// TWEAKS_PAYLOAD_260128
// SPDX-License-Identifier: AGPL-3.0-only
// Collecteur singleton : survit au dechargement de la grille (navigation)
// et alimente la tuile ET la page (une seule source de verite).
pragma Singleton
import QtQuick 2.0

Item {
    id: root

    // ---- etat daemon battery (HTTP 127.0.0.1:8088) ----------------------
    property bool serviceOk: false
    property bool battValid: false
    property int battMinC: 0
    property bool chargeValid: false
    property real chargeKw: 0.0
    property bool socValid: false
    property real socPct: 0

    // ---- modele usine : charge AC (std) / DC (fast) ----------------------
    readonly property bool chgSts: typeof AppPHEVModel !== "undefined"
                                   && AppPHEVModel.batChgSts === true
    readonly property bool chgAC: chgSts && AppPHEVModel.stdChgSts === true
    readonly property bool chgDC: chgSts && AppPHEVModel.fastChgSts === true
                                  && AppPHEVModel.stdChgSts !== true
    readonly property bool charging: chgAC || chgDC
    readonly property string chgMode: chgDC ? "DC" : (chgAC ? "AC" : "")

    // capacite utile batterie (proprietaire) : 72.5 kWh
    readonly property real capacityKwh: {
        if (typeof AppPHEVModel === "undefined") return 72.5
        var c = AppPHEVModel.batCapacity
        if (typeof c !== "number" || c <= 0) return 72.5
        if (c > 1000) c = c / 1000.0
        return (c >= 60 && c <= 80) ? c : 72.5
    }

    // estimation AC : moyenne de session (energie SoC gagnee / temps ecoule)
    // robuste au pas de 0.5 % du SoC ; la session survit a la navigation
    property real estKw: -1
    property real sessStartSoc: -1
    // v46 : temps de session = horloge du daemon (CLOCK_MONOTONIC, re-ancree
    // apres coupure/reprise) — Date.now() est banni : les rebases d'horloge
    // (prouve le 25/12, +1 h a 17:45) faisaient afficher "1 h 04" fantome.
    // v46.1 : sessStartMs = ancre de repli UNIQUEMENT pour l'AC (pas de
    // session daemon : le recorder est DC-only, seuil 20 kW).
    property real sessRelS: -1
    property double sessStartMs: 0

    // v11 : energie accumulee de la session (integration de kwShown, dt reel)
    // + totaux figes de la derniere session (affiches apres la fin de charge)
    property real sessKwh: 0
    property double lastTickMs: 0
    property real lastSessKwh: -1
    property int lastSessMin: -1
    // taper DC 80->100 % (Ioniq 5 2022, net : segment typique 20-30 min)
    readonly property real taperMinDc80to100: 25

    // estimation instantanee AC : (cible - SoC) x capacite / temps restant
    // (dernier recours DC uniquement)
    readonly property real remKw: {
        if (typeof AppPHEVModel === "undefined") return -1
        if (!socValid) return -1
        var tgt = AppPHEVModel.batChgLvlNormal
        var rem = AppPHEVModel.stdChgRemTime
        if (typeof rem !== "number" || rem <= 0 || rem === 65535)
            rem = AppPHEVModel.portChgRemTime
        if (typeof tgt !== "number" || tgt <= 0 || tgt === 65535) return -1
        if (typeof rem !== "number" || rem <= 0 || rem === 65535) return -1
        var kwh = (tgt - socPct) / 100 * capacityKwh
        if (kwh <= 0) return -1
        var kw = kwh * 60 / rem
        return (kw > 0 && kw <= 250) ? kw : -1
    }

    readonly property real modelKw: {
        if (typeof AppPHEVModel === "undefined") return -1
        var v = AppPHEVModel.pwrInstantBattery
        if (typeof v !== "number") return -1
        return Math.abs(v) / 1000.0
    }

    // v42.2 : puissance CHAUFFE dediee (eclair preheat) — pwrInstantHeat =
    // total chauffe (rechauffeur HV de coolant), repli PTC clima. Avant :
    // pwrInstantBattery (traction + chauffe melangees) valait 0 pendant le
    // preheat — photo du 23/12 : 0,0 kW affiche, l'usine voyait 4,5->3,9 kW
    // (decouverte strings AppHomeScreen : famille pwrInstantHeat /
    // ClimatePTCP / ClimateAcn / DrivingKw / Battery, toutes en Q_PROPERTY).
    readonly property real heaterKw: {
        if (typeof AppPHEVModel === "undefined") return -1
        var h = AppPHEVModel.pwrInstantHeat
        if (typeof h !== "number") h = 0
        var p = AppPHEVModel.pwrInstantClimatePTCP
        if (typeof p !== "number") p = 0
        var v = Math.abs(h) > 0.05 ? Math.abs(h) : Math.abs(p)
        return v / 1000.0
    }

    // AC : puissance fixe de l'OBC sur borne domestique (2.7 kW) — affichee
    // des le premier tick : graphe immediat et stable (demande utilisateur)
    readonly property real acFixedKw: 2.7
    // estimation AC : puissance constante + SoC connu → temps restant exact
    // des le premier tick (72.5 kWh / 2.7 kW = 16.1 min par point de %)
    readonly property real acMinPerPct: capacityKwh * 60 / (acFixedKw * 100)

    // v46 : puissance brute CAN (renommee kwRaw) — le garde anti-menteur
    // (tenue 3 min des piques 140->0->140 kW, artefacts CAN prouves sur les
    // photos du 25/12 : la borne ne fait jamais ca) est applique au tick
    // ci-dessous, kwShown = valeur affichee.
    readonly property real kwRaw: {
        if (!charging) return 0
        if (chgDC) {
            if (modelKw > 0.05) return modelKw
            if (chargeValid && chargeKw > 0) return chargeKw
            return estKw > 0 ? estKw : 0
        }
        // AC : 2.7 kW fixes en permanence (plus d'estimation pente de session)
        return acFixedKw
    }
    property real kwShown: 0
    property real lastGoodKw: 0
    property double lastGoodMs: 0

    // ---- historiques ------------------------------------------------------
    // puissance / mode : collecte en charge uniquement, 600 pts a 4 s
    // = 40 min par session ; vides ~90 s apres la fin de charge (3 ticks de
    // veille : un micro-blip d'etat ne perd pas la session)
    // soc : collecte en permanence (4 s en charge, 30 s a l'arret), horodatee,
    // fenetre glissante de 2 h — survit aux sessions de charge
    // temperature : collectee en permanence (4 s en charge, 30 s a l'arret),
    // horodatee, fenetre glissante de 2 h — survit aux sessions de charge
    property int maxSamples: 600
    property var tempHist: []
    property var tempHistT: []                 // horodatages (ms) de tempHist
    property var kwHist: []
    property var chgModeHist: []
    // v42.2 : puissance traction hors charge — |kw| moteur (0x253 via
    // /status drive.kw, signe). v47 : echantillonnage DEPLACE ICI (avant :
    // le poll de la page, qui ne tourne que tuile ouverte — le graphe
    // restait vide tant que la page Batterie n'avait jamais ete affichee,
    // bug du 28/12). Le singleton vit depuis le boot : le Timer sonde
    // /status a 2 s pendant une session de route. Fenetre glissante 4 h /
    // 8000 pts (100 km de ville a 2 s ~ 6000 pts) ; abscisse du graphe =
    // km cumules de la session (drive.dist_km du daemon).
    property var drvKwHist: []
    property var drvKwHistT: []               // horodatages (ms) de drvKwHist
    property var drvKmAt: []                  // km cumules de session a l'echantillon
    readonly property int drvKwMaxPts: 8000
    readonly property int drvKwKeepMs: 14400000   // 4 h (100 km a 25 km/h)
    property real drvLastKwMs: 0
    // v47 : etat de la session de route (bloc drive du /status)
    property bool driveActive: false
    property double driveTrelS: -1            // t_rel_s daemon ; baisse = NOUVELLE session
    property double driveKmCum: 0             // dist_km de la session en cours
    property var socHist: []
    property var socHistT: []                  // horodatages (ms) de socHist
    property int tick: 0
    property int chgOffTicks: 0
    readonly property int tempKeepMs: 7200000  // 2 h de retention temperature
    readonly property int socKeepMs: 7200000   // 2 h de retention soc
    readonly property int socMaxPts: 2000      // garde-fou (> 1800 pts / 2 h a 4 s)

    function clearHist() {
        root.kwHist = []
        root.chgModeHist = []
    }

    function clearSoc() {
        root.socHist = []
        root.socHistT = []
    }

    function clearTemp() {
        root.tempHist = []
        root.tempHistT = []
    }

    // point temperature horodate + purge au-dela de 2 h
    function pushTemp() {
        if (!root.battValid) return
        var now = Date.now()
        root.tempHist.push(root.battMinC)
        root.tempHistT.push(now)
        while (root.tempHistT.length > 0
               && now - root.tempHistT[0] > root.tempKeepMs) {
            root.tempHist.shift()
            root.tempHistT.shift()
        }
    }

    // point soc horodate + purge au-dela de 2 h (collecte permanente v22)
    function pushSoc() {
        if (!root.socValid) return
        var now = Date.now()
        root.socHist.push(root.socPct)
        root.socHistT.push(now)
        while (root.socHistT.length > 0
               && now - root.socHistT[0] > root.socKeepMs) {
            root.socHist.shift()
            root.socHistT.shift()
        }
        while (root.socHist.length > root.socMaxPts) {
            root.socHist.shift()
            root.socHistT.shift()
        }
    }

    // v47 : echantillon traction — kw signe + km cumule de la session
    // (abscisse du graphe traction). Garde 1,9 s = 1 point par poll 2 s.
    function pushDrvSample(kw, km) {
        var now = Date.now()
        if (now - root.drvLastKwMs < 1900) return
        root.drvLastKwMs = now
        root.drvKwHist.push(kw)
        root.drvKwHistT.push(now)
        root.drvKmAt.push(km)
        while (root.drvKwHistT.length > 0
               && now - root.drvKwHistT[0] > root.drvKwKeepMs) {
            root.drvKwHist.shift()
            root.drvKwHistT.shift()
            root.drvKmAt.shift()
        }
        while (root.drvKwHist.length > root.drvKwMaxPts) {
            root.drvKwHist.shift()
            root.drvKwHistT.shift()
            root.drvKmAt.shift()
        }
    }

    // v42.2 : killLog() supprime avec le bouton Kill log (decision
    // proprietaire) — l'auto-clean 90 s et la croix du menu couvrent son role

    // pente recente du SoC, en minutes par point de % (dernieres ~15 min)
    // -1 si illisible (anneau court ou pente trop plate)
    function socSlopeMinPerPct() {
        var s = root.socHist
        var t = root.socHistT
        var n = s.length
        if (n < 10) return -1
        var now = t[n - 1]
        var i0 = n - 1
        while (i0 > 0 && now - t[i0 - 1] <= 900000) i0--   // ~15 min en arriere
        var dSoc = s[n - 1] - s[i0]
        var mins = (now - t[i0]) / 60000.0
        if (dSoc < 0.3 || mins <= 0) return -1
        return mins / dSoc
    }

    // v14 : en AC le decompte est temps-reel — duree initiale calculee au
    // debut de session ((cible - SOC debut) x acMinPerPct) moins le temps
    // ecoule depuis le debut de session (v46 : sessRelS du daemon).
    // Puissance constante ⇒ equivalent a un SOC lineaire, mais l'affichage
    // descend a chaque tick (2 s) sans attendre le pas de SOC. -1 = pas de
    // reference de session (repli formule SOC v13), -2 = atteint. DC : non
    // utilise.
    function estMinAcTime(targetPct) {
        if (root.sessStartSoc < 0 || root.sessRelS < 0) return -1
        var rem = (targetPct - root.sessStartSoc) * root.acMinPerPct
                  - root.sessRelS / 60.0
        return rem > 0 ? rem : -2
    }
    // heure de fin estimee (AC uniquement, cible 100 %) ; "" si indisponible
    function acFinTimeText() {
        if (!root.charging || !root.chgAC) return ""
        var rem = root.estMinTo100()
        if (rem <= 0) return ""
        var f = new Date(Date.now() + rem * 60000)
        return "fin \u2248 " + f.getHours() + " h "
               + (f.getMinutes() < 10 ? "0" : "") + f.getMinutes()
    }

    // minutes estimees jusqu'a targetPct ; -1 = indisponible, -2 = atteint
    function estMinTo(targetPct) {
        if (!root.charging || !root.socValid) return -1
        if (root.socPct >= targetPct) return -2
        // AC : decompte temps-reel depuis le debut de session (repli SOC v13)
        if (root.chgAC) {
            var ta = root.estMinAcTime(targetPct)
            return ta !== -1 ? ta : (targetPct - root.socPct) * root.acMinPerPct
        }
        var mpp = root.socSlopeMinPerPct()
        if (mpp < 0) {
            var kw = root.estKw > 0 ? root.estKw : (root.kwShown > 0 ? root.kwShown : -1)
            if (kw <= 0) return -1
            mpp = root.capacityKwh * 60 / (kw * 100)
        }
        return (targetPct - root.socPct) * mpp
    }

    // minutes estimees jusqu'a 100 % : en AC, exact (pas de taper) ; en DC,
    // au-dessus de 80 % pente reelle (le taper devient une mesure), en
    // dessous taper constant ajoute a l'estimation jusqu'a 80 %
    function estMinTo100() {
        if (!root.charging || !root.socValid) return -1
        // AC : decompte temps-reel depuis le debut de session (repli SOC v13)
        if (root.chgAC) {
            var tc = root.estMinAcTime(100)
            return tc !== -1 ? tc : (100 - root.socPct) * root.acMinPerPct
        }
        if (root.socPct >= 80) {
            var mpp = root.socSlopeMinPerPct()
            if (mpp < 0) return -1
            return (100 - root.socPct) * mpp
        }
        var t80 = root.estMinTo(80)
        if (t80 < 0) return -1
        if (root.chgDC) return t80 + root.taperMinDc80to100
        var mpp2 = root.socSlopeMinPerPct()
        if (mpp2 < 0) {
            var kw = root.estKw > 0 ? root.estKw : (root.kwShown > 0 ? root.kwShown : -1)
            if (kw <= 0) return -1
            mpp2 = root.capacityKwh * 60 / (kw * 100)
        }
        return (100 - root.socPct) * mpp2
    }

    // duree lisible : "27 min" sous l'heure, "1 h 05" au-dela ; "--" si n/a
    function fmtDur(min) {
        if (min < 0) return "--"
        if (min < 60) return Math.round(min) + " min"
        var h = Math.floor(min / 60)
        var m = Math.round(min % 60)
        return h + " h " + (m < 10 ? "0" : "") + m
    }

    function refresh() {
        var x = new XMLHttpRequest()
        x.open("GET", "http://127.0.0.1:8088/status", true)
        x.onreadystatechange = function() {
            if (x.readyState !== 4) return
            if (x.status !== 200) { root.serviceOk = false; return }
            try {
                var d = JSON.parse(x.responseText)
                root.serviceOk = d.ok === true
                root.battValid = d.batt_valid === true
                root.battMinC = (typeof d.batt_min_c === "number") ? d.batt_min_c : 0
                root.socValid = d.soc_valid === true
                root.socPct = (typeof d.soc_pct === "number") ? d.soc_pct : 0
                var st = d.stats
                root.chargeValid = (st && st.charge_kw_valid === true)
                root.chargeKw = (st && typeof st.charge_kw === "number") ? st.charge_kw : 0.0
                // v47 : session de route — detection, remise a zero a chaque
                // nouvelle session, echantillonnage kw+km. Le graphe traction
                // vit desormais ici, page Batterie ouverte ou non.
                var da = !!(d.drive && d.drive.active === true)
                var trel = (d.drive && typeof d.drive.t_rel_s === "number")
                           ? d.drive.t_rel_s : -1
                var dkm = (d.drive && typeof d.drive.dist_km === "number")
                          ? d.drive.dist_km : -1
                if (da && ((root.driveActive && root.driveTrelS >= 0
                            && trel < root.driveTrelS - 1)
                           || (root.driveKmCum > 0.5 && dkm >= 0
                               && dkm < root.driveKmCum - 0.5))) {
                    // nouvelle session : t_rel_s / dist_km re-ancres par le
                    // daemon — la fenetre du graphe repart de zero
                    root.drvKwHist = []
                    root.drvKwHistT = []
                    root.drvKmAt = []
                    root.driveKmCum = 0
                    root.drvLastKwMs = 0
                }
                root.driveTrelS = trel
                root.driveActive = da
                if (da && dkm >= 0) {
                    root.driveKmCum = dkm
                    // kw invalide = 0 (la traction est bien nulle a l'arret,
                    // regle maison) — un point 0 plutot qu'un trou dans l'axe km
                    if (typeof d.drive.kw === "number")
                        root.pushDrvSample(d.drive.kw_valid === true
                                           ? d.drive.kw : 0, dkm)
                }
                if (root.charging && root.socValid) {
                    if (root.sessStartSoc < 0) {
                        root.sessStartSoc = root.socPct
                        root.estKw = -1
                        root.sessKwh = 0
                        root.lastTickMs = Date.now()
                        root.lastSessKwh = -1
                        root.lastSessMin = -1
                    }
                    // v46 : temps et energie de session = daemon (monotone
                    // re-ancree, energie incluant les trous projetes). La
                    // tuile ne date plus rien elle-meme — SAUF en AC : le
                    // recorder daemon est DC-only (seuil 20 kW), donc
                    // ses_rel_s = -1 en AC. Repli v46.1 : chrono local de la
                    // tuile pour l'AC (comportement pre-v46, la maison).
                    if (typeof d.ses_rel_s === "number" && d.ses_rel_s >= 0) {
                        root.sessRelS = d.ses_rel_s
                        root.sessStartMs = 0
                    } else if (root.chgAC) {
                        if (root.sessStartMs <= 0) root.sessStartMs = Date.now()
                        root.sessRelS = (Date.now() - root.sessStartMs) / 1000.0
                    }
                    if (typeof d.ses_kwh === "number" && d.ses_kwh >= 0) {
                        root.sessKwh = d.ses_kwh
                    } else {
                        var dtH = root.sessRelS / 3600.0
                        var kw = ((root.socPct - root.sessStartSoc) / 100.0 * root.capacityKwh) / dtH
                        root.estKw = (dtH >= 0.033 && kw > 0 && kw <= 250) ? kw : -1
                    }
                    if (root.sessRelS > 120 && root.sessKwh > 0)
                        root.estKw = root.sessKwh / (root.sessRelS / 3600.0)
                }
                // (remise a zero de session en cas d'arret : geree par le Timer)
            } catch (e) { root.serviceOk = false }
        }
        x.send()
    }

    // collecte : rapide en charge ou en route (2 s), lente a l'arret (30 s)
    Timer {
        id: collectTimer
        interval: root.charging || root.driveActive ? 2000 : 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onIntervalChanged: { collectTimer.stop(); collectTimer.start() }   // basculement charge/arret
        onTriggered: {
            root.refresh()
            root.tick++
            // v46 : garde anti-menteur — en DC, un kW < 1.5 alors que la
            // session tourne = artefact CAN (piques 140 -> 0 -> 140 kW en
            // quelques secondes ; la borne ne fait jamais ca, photos du
            // 25/12) : la derniere valeur saine est tenue 3 min. Un vrai
            // zero (debranchement, fin de taper) s'affiche apres.
            if (root.chgDC) {
                if (root.kwRaw >= 1.5) {
                    root.lastGoodKw = root.kwRaw
                    root.lastGoodMs = Date.now()
                    root.kwShown = root.kwRaw
                } else if (root.lastGoodKw > 0
                           && Date.now() - root.lastGoodMs < 180000) {
                    root.kwShown = root.lastGoodKw
                } else {
                    root.kwShown = root.kwRaw
                }
            } else {
                root.kwShown = root.kwRaw
                if (!root.charging) root.lastGoodKw = 0
            }
            if (root.charging) {
                root.chgOffTicks = 0
                // energie de session : integration de kwShown sur dt reel
                var nowMs = Date.now()
                if (root.lastTickMs > 0) {
                    var dtH = (nowMs - root.lastTickMs) / 3600000.0
                    if (dtH > 0 && dtH <= 0.01) root.sessKwh += root.kwShown * dtH
                }
                root.lastTickMs = nowMs
                if (root.tick % 2 === 1) {              // historique : 1 point / 4 s
                    root.pushTemp()                     // temperature : horodatee, 2 h
                    root.pushSoc()                      // soc : horodate, 2 h, permanent
                    root.kwHist.push(root.kwShown)
                    root.chgModeHist.push(root.chgMode)
                    if (root.kwHist.length > root.maxSamples) {
                        root.kwHist.shift()
                        root.chgModeHist.shift()
                    }
                }
            } else {
                root.pushTemp()                         // temperature : collecte permanente
                root.pushSoc()                          // soc : collecte permanente (v22)
                root.chgOffTicks++
                if (root.chgOffTicks === 3) {           // fin de session confirmee
                    root.lastSessKwh = root.sessKwh     // totaux figes pour la box
                    root.lastSessMin = root.sessRelS >= 0
                            ? Math.round(root.sessRelS / 60.0) : -1
                    root.clearHist()
                    root.sessStartSoc = -1
                    root.sessRelS = -1
                    root.sessStartMs = 0
                    root.estKw = -1
                    root.lastTickMs = 0
                }
            }
        }
    }

    // v47 : demarrage de route — premier poll immediat (sinon le Timer
    // repartait sur un cycle 2 s complet). La detection elle-meme peut
    // garder un retard d'un cycle arret (30 s max, connu et assume).
    onDriveActiveChanged: if (driveActive) refresh()

    Component.onCompleted: refresh()
}
