// WIFI_PAYLOAD_260128
// SPDX-FileCopyrightText: 2026 The SCOURGE Project contributors
// SPDX-License-Identifier: AGPL-3.0-only
// v2 design natif large (20261220) : cartes claires sur le fond theme natif,
// contenu elargi (root.width - 80), accent cyan, onglets texte + soulignement,
// mode nuit (pageNight = dayLightSuffix !== "#GUI_DAY", cartes #B4B4B4
// anti-eblouissement, meme mecanique que BatteriePage v18/v30).
// FOND LOGIQUE INCHANGE : daemon HTTP 127.0.0.1:8090, endpoints, timers,
// scan/join/clavier, ping, logs, dump, gestion Home/Back.
import QtQuick 2.0
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Item {
    id: root
    width: AppHomeModel.isWideScr ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT - ConstantModel.MENU_BAR_Y

    signal goHome()

    // ---- foreground / home-key handling --------------------------------
    property bool requested: false
    property bool atOtherApp: typeof AppHomeModel !== "undefined"
                               ? AppHomeModel.isAtOtherApp : false
    property int homeSeq: 0
    property string homeSource: "none"
    property int lastAppKey: -1
    property bool homeMonitor: false

    // Fix tuiles mortes au 1er clic apres boot : isAtOtherApp peut rester true
    // jusqu'au premier cycle app->home, ce qui bloquait l'affichage malgre
    // requested=true. Les Connections ci-dessous ferment la page des qu'on
    // quitte l'ecran home, le binding n'est plus necessaire ici.
    visible: requested
    focus: visible
    /* Stock rule: never fight a system popup for input (styleguide §4.6). */
    enabled: !(typeof AppHomeModel !== "undefined"
               && AppHomeModel.sysPopupShowing)

    function open() {
        requested = true
        refresh()
        refreshTbt()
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
        onRequestHomeByPPChanged: if (AppHomeModel.requestHomeByPP) root.close()
    }
    onHomeSeqChanged: if (homeSeq > 0) close()

    // ---- daemon state (wifi_daemon, HTTP 127.0.0.1:8090) ---------------
    property bool serviceOk: false
    property string mode: "off"          // client | carplay | off
    property bool applying: false
    property bool wlanOn: false
    property bool driver: false
    property string ip: ""
    property string ssid: ""
    property int wlanSignal: 0
    property bool sshActive: false
    property bool sshEnabled: false
    property int sshPort: 2222
    property bool sshPortFallback: false
    property bool debugConsole: false
    property string clientSsid: ""
    property string clientBssid: ""
    property string clientFreq: ""
    property bool apActive: false
    property string apSsid: ""
    property int apClients: 0
    property string aaFlash: ""
    // Édition config AP (onglet WiFi, colonne droite) : "ssid" | "psk" | ""
    property string apEdit: ""
    // État du changement AP (appliqué via ap-config 127.0.0.1:8093)
    property string apFlash: ""
    property string rbFlash: ""
    property bool rbConfirm: false
    // Cluster TBT (v8) : trial NDG AA -> cluster, pilote via aa_btn_daemon /tbt
    property bool tbtOn: false
    property bool tbtConfirm: false
    property string tbtFlash: ""
    property string carplaySsid: ""
    property string carplayPsk: ""
    property int carplayBand: 2
    property int carplayChannel: 36
    readonly property bool ap5g: carplayBand !== 1
    readonly property int apFreq: ap5g ? 5000 + carplayChannel * 5
                                      : 2407 + carplayChannel * 5
    property string daemonMessage: ""
    property string daemonVer: ""

    // ---- tabs ----------------------------------------------------------
    property int currentTab: 0     // 0 WiFi | 1 Reseaux | 2 Ping | 3 SSH | 4 Log

    // ---- scan / join ---------------------------------------------------
    property bool scanning: false
    property string scanError: ""
    property bool joinDialog: false
    property string joinSsid: ""
    property string joinSecurity: "WPA2"
    property string joinIp: ""
    property string joinGw: ""
    property bool kbShift: false
    property bool kbSym: false

    // ---- ping ----------------------------------------------------------
    readonly property var pingTargets: ["192.168.1.254", "192.168.1.49",
                                        "192.168.1.228", "1.1.1.1"]
    property var pingStates: ({})
    property var pingQueue: []
    property bool pingBusy: false
    property string pingResult: "Aucun test. Appuie sur Ping all ou sur une cible."

    // ---- logs ----------------------------------------------------------
    property string consoleSource: "daemon"   // daemon | wpa | ssh
    property string dumpState: "idle"
    property string dumpMessage: ""
    property string dumpDir: ""
    readonly property bool dumpBusy: dumpState === "saving"

    // ---- palette design natif (jour / nuit) ----------------------------
    readonly property bool pageNight: typeof AppHomeModel !== "undefined"
                                      && AppHomeModel.dayLightSuffix !== undefined
                                      && AppHomeModel.dayLightSuffix !== "#GUI_DAY"
    readonly property color cTitle:    pageNight ? "#E6E6E6" : "#333C44"
    readonly property color cSubTitle: pageNight ? "#A6ADB4" : "#6F7880"
    readonly property color cTabOff:   pageNight ? "#828990" : "#5A6169"
    readonly property color cAccent:   "#00A9CE"
    readonly property color cInk:      pageNight ? "#282E34" : "#333C44"
    readonly property color cSub:      pageNight ? "#50575E" : "#6F7880"
    readonly property color cLabel:    pageNight ? "#5A6169" : "#8A9199"
    readonly property color cWarn:     pageNight ? "#7A4A12" : "#DE8F2E"
    readonly property color cErr:      pageNight ? "#A03430" : "#C4443C"
    readonly property color cCard:      pageNight ? "#B4B4B4" : "#CCFFFFFF"
    readonly property color cCardBorder: pageNight ? "#8C9196" : "#DCDCDC"
    readonly property color cSep:       pageNight ? "#969BA0" : "#E7EAEE"
    readonly property color cChipBg:    pageNight ? "#C4C8CB" : "#EEF1F4"
    readonly property color cChipBorder: pageNight ? "#969BA0" : "#D5DAE0"
    readonly property color cChipSel:   pageNight ? "#9FD8E6" : "#D9F2F8"
    readonly property color cTrack:     pageNight ? "#969BA0" : "#E4E7EA"
    readonly property color cPillBorder: pageNight ? "#8C9196" : "#C9CDD2"
    readonly property color cKeyBg:     pageNight ? "#C4C8CB" : "#F7F9FA"
    readonly property color cKeyPress:  pageNight ? "#A6A6A6" : "#E2E6EA"
    readonly property color cRowPress:  pageNight ? "#A6A6A6" : "#F0F2F5"
    readonly property color cFieldBg:   pageNight ? "#C4C8CB" : "#F2F4F6"
    readonly property color cResultBg:  pageNight ? "#A6A6A6" : "#CCFAFBFC"
    readonly property color cConsoleBg: "#17191D"
    readonly property color cConsoleBorder: "#2A2D33"
    readonly property color cConsoleText: "#9FD6A4"

    // ---- helpers -------------------------------------------------------
    readonly property string modeText: mode === "client" ? "Client"
                                     : mode === "carplay"
                                       ? (ap5g ? "AP 5 GHz" : "AP 2.4 GHz")
                                     : "Off"
    readonly property string sshCommand: "ssh car@" + (ip !== "" ? ip : "<car-ip>")
                                         + " -p " + sshPort
    readonly property bool band5g: clientFreq.length > 0 && clientFreq.charAt(0) === "5"

    function signalPct(dbm) {
        if (dbm >= -50) return 100
        if (dbm <= -100) return 0
        return Math.round(2 * (dbm + 100))
    }

    function signalWord(dbm) {
        if (dbm >= -55) return "Excellent"
        if (dbm >= -67) return "Bon"
        if (dbm >= -75) return "Moyen"
        return "Faible"
    }

    function signalCol(dbm) {
        if (dbm >= -67) return root.cAccent
        if (dbm >= -79) return root.cWarn
        return root.cErr
    }

    function applyStatus(d) {
        mode = d.mode || "off"
        applying = d.applying === true
        wlanOn = d.wlan_on === true
        driver = d.driver === true
        ip = d.ip || ""
        ssid = d.ssid || ""
        wlanSignal = (typeof d.signal === "number") ? d.signal : 0
        sshActive = d.ssh_active === true
        sshEnabled = d.ssh_enabled === true
        sshPort = (typeof d.ssh_port === "number") ? d.ssh_port : 2222
        sshPortFallback = d.ssh_port_fallback === true
        debugConsole = d.debug_console === true
        clientSsid = d.client_ssid || ""
        clientBssid = d.client_bssid || ""
        clientFreq = d.client_freq || ""
        apActive = d.ap_active === true
        apSsid = d.ap_ssid || ""
        apClients = (typeof d.ap_clients === "number") ? d.ap_clients : 0
        carplaySsid = d.carplay_ssid || ""
        carplayPsk = d.carplay_psk || ""
        carplayBand = (typeof d.carplay_band === "number") ? d.carplay_band : 2
        carplayChannel = (typeof d.carplay_channel === "number")
                         ? d.carplay_channel : 36
        daemonMessage = d.message || ""
        daemonVer = d.version || ""
        dumpState = d.dump_state || "idle"
        dumpMessage = d.dump_message || ""
        dumpDir = d.dump_dir || ""
    }

    // ---- daemon I/O ----------------------------------------------------
    function refreshFromFile() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200 || xhr.status === 0) {
                    try {
                        applyStatus(JSON.parse(xhr.responseText))
                        serviceOk = true
                    } catch (e) {
                        serviceOk = false
                    }
                } else {
                    serviceOk = false
                }
            }
        }
        xhr.open("GET", "file:///rw_data/wifi/status.json")
        xhr.send()
    }

    function refresh() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        applyStatus(JSON.parse(xhr.responseText))
                        serviceOk = true
                        return
                    } catch (e) {
                        // fall through to the file mirror
                    }
                }
                refreshFromFile()
            }
        }
        xhr.open("GET", "http://127.0.0.1:8090/status")
        xhr.send()
    }

    // Fast-path Home/Star poll: the daemon writes home.json on every
    // steering-wheel Home/Star press (session bus).  A new seq closes the
    // overlay without waiting for the full status cycle.
    function refreshHome() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200 && xhr.status !== 0) return
            try {
                var d = JSON.parse(xhr.responseText)
                var seq = (typeof d.seq === "number") ? d.seq : 0
                if (seq > 0 && seq !== root.homeSeq)
                    root.homeSeq = seq
            } catch (e) {}
        }
        xhr.open("GET", "file:///rw_data/wifi/home.json")
        xhr.send()
    }

    function refreshConsole() {
        if (root.currentTab !== 4) return
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                var t = d.log || ""
                var lines = t.split("\n")
                var start = Math.max(0, lines.length - 60)
                consoleModel.clear()
                for (var i = start; i < lines.length; i++) {
                    if (lines[i].length > 0)
                        consoleModel.append({ line: lines[i] })
                }
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8090/logs?source=" + consoleSource)
        xhr.send()
    }

    function post(path) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) refresh()
        }
        xhr.open("POST", "http://127.0.0.1:8090" + path)
        xhr.send()
    }

    // Forcer AA : pont local aa_btn_daemon (127.0.0.1:8092) -> aa-on.sh
    function postAa() {
        aaFlash = "AA\u2026"
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "AA : erreur pont"
            if (xhr.status === 200 || xhr.status === 202) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    msg = d.already ? "AA d\u00e9j\u00e0 actif" : "AA : lancement\u2026"
                } catch (e) { msg = "AA : erreur pont" }
            }
            aaFlash = msg
            aaFlashTimer.restart()
        }
        xhr.open("POST", "http://127.0.0.1:8092/aa")
        xhr.send()
    }

    // Rollback SBRIGATI : restaure le boot stock via aa_btn_daemon (127.0.0.1:8092)
    // -> /rw_data/fastboot-backup/rollback.sh puis reboot par le demon.
    function postRollback() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "Rollback : erreur pont"
            if (xhr.status === 200 || xhr.status === 202) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    msg = d.already ? "Rollback d\u00e9j\u00e0 lanc\u00e9"
                                    : "Rollback lanc\u00e9 \u00b7 reboot\u2026"
                } catch (e) { msg = "Rollback : erreur pont" }
            }
            rbFlash = msg
            rbFlashTimer.restart()
        }
        xhr.open("POST", "http://127.0.0.1:8092/rollback")
        xhr.send()
    }

    // Cluster TBT : trial NDG AA -> cluster via aa_btn_daemon (127.0.0.1:8092)
    // GET /tbt = etat (JSON du module tbt-btn.sh), POST /tbt/start | /tbt/stop.
    function refreshTbt() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                root.tbtOn = d.on === true
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8092/tbt")
        xhr.send()
    }
    function postTbt(act) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "Cluster TBT : erreur pont"
            if (xhr.status === 200 || xhr.status === 202) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    if (d.already) msg = "Cluster TBT : d\u00e9j\u00e0 en cours"
                    else if (act === "start") msg = "TBT en cours"
                    else msg = "TBT arr\u00eat\u00e9"
                } catch (e) { msg = "Cluster TBT : erreur pont" }
            }
            root.tbtFlash = msg
            tbtFlashTimer.restart()
            refreshTbt()
        }
        xhr.open("POST", "http://127.0.0.1:8092/tbt/" + act)
        xhr.send()
    }

    // ---- scan ----------------------------------------------------------
    function scan() {
        if (scanning || mode === "carplay") return
        scanning = true
        scanError = ""
        scanModel.clear()
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            scanning = false
            var d = null
            try { d = JSON.parse(xhr.responseText) } catch (e) {
                scanError = "R\u00e9ponse invalide du daemon"
                return
            }
            if (d.ok !== true) {
                scanError = d.error || "\u00c9chec du scan"
                return
            }
            var list = d.networks || []
            list.sort(function(a, b) {
                return (b.signal || -100) - (a.signal || -100)
            })
            for (var i = 0; i < list.length; i++) {
                var n = list[i]
                scanModel.append({
                    ssid: n.ssid || "",
                    bssid: n.bssid || "",
                    freq: n.freq || "",
                    signal: (typeof n.signal === "number") ? n.signal : -100,
                    security: n.security || "Open"
                })
            }
            if (scanModel.count === 0) scanError = "Aucun r\u00e9seau trouv\u00e9"
        }
        xhr.open("GET", "http://127.0.0.1:8090/scan")
        xhr.send()
    }

    function openJoin(ssidName, security) {
        apEdit = ""
        joinSsid = ssidName
        joinSecurity = security
        joinDialog = true
        kbShift = false
        kbSym = false
        pskField.text = ""
        if (ssidName === "IOT" || ssidName === "IONIQ5-5G") {
            joinIp = "192.168.1.228"
            joinGw = "192.168.1.254"
        } else {
            joinIp = "192.168.1.228"
            joinGw = "192.168.1.254"
        }
        joinNote.text = "IP " + joinIp + "  \u00b7  gw " + joinGw
        joinNote.color = "#8A9199"
        pskField.forceActiveFocus()
    }

    // Édition de la config AP : même boîte + clavier que la connexion,
    // cible différente (POST 127.0.0.1:8093/ap/config).
    function openApEdit(field) {
        apEdit = field
        joinDialog = true
        kbShift = false
        kbSym = false
        pskField.text = field === "ssid"
                        ? (root.carplaySsid !== "" ? root.carplaySsid : root.apSsid)
                        : root.carplayPsk
        joinNote.text = field === "ssid"
                        ? "1 \u00e0 32 caract\u00e8res. L'AP red\u00e9marre (~10 s)."
                        : "8 \u00e0 63 caract\u00e8res (WPA2). L'AP red\u00e9marre (~10 s)."
        joinNote.color = "#8A9199"
        pskField.forceActiveFocus()
    }

    // Applique le SSID ou le PSK de l'AP via l'endpoint 8093 (stop ->
    // sed config.conf -> start du daemon wifi, puis relance de l'AP).
    function apConfigApply() {
        var field = root.apEdit
        var v = pskField.text
        if (field === "ssid") {
            if (v.length < 1 || v.length > 32) {
                joinNote.text = "SSID : 1 \u00e0 32 caract\u00e8res."
                joinNote.color = "#C4443C"
                return
            }
        } else {
            if (v.length < 8 || v.length > 63) {
                joinNote.text = "PSK : 8 \u00e0 63 caract\u00e8res."
                joinNote.color = "#C4443C"
                return
            }
        }
        joinDialog = false
        root.apEdit = ""
        root.apFlash = "AP : changement en cours (~10 s) \u2026"
        apFlashTimer.restart()
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            root.apFlash = xhr.status === 200
                           ? (field === "ssid" ? "AP : SSID appliqu\u00e9"
                                               : "AP : PSK appliqu\u00e9")
                           : "AP : \u00e9chec du changement"
            apFlashTimer.restart()
            refresh()
        }
        xhr.open("POST", "http://127.0.0.1:8093/ap/config?"
                 + (field === "ssid" ? "ssid=" : "psk=") + encodeURIComponent(v))
        xhr.send()
    }

    function setJoinPreset(ip, gw) {
        joinIp = ip
        joinGw = gw
        joinNote.text = ip === "" ? "Garder l'IP actuelle"
                                  : "IP " + ip + "  \u00b7  gw " + gw
        joinNote.color = "#8A9199"
    }

    function joinNetwork() {
        if (root.apEdit !== "") { apConfigApply(); return }
        var p = pskField.text
        if (joinSecurity !== "Open" && p.length > 0 && p.length < 8) {
            joinNote.text = "Le mot de passe WPA2 doit faire 8 \u00e0 63 caract\u00e8res."
            joinNote.color = "#C4443C"
            return
        }
        var url = "http://127.0.0.1:8090/client/join?ssid=" + encodeURIComponent(joinSsid)
        if (p.length > 0) url += "&psk=" + encodeURIComponent(p)
        if (root.joinIp !== "") {
            url += "&ip=" + encodeURIComponent(root.joinIp)
                 + "&gw=" + encodeURIComponent(root.joinGw)
                 + "&mask=255.255.255.0"
        }
        joinDialog = false
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) refresh()
        }
        xhr.open("POST", url)
        xhr.send()
    }

    function kbKey(k) {
        if (k === "SHIFT") { kbShift = !kbShift; return }
        if (k === "SYM") { kbSym = !kbSym; return }
        if (k === "abc") { kbSym = false; return }
        if (k === "SPACE") { pskField.text += " "; return }
        if (k === "BKSP") {
            pskField.text = pskField.text.substring(0, pskField.text.length - 1)
            return
        }
        var ch = k
        if (!kbSym && kbShift) ch = k.toUpperCase()
        pskField.text += ch
    }

    // ---- ping ----------------------------------------------------------
    function pingStateText(host) {
        var s = root.pingStates[host]
        return s ? s.text : "non test\u00e9"
    }

    function pingStateOk(host) {
        var s = root.pingStates[host]
        return s ? s.reachable === true : false
    }

    function pingHost(host) {
        if (root.pingBusy) return
        root.pingBusy = true
        root.pingResult = "Ping vers " + host + "\u2026"
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var reach = false
            var summ = "sans r\u00e9ponse"
            var out = ""
            try {
                var d = JSON.parse(xhr.responseText)
                reach = d.reachable === true
                summ = d.summary || (reach ? "ok" : "sans r\u00e9ponse")
                out = d.out || ""
            } catch (e) {
                summ = "erreur du daemon"
            }
            var st = root.pingStates
            st[host] = { reachable: reach, text: summ }
            root.pingStates = st
            root.pingResult = host + ": " + summ + (out !== "" ? "\n" + out : "")
            root.pingBusy = false
            if (root.pingQueue.length > 0) {
                var next = root.pingQueue.shift()
                root.pingHost(next)
            }
        }
        xhr.open("GET", "http://127.0.0.1:8090/ping?host=" + encodeURIComponent(host))
        xhr.send()
    }

    function pingAll() {
        if (root.pingBusy) return
        root.pingStates = ({})
        root.pingQueue = ["192.168.1.254", "192.168.1.49", "1.1.1.1"]
        root.pingHost("google.pt")
    }

    function scanModelEmpty() {
        return scanModel.count === 0
    }

    // ---- polling timers ------------------------------------------------
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        interval: 500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshHome()
    }

    Timer {
        interval: 1500
        running: root.visible && root.currentTab === 4
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshConsole()
    }

    Timer {
        id: aaFlashTimer
        interval: 3000
        onTriggered: root.aaFlash = ""
    }

    Timer {
        id: rbFlashTimer
        interval: 6000
        onTriggered: root.rbFlash = ""
    }

    Timer {
        id: rbConfirmTimer
        interval: 3000
        onTriggered: root.rbConfirm = false
    }

    Timer {
        id: tbtFlashTimer
        interval: 6000
        onTriggered: root.tbtFlash = ""
    }

    Timer {
        id: tbtConfirmTimer
        interval: 3000
        onTriggered: root.tbtConfirm = false
    }

    Timer {
        id: apFlashTimer
        interval: 8000
        onTriggered: root.apFlash = ""
    }

    // Etat TBT : relu en continu quand la tuile est ouverte, pour que la
    // pastille suive les changements faits hors de la tuile (armement auto
    // au boot, stop/start async du daemon qui repond avant la fin reelle).
    Timer {
        interval: 2000
        running: root.visible
        repeat: true
        onTriggered: root.refreshTbt()
    }

    // ---- background: the stock themed home background (styleguide §3) ----
    Q_ThemeImage {
        anchors.fill: parent
        themeSource: AppHomeModel.isWideScr
                      ? defineModel.home_main_bg_01 : defineModel.home_main_bg_02
    }

    // Fond filaire IONIQ5 — meme image que la tuile batterie (etire plein
    // cadre, dessine apres le fond theme et avant le bouclier d'entree ;
    // masque la nuit, aspect BatteriePage v19)
    Image {
        anchors.fill: parent
        fillMode: Image.Stretch
        visible: !root.pageNight
        source: "../component/battmon/ioniq5_wire_bg.png"
    }

    // Full-screen input shield: accept every press/release/wheel so no
    // event reaches the home grid or another app's surface underneath.
    MouseArea {
        id: shield
        anchors.fill: parent
        z: 1
        preventStealing: true
        acceptedButtons: Qt.AllButtons
        onPressed: mouse.accepted = true
        onReleased: mouse.accepted = true
        onClicked: mouse.accepted = true
        onWheel: wheel.accepted = true
    }

    Item {
        id: content
        z: 2
        x: 40
        width: parent.width - 80
        height: parent.height

        Image {
            id: headerIcon
            anchors.right: parent.right
            y: 8
            width: 56
            height: 56
            smooth: true
            source: root.pageNight
                    ? "file:///app/share/AppHomeScreen/wifi/wifi_icon_d.png"
                    : "file:///app/share/AppHomeScreen/wifi/wifi_icon_n.png"
        }

        QText {
            id: title
            anchors.right: headerIcon.left
            anchors.rightMargin: 18
            y: 2
            text: "WiFi"
            font.pixelSize: ConstantModel.FONT_SIZE_42
            textBold: true
            color: root.cTitle
        }

        QText {
            id: subtitle
            anchors.right: headerIcon.left
            anchors.rightMargin: 20
            y: 56
            text: {
                var svc = root.serviceOk ? "ok" : "sans service"
                return (root.wlanOn ? "WiFi activ\u00e9" : "WiFi d\u00e9sactiv\u00e9")
                       + "   \u00b7   " + root.modeText
                       + "   \u00b7   " + svc
            }
            font.pixelSize: ConstantModel.FONT_SIZE_21
            color: root.cSubTitle
        }

        WifiButton {
            id: closeButton
            anchors.left: parent.left
            y: 22
            width: 130
            height: 46
            label: "\u00d7  Quitter"
            night: root.pageNight
            onClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                root.close()
            }
        }

        WifiButton {
            id: rollbackButton
            anchors.left: saveLogsButton.right
            anchors.leftMargin: 10
            y: 22
            width: 210
            height: 46
            label: root.rbFlash !== "" ? root.rbFlash
                     : (root.rbConfirm ? "Confirmer ?" : "Rollback Sbrigati")
            night: root.pageNight
            onClicked: {
                if (root.rbConfirm) {
                    root.rbConfirm = false
                    root.postRollback()
                } else {
                    root.rbConfirm = true
                    rbConfirmTimer.restart()
                }
            }
        }

        WifiButton {
            id: tbtButton
            anchors.left: rollbackButton.right
            anchors.leftMargin: 10
            y: 22
            width: 170
            height: 46
            label: root.tbtFlash !== ""
                     ? root.tbtFlash
                     : (root.tbtOn ? "TBT ON"
                                   : (root.tbtConfirm ? "Confirmer ?" : "TBT OFF"))
            night: root.pageNight
            onClicked: {
                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                if (root.tbtOn) {
                    root.postTbt("stop")
                } else if (root.tbtConfirm) {
                    root.tbtConfirm = false
                    root.postTbt("start")
                } else {
                    root.tbtConfirm = true
                    tbtConfirmTimer.restart()
                }
            }
        }

        // Pastille TBT : vert clignotant lent = TBT actif, rouge fixe = TBT OFF.
        Rectangle {
            id: tbtDot
            anchors.left: tbtButton.left
            anchors.leftMargin: 12
            anchors.verticalCenter: tbtButton.verticalCenter
            width: 12
            height: 12
            radius: 6
            z: 2
            color: root.tbtOn ? "#2E7D32" : "#C62828"
            border.color: "#FFFFFF"
            border.width: 1
            SequentialAnimation on opacity {
                running: root.tbtOn
                loops: Animation.Infinite
                NumberAnimation { to: 0.15; duration: 900 }
                NumberAnimation { to: 1.0; duration: 900 }
            }
        }

        WifiButton {
            id: saveLogsButton
            anchors.left: closeButton.right
            anchors.leftMargin: 10
            y: 22
            width: 200
            height: 46
            label: root.dumpBusy ? "Enregistrement\u2026" : "Enregistrer les logs"
            night: root.pageNight
            buttonEnabled: root.serviceOk && !root.dumpBusy
            onClicked: root.post("/logs/dump")
        }

        // ---- tab row: texte + soulignement cyan --------------------------
        Row {
            id: tabRow
            x: 0
            y: 100
            spacing: 0

            Repeater {
                model: ["WiFi", "R\u00e9seaux", "Ping", "SSH", "Log"]
                delegate: Item {
                    width: 220
                    height: 46
                    scale: tabMouse.pressed ? 0.95 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                    }

                    QText {
                        id: tabText
                        anchors.centerIn: parent
                        text: modelData
                        font.pixelSize: ConstantModel.FONT_SIZE_21
                        textBold: root.currentTab === index
                        color: root.currentTab === index ? root.cAccent : root.cTabOff
                    }

                    Rectangle {
                        visible: root.currentTab === index
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 38
                        width: tabText.width + 20
                        height: 5
                        radius: 2
                        color: root.cAccent
                    }

                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        onClicked: {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            root.currentTab = index
                            if (index === 1 && root.wlanOn && !root.scanning
                                && root.scanModelEmpty())
                                root.scan()
                            if (index === 4) root.refreshConsole()
                            if (index === 2 && Object.keys(root.pingStates).length === 0
                                && !root.pingBusy)
                                root.pingAll()
                        }
                    }
                }
            }
        }

        // =================================================================
        // Onglet WiFi : statut, connexion, access point
        // =================================================================
        Item {
            visible: root.currentTab === 0
            width: parent.width
            height: parent.height

            Rectangle {
                x: 0
                y: 166
                width: parent.width
                height: 140
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText { x: 32; y: 14; text: "WiFi"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 32; y: 38
                        text: root.wlanOn ? "On" : "Off"
                        font.pixelSize: 34
                        textBold: true
                        color: root.wlanOn ? root.cAccent : root.cInk }
                WifiSwitch {
                    x: 32
                    y: 88
                    checked: root.wlanOn
                    switchEnabled: root.serviceOk && !root.applying
                    onToggled: root.post("/wlan?on=" + (root.wlanOn ? "0" : "1"))
                }

                Rectangle { x: 300; y: 16; width: 1; height: 108; color: root.cSep }

                QText { x: 332; y: 14; text: "R\u00e9seau"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 332; y: 38; width: 400
                        text: root.clientSsid !== "" ? root.clientSsid
                              : (root.ssid !== "" ? root.ssid : "--")
                        font.pixelSize: 28
                        textBold: true
                        elide: Text.ElideRight
                        color: root.cInk }
                Row {
                    x: 332
                    y: 88
                    spacing: 8
                    QText { text: root.ip !== "" ? root.ip : "sans IP"
                            font.pixelSize: ConstantModel.FONT_SIZE_18
                            color: root.ip !== "" ? root.cAccent : root.cLabel }
                    QText { text: root.clientFreq !== ""
                                 ? "\u00b7   " + root.clientFreq : ""
                            font.pixelSize: ConstantModel.FONT_SIZE_18
                            color: root.cLabel }
                }

                Rectangle { x: 760; y: 16; width: 1; height: 108; color: root.cSep }

                QText { x: 792; y: 14; text: "Signal"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 792; y: 38; width: 300
                        text: (root.mode === "client" && root.wlanOn && root.driver)
                              ? root.signalWord(root.wlanSignal) : "--"
                        font.pixelSize: ConstantModel.FONT_SIZE_30
                        textBold: true
                        elide: Text.ElideRight
                        color: (root.mode === "client" && root.wlanOn && root.driver)
                               ? root.signalCol(root.wlanSignal) : root.cInk }
                QText { x: 792; y: 86
                        text: (root.mode === "client" && root.wlanOn && root.driver)
                              ? root.wlanSignal + " dBm" : "--"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                Rectangle {
                    x: 792
                    y: 118
                    width: 200
                    height: 6
                    radius: 3
                    color: root.cTrack
                    Rectangle {
                        width: (root.mode === "client" && root.wlanOn && root.driver)
                               ? parent.width * root.signalPct(root.wlanSignal) / 100 : 0
                        height: parent.height
                        radius: 3
                        color: root.signalCol(root.wlanSignal)
                    }
                }

                Rectangle { x: 1180; y: 16; width: 1; height: 108; color: root.cSep }

                QText { x: 1212; y: 14; text: "SSH"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 1212; y: 38
                        text: root.sshActive ? "On" : "Off"
                        font.pixelSize: 34
                        textBold: true
                        color: root.sshActive ? root.cAccent : root.cInk }
                QText { x: 1212; y: 88; width: parent.width - 1212 - 32
                        text: root.sshActive ? root.sshCommand : "inactif"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        elide: Text.ElideRight
                        color: root.cLabel }
            }

            Rectangle {
                x: 0
                y: 320
                width: (parent.width - 16) / 2
                height: 294
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText {
                    x: 32
                    y: 10
                    width: parent.width - 64
                    text: root.apActive
                          ? "AP " + (root.ap5g ? "5 GHz" : "2.4 GHz") + "  \u00b7  "
                            + (root.apSsid !== "" ? root.apSsid : root.carplaySsid)
                          : (root.mode === "client"
                             ? "Client  \u00b7  " + (root.clientSsid !== "" ? root.clientSsid : root.ssid)
                             : (root.wlanOn ? "Connexion\u2026" : "WiFi d\u00e9sactiv\u00e9"))
                    font.pixelSize: ConstantModel.FONT_SIZE_21
                    textBold: true
                    elide: Text.ElideRight
                    color: (root.apActive || (root.mode === "client" && root.ip !== ""))
                           ? root.cAccent : root.cInk
                }
                QText {
                    x: 32
                    y: 38
                    width: parent.width - 64
                    text: root.applying
                          ? root.daemonMessage
                          : (root.apActive
                             ? "IP 10.10.0.1  \u00b7  " + root.apClients + " cliente(s)"
                             : (root.mode === "client" && root.ip !== ""
                                ? "IP " + root.ip
                                  + (root.clientFreq !== "" ? "  \u00b7  " + root.clientFreq : "")
                                  + "  \u00b7  signal " + root.wlanSignal + " dBm"
                                : (root.daemonMessage !== "" ? root.daemonMessage : "Non connect\u00e9")))
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    elide: Text.ElideRight
                    color: root.applying ? root.cWarn : root.cSub
                }
                Rectangle {
                    x: 32; y: 64; width: 290; height: 30; radius: 8
                    color: root.cChipBg
                    border.color: root.cChipBorder
                    border.width: 1
                    scale: chip24Mouse.pressed ? 0.95 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                    }
                    QText {
                        x: 12; y: 7; width: 266
                        text: "2.4 GHz  \u00b7  HUAWEI_B628_E6BB"
                        font.pixelSize: 15
                        color: root.cInk
                    }
                    MouseArea {
                        id: chip24Mouse
                        anchors.fill: parent
                        onClicked: {
                            root.openJoin("HUAWEI_B628_E6BB", "WPA2")
                            root.setJoinPreset("192.168.1.228", "192.168.1.254")
                        }
                    }
                }
                Rectangle {
                    x: 332; y: 64; width: 290; height: 30; radius: 8
                    color: root.cChipBg
                    border.color: root.cChipBorder
                    border.width: 1
                    scale: chip5Mouse.pressed ? 0.95 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                    }
                    QText {
                        x: 12; y: 7; width: 266
                        text: "5 GHz  \u00b7  HUAWEI_B628_E6BB-5G"
                        font.pixelSize: 15
                        color: root.cInk
                    }
                    MouseArea {
                        id: chip5Mouse
                        anchors.fill: parent
                        onClicked: {
                            root.openJoin("HUAWEI_B628_E6BB-5G", "WPA2")
                            root.setJoinPreset("192.168.1.228", "192.168.1.254")
                        }
                    }
                }
                WifiButton {
                    x: 336
                    y: 120
                    width: 110
                    height: 48
                    label: "IOT"
                    primary: true
                    night: root.pageNight
                    buttonEnabled: root.serviceOk && !root.applying
                    onClicked: root.post("/client/connect")
                }
                WifiButton {
                    x: 174
                    y: 120
                    width: 150
                    height: 48
                    label: "D\u00e9connecter"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk && !root.applying
                    onClicked: root.post("/client/disconnect")
                }
                WifiButton {
                    x: 32
                    y: 120
                    width: 130
                    height: 48
                    label: root.band5g ? "\u2192 2.4 GHz" : "\u2192 5 GHz"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk && !root.applying
                    onClicked: root.post("/client/band?value="
                                         + (root.band5g ? "2.4" : "5"))
                }
            }

            // --- Colonne droite : fenêtre AP (SSID/PSK éditables) --------
            Rectangle {
                x: (parent.width - 16) / 2 + 16
                y: 320
                width: (parent.width - 16) / 2
                height: 294
                radius: 12
                color: root.cCard
                border.color: root.apActive ? root.cAccent
                              : (root.mode === "carplay" ? root.cWarn
                                                         : root.cCardBorder)
                border.width: 1

                QText { x: 24; y: 14; text: "Access Point"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 24; y: 40
                        text: root.apActive ? "Activ\u00e9"
                              : (root.mode === "carplay"
                                 ? (root.applying ? "Connexion\u2026" : "\u00c9chec")
                                 : "D\u00e9sactiv\u00e9")
                        font.pixelSize: 34
                        textBold: true
                        color: root.apActive ? root.cAccent
                               : (root.mode === "carplay" ? root.cWarn : root.cInk) }
                QText { x: 24; y: 92; width: 210
                        text: (root.ap5g ? "5 GHz" : "2.4 GHz")
                              + "  \u00b7  ch " + root.carplayChannel
                        font.pixelSize: ConstantModel.FONT_SIZE_21
                        color: root.apActive ? root.cAccent : root.cSub }
                QText { x: 24; y: 122; width: 210
                        text: root.apFreq !== ""
                              ? root.apFreq + " MHz  \u00b7  " + root.apClients + " cliente(s)"
                              : ""
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }

                Rectangle { x: 250; y: 16; width: 1; height: 158; color: root.cSep }

                QText { x: 274; y: 14; text: "SSID"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 274; y: 40; width: 262
                        text: root.carplaySsid !== "" ? root.carplaySsid : "--"
                        font.pixelSize: ConstantModel.FONT_SIZE_30
                        textBold: true
                        elide: Text.ElideRight
                        color: root.cInk }
                QText { x: 274; y: 80; width: 262
                        text: root.apActive && root.apSsid !== "" ? "diffus\u00e9" : ""
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cAccent }
                WifiButton {
                    x: 548
                    y: 30
                    width: 116
                    height: 44
                    label: "Modifier"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk && !root.applying
                    onClicked: root.openApEdit("ssid")
                }

                QText { x: 274; y: 118; text: "PSK"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }
                QText { x: 274; y: 144; width: 262
                        text: root.carplayPsk !== "" ? root.carplayPsk : "(non d\u00e9fini)"
                        font.pixelSize: 22
                        elide: Text.ElideRight
                        color: root.cInk }
                WifiButton {
                    x: 548
                    y: 128
                    width: 116
                    height: 44
                    label: "Modifier"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk && !root.applying
                    onClicked: root.openApEdit("psk")
                }

                WifiButton {
                    x: 24
                    y: 190
                    width: 210
                    height: 48
                    label: root.mode === "carplay" ? "\u00c9teindre l'AP" : "Activer l'AP"
                    primary: true
                    night: root.pageNight
                    buttonEnabled: root.serviceOk
                                   && (!root.applying || root.mode === "carplay")
                    onClicked: root.post(root.mode === "carplay"
                                         ? "/mode?value=client" : "/carplay/start")
                }
                WifiButton {
                    x: 246
                    y: 190
                    width: 160
                    height: 48
                    label: root.aaFlash !== "" ? root.aaFlash : "Forcer AA"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk
                    onClicked: root.postAa()
                }
                QText {
                    x: 24
                    y: 252
                    width: 636
                    text: root.apFlash !== ""
                          ? root.apFlash
                          : "Changer SSID/PSK red\u00e9marre l'AP (~10 s) \u00b7 SSH coup\u00e9 quand l'AP est allum\u00e9"
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    elide: Text.ElideRight
                    color: root.apFlash !== "" ? root.cWarn : root.cSub
                }
            }
        }

        // =================================================================
        // Onglet Reseaux : scan + liste + connexion
        // =================================================================
        Item {
            visible: root.currentTab === 1
            width: parent.width
            height: parent.height

            WifiButton {
                id: scanButton
                x: 0
                y: 166
                width: 150
                height: 48
                label: root.scanning ? "Recherche\u2026" : "Scanner"
                primary: true
                night: root.pageNight
                buttonEnabled: root.serviceOk && root.wlanOn && !root.scanning
                               && root.mode !== "carplay"
                onClicked: root.scan()
            }
            QText {
                x: 166
                y: 178
                width: 700
                text: !root.wlanOn ? "WiFi d\u00e9sactiv\u00e9 \u2014 active-le dans l'onglet WiFi"
                      : root.scanError !== "" ? root.scanError
                      : (root.scanning ? "Recherche des r\u00e9seaux\u2026"
                         : scanModel.count + " r\u00e9seau(x)")
                font.pixelSize: ConstantModel.FONT_SIZE_18
                elide: Text.ElideRight
                color: (!root.wlanOn || root.scanError !== "") ? root.cWarn : root.cSub
            }
            QText {
                anchors.right: parent.right
                anchors.rightMargin: 32
                y: 178
                width: 480
                horizontalAlignment: Text.AlignRight
                visible: root.clientSsid !== ""
                text: "connect\u00e9 \u00e0 " + root.clientSsid
                font.pixelSize: ConstantModel.FONT_SIZE_18
                elide: Text.ElideRight
                color: root.cAccent
            }

            Rectangle {
                x: 0
                y: 224
                width: parent.width
                height: 406
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                ListView {
                    id: scanView
                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    spacing: 0
                    model: scanModel

                    QText {
                        anchors.centerIn: parent
                        visible: scanModel.count === 0 && !root.scanning
                        text: "Aucun r\u00e9seau. Appuie sur Scanner."
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cSub
                    }

                    delegate: Item {
                        width: scanView.width
                        height: 71

                        Rectangle {
                            anchors.fill: parent
                            color: rowMouse.pressed ? root.cRowPress : "transparent"
                        }
                        Rectangle {
                            visible: index > 0
                            x: 32
                            y: 0
                            width: parent.width - 64
                            height: 1
                            color: root.cSep
                        }

                        QText {
                            x: 32
                            y: 8
                            width: 700
                            text: ssid
                            font.pixelSize: ConstantModel.FONT_SIZE_21
                            textBold: true
                            elide: Text.ElideRight
                            color: root.cInk
                        }
                        QText {
                            x: 32
                            y: 38
                            width: 1000
                            text: security + "   \u00b7   " + signal + " dBm   \u00b7   "
                                  + root.signalPct(signal) + "%"
                                  + (freq !== undefined && freq !== ""
                                     ? "   \u00b7   " + freq + " MHz" : "")
                                  + (bssid !== undefined && bssid !== ""
                                     ? "   \u00b7   \u2026" + ("" + bssid).slice(-5) : "")
                            font.pixelSize: ConstantModel.FONT_SIZE_18
                            elide: Text.ElideRight
                            color: root.cLabel
                        }

                        Rectangle {
                            x: 1180
                            y: 28
                            width: 280
                            height: 10
                            radius: 5
                            color: root.cTrack
                            Rectangle {
                                width: parent.width * root.signalPct(signal) / 100
                                height: parent.height
                                radius: 5
                                color: root.signalCol(signal)
                            }
                        }

                        QText {
                            anchors.right: parent.right
                            anchors.rightMargin: 32
                            y: 24
                            width: 200
                            horizontalAlignment: Text.AlignRight
                            text: (root.clientBssid !== ""
                                   && ("" + bssid).toLowerCase()
                                      === root.clientBssid.toLowerCase())
                                  ? "connect\u00e9"
                                  : (root.scanning ? "" : "Connecter  \u203a")
                            font.pixelSize: ConstantModel.FONT_SIZE_18
                            textBold: (root.clientBssid !== ""
                                       && ("" + bssid).toLowerCase()
                                          === root.clientBssid.toLowerCase())
                            color: (root.clientBssid !== ""
                                    && ("" + bssid).toLowerCase()
                                       === root.clientBssid.toLowerCase())
                                   ? root.cAccent : root.cSub
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                root.openJoin(ssid, security)
                            }
                        }
                    }
                }
            }
        }

        // =================================================================
        // Onglet Ping
        // =================================================================
        Item {
            visible: root.currentTab === 2
            width: parent.width
            height: parent.height

            Row {
                x: 0
                y: 166
                spacing: 12

                Repeater {
                    model: root.pingTargets
                    delegate: Rectangle {
                        width: 380
                        height: 68
                        radius: 12
                        color: root.cCard
                        border.color: root.pingStateOk(modelData) ? root.cAccent
                                      : root.cCardBorder
                        border.width: 1

                        QText {
                            x: 16
                            y: 8
                            width: parent.width - 32
                            text: modelData
                            font.pixelSize: ConstantModel.FONT_SIZE_21
                            textBold: true
                            elide: Text.ElideRight
                            color: root.cInk
                        }
                        QText {
                            x: 16
                            y: 38
                            width: parent.width - 32
                            text: root.pingStateText(modelData)
                            font.pixelSize: ConstantModel.FONT_SIZE_18
                            elide: Text.ElideRight
                            color: root.pingStateOk(modelData) ? root.cAccent
                                   : root.cLabel
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                root.pingHost(modelData)
                            }
                        }
                    }
                }
            }

            WifiButton {
                anchors.right: parent.right
                y: 176
                width: 180
                height: 48
                label: "Ping all"
                primary: true
                night: root.pageNight
                buttonEnabled: root.serviceOk && !root.pingBusy
                onClicked: root.pingAll()
            }

            Rectangle {
                x: 0
                y: 250
                width: parent.width
                height: 380
                radius: 12
                color: root.cResultBg
                border.color: root.cCardBorder
                border.width: 1

                QText {
                    x: 32
                    y: 12
                    text: "R\u00e9sultat"
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    color: root.cLabel
                }
                QText {
                    x: 32
                    y: 42
                    width: parent.width - 64
                    height: parent.height - 56
                    text: root.pingResult
                    font.pixelSize: 17
                    wrapMode: Text.WordWrap
                    clip: true
                    color: root.cInk
                }
            }
        }

        // =================================================================
        // Onglet SSH
        // =================================================================
        Item {
            visible: root.currentTab === 3
            width: parent.width
            height: parent.height

            Rectangle {
                x: 0
                y: 166
                width: parent.width
                height: 170
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText { x: 32; y: 16; text: "Serveur SSH (dropbear)"
                        font.pixelSize: ConstantModel.FONT_SIZE_21
                        color: root.cLabel }
                QText { x: 32; y: 44
                        text: root.sshActive ? "On" : "Off"
                        font.pixelSize: 34
                        textBold: true
                        color: root.sshActive ? root.cAccent : root.cInk }
                QText { x: 32; y: 92
                        text: root.sshEnabled
                              ? "port " + root.sshPort
                                + (root.sshPortFallback ? " (fallback)" : "")
                              : "d\u00e9sactiv\u00e9"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cLabel }

                Rectangle {
                    x: 32
                    y: 124
                    width: 420
                    height: 34
                    radius: 8
                    color: root.cChipBg
                    border.color: root.cChipBorder
                    border.width: 1
                    QText {
                        x: 16
                        y: 8
                        width: 388
                        text: root.sshCommand
                        font.pixelSize: 17
                        textBold: true
                        elide: Text.ElideRight
                        color: root.cInk
                    }
                }

                WifiSwitch {
                    anchors.right: parent.right
                    anchors.rightMargin: 32
                    y: 42
                    checked: root.sshEnabled
                    switchEnabled: root.serviceOk
                    onToggled: root.post("/ssh?enabled=" + (root.sshEnabled ? "0" : "1"))
                }
            }

            Rectangle {
                x: 0
                y: 352
                width: parent.width
                height: 110
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText { x: 32; y: 16; width: 900
                        text: "user car   \u00b7   mot de passe initial electric   \u00b7   \u00e0 changer"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        color: root.cWarn }
                QText { x: 32; y: 46; width: 900
                        text: root.debugConsole
                              ? "console s\u00e9curis\u00e9e du constructeur D\u00c9SACTIV\u00c9E"
                              : "la console du constructeur peut restreindre l'acc\u00e8s"
                        font.pixelSize: ConstantModel.FONT_SIZE_18
                        elide: Text.ElideRight
                        color: root.debugConsole ? root.cAccent : root.cSub }
                WifiButton {
                    anchors.right: parent.right
                    y: 31
                    width: 150
                    height: 48
                    label: "Cl\u00e9s USB"
                    night: root.pageNight
                    buttonEnabled: root.serviceOk
                    onClicked: root.post("/ssh/import")
                }
            }
        }

        // =================================================================
        // Onglet Log (console sombre, usage terminal)
        // =================================================================
        Item {
            visible: root.currentTab === 4
            width: parent.width
            height: parent.height

            Row {
                x: 0
                y: 170
                spacing: 0

                Repeater {
                    model: [["Daemon", "daemon"], ["WPA", "wpa"], ["SSH", "ssh"]]
                    delegate: Item {
                        width: 140
                        height: 40

                        QText {
                            id: srcText
                            x: 0
                            y: 2
                            text: modelData[0]
                            font.pixelSize: 19
                            textBold: root.consoleSource === modelData[1]
                            color: root.consoleSource === modelData[1]
                                   ? root.cAccent : root.cTabOff
                        }
                        Rectangle {
                            visible: root.consoleSource === modelData[1]
                            x: 0
                            y: 28
                            width: srcText.width + 16
                            height: 5
                            radius: 2
                            color: root.cAccent
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                root.consoleSource = modelData[1]
                                root.refreshConsole()
                            }
                        }
                    }
                }
            }

            Rectangle {
                x: 0
                y: 224
                width: parent.width
                height: 406
                radius: 12
                color: root.cConsoleBg
                border.color: root.cConsoleBorder
                border.width: 1

                ListView {
                    id: consoleView
                    anchors.fill: parent
                    anchors.margins: 12
                    clip: true
                    model: consoleModel
                    delegate: QText {
                        width: consoleView.width
                        text: line
                        font.pixelSize: 14
                        color: root.cConsoleText
                        wrapMode: Text.WrapAnywhere
                    }
                    onCountChanged: positionViewAtEnd()
                    Component.onCompleted: positionViewAtEnd()
                }
            }
        }

        // =================================================================
        // Boite de connexion + clavier
        // =================================================================
        Rectangle {
            visible: root.joinDialog
            anchors.fill: parent
            color: "#000000"
            opacity: 0.55
            z: 20

            MouseArea { anchors.fill: parent }
        }

        Rectangle {
            visible: root.joinDialog
            x: (parent.width - 820) / 2
            y: 35
            width: 820
            height: 560
            radius: 16
            color: root.cCard
            border.color: root.cPillBorder
            border.width: 1
            z: 21

            QText {
                x: 28
                y: 16
                width: 600
                text: root.apEdit === "ssid" ? "SSID du point d'acc\u00e8s"
                     : (root.apEdit === "psk" ? "PSK du point d'acc\u00e8s"
                                              : "Se connecter \u00e0 " + root.joinSsid)
                font.pixelSize: ConstantModel.FONT_SIZE_24
                textBold: true
                elide: Text.ElideRight
                color: root.cInk
            }
            QText {
                x: 28
                y: 52
                text: root.apEdit === "ssid" ? "Nom diffus\u00e9 par la voiture (AA + AP)"
                     : (root.apEdit === "psk" ? "Mot de passe du point d'acc\u00e8s"
                     : root.joinSecurity
                       + (root.joinSecurity === "Open"
                          ? "   \u00b7   sans mot de passe" : "   \u00b7   mot de passe du r\u00e9seau"))
                font.pixelSize: ConstantModel.FONT_SIZE_18
                color: root.cSub
            }

            Rectangle {
                x: 28
                y: 82
                width: 764
                height: 54
                radius: 10
                color: root.cFieldBg
                border.color: pskField.activeFocus ? root.cAccent : root.cPillBorder
                border.width: 2

                TextInput {
                    id: pskField
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    height: 34
                    font.pixelSize: 24
                    color: root.cInk
                    echoMode: (root.apEdit === "" && root.joinSecurity !== "Open")
                              ? TextInput.Password : TextInput.Normal
                    selectByMouse: true
                    onAccepted: root.joinNetwork()
                }
            }

            QText {
                id: joinNote
                x: 28
                y: 176
                width: 764
                text: root.joinSecurity === "Open"
                      ? "R\u00e9seau ouvert : appuie sur Connecter."
                      : "8 \u00e0 63 caract\u00e8res (WPA2)"
                font.pixelSize: ConstantModel.FONT_SIZE_18
                color: root.cLabel
            }

            Rectangle {
                x: 28
                y: 140
                width: 170
                height: 32
                radius: 16
                visible: root.apEdit === ""
                color: root.joinIp === "192.168.0.228"
                       ? root.cChipSel : root.cCard
                border.color: root.joinIp === "192.168.0.228"
                              ? root.cAccent : root.cPillBorder
                border.width: 1
                scale: pMaisonMouse.pressed ? 0.95 : 1.0
                Behavior on scale {
                    NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                }
                QText {
                    anchors.centerIn: parent
                    text: "Maison 0.x"
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    color: root.cInk
                }
                MouseArea {
                    id: pMaisonMouse
                    anchors.fill: parent
                    onClicked: {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.setJoinPreset("192.168.1.228", "192.168.1.254")
                    }
                }
            }
            Rectangle {
                x: 208
                y: 140
                width: 170
                height: 32
                radius: 16
                visible: root.apEdit === ""
                color: root.joinIp === "192.168.50.228"
                       ? root.cChipSel : root.cCard
                border.color: root.joinIp === "192.168.50.228"
                              ? root.cAccent : root.cPillBorder
                border.width: 1
                scale: pIotMouse.pressed ? 0.95 : 1.0
                Behavior on scale {
                    NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                }
                QText {
                    anchors.centerIn: parent
                    text: "IOT 50.x"
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    color: root.cInk
                }
                MouseArea {
                    id: pIotMouse
                    anchors.fill: parent
                    onClicked: {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.setJoinPreset("192.168.1.228", "192.168.1.254")
                    }
                }
            }
            Rectangle {
                x: 388
                y: 140
                width: 110
                height: 32
                radius: 16
                visible: root.apEdit === ""
                color: root.joinIp === ""
                       ? root.cChipSel : root.cCard
                border.color: root.joinIp === ""
                              ? root.cAccent : root.cPillBorder
                border.width: 1
                scale: pActuelMouse.pressed ? 0.95 : 1.0
                Behavior on scale {
                    NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                }
                QText {
                    anchors.centerIn: parent
                    text: "Actuel"
                    font.pixelSize: ConstantModel.FONT_SIZE_18
                    color: root.cInk
                }
                MouseArea {
                    id: pActuelMouse
                    anchors.fill: parent
                    onClicked: {
                        QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                        root.setJoinPreset("", "")
                    }
                }
            }

            // keyboard
            Item {
                id: kbPanel
                x: 28
                y: 196
                width: 764
                height: 250

                property var rows: root.kbSym
                    ? [["!", "@", "#", "$", "%", "&", "*", "-", "_", "+"],
                       ["(", ")", ".", ",", "?", "/", "=", ":", ";", "~"],
                       ["abc", "SPACE", "BKSP"]]
                    : [["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
                       ["a", "z", "e", "r", "t", "y", "u", "i", "o", "p"],
                       ["q", "s", "d", "f", "g", "h", "j", "k", "l", "m"],
                       ["SHIFT", "w", "x", "c", "v", "b", "n", ",", "BKSP"],
                       ["SYM", ".", "SPACE", "'"]]

                Column {
                    spacing: 8

                    Repeater {
                        model: kbPanel.rows
                        delegate: Row {
                            spacing: 8

                            Repeater {
                                model: modelData
                                delegate: Rectangle {
                                    width: (modelData === "SPACE") ? 300
                                         : (modelData === "SHIFT"
                                            || modelData === "BKSP"
                                            || modelData === "SYM"
                                            || modelData === "abc") ? 86 : 64
                                    height: 46
                                    radius: 8
                                    color: keyMouse.pressed ? root.cKeyPress : root.cKeyBg
                                    border.color: root.cChipBorder
                                    border.width: 1

                                    QText {
                                        anchors.centerIn: parent
                                        text: {
                                            if (modelData === "BKSP") return "\u2190"
                                            if (modelData === "SHIFT") return "Maj"
                                            if (modelData === "SPACE") return "espace"
                                            if (modelData === "SYM") return "?123"
                                            if (modelData === "abc") return "abc"
                                            return (!root.kbSym && root.kbShift)
                                                   ? modelData.toUpperCase() : modelData
                                        }
                                        font.pixelSize: ConstantModel.FONT_SIZE_18
                                        color: root.cInk
                                    }

                                    MouseArea {
                                        id: keyMouse
                                        anchors.fill: parent
                                        onClicked: {
                                            root.kbKey(modelData)
                                            pskField.forceActiveFocus()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            WifiButton {
                x: 28
                y: 490
                width: 180
                height: 48
                label: "Annuler"
                night: root.pageNight
                onClicked: root.joinDialog = false
            }
            WifiButton {
                x: 612
                y: 490
                width: 180
                height: 48
                label: root.apEdit !== "" ? "Appliquer" : "Connecter"
                primary: true
                night: root.pageNight
                buttonEnabled: root.apEdit !== ""
                               || root.joinSecurity === "Open"
                               || pskField.text.length >= 8
                onClicked: root.joinNetwork()
            }
        }
    }

    ListModel { id: scanModel }
    ListModel { id: consoleModel }
}
