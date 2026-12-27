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
        refreshAa()
        refreshBootmode()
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
    // AA 2 sens (v9) : état réel de la pile (GET /aa), état visé par le
    // dernier clic, et drapeau de transition (hachurage du bouton)
    property bool aaOn: false
    property bool aaBusy: false
    property bool aaWant: false
    // Priorité navigation NDG (v5, test 27/12) : choix AA_NAV_FOCUS (0 usine,
    // 1 AA, 2 les deux, 3 voiture), présence du helper NDG dans AppProjection,
    // état live /tmp/.ndg_navfocus.json. Passerelle : aa_btn_daemon v5
    // /navprio (127.0.0.1:8092), même schéma que TBT.
    property int navSet: 0
    property bool navHelper: false
    property var navLive: null
    property string navFlash: ""
    // v7 : mode wifi au demarrage (persistant, applique par aa-boot.sh au
    // prochain boot seulement) — "client" | "ap"
    property string bootMode: "ap"
    property string bmFlash: ""
    // Mode TEST (27/12) : neutralise Forcer AA et TBT pendant l'essai navprio
    // pour écarter toute interaction (les deux touchent au focus nav).
    // Remettre false pour réactiver les deux boutons.
    property bool navprioTestMode: true
    // Sens de la transition AP (v9) : "on" | "off" — posé au clic, effacé à
    // la fin confirmée de la bascule. Pilote le hachurage (busyOn) + le libellé.
    property string apTarget: ""
    // Édition config AP (onglet WiFi, colonne droite) : "ssid" | "psk" | ""
    property string apEdit: ""
    // État du changement AP (appliqué via ap-config 127.0.0.1:8093)
    property string apFlash: ""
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
    property int currentTab: 0     // 0 WiFi | 1 Reseaux | 2 Ping | 3 SSH | 4 Log | 5 Secours

    // ---- onglet Secours (terminal de secours local, 127.0.0.1:8094) ----
    readonly property string secUrl: "http://127.0.0.1:8094/cgi-bin/rescue.cgi"
    property bool secBusy: false
    property string secMenu: ""            // id du préréglage dont le menu est ouvert
    property string secConfirmId: ""        // préréglage en attente de confirmation (3 s)
    property var secCustom: []              // 4 slots personnalisés {id,label,cmd}
    property bool secExecConfirm: false    // commande libre en attente de confirmation
    property string secInput: ""
    // v1.4.6 : curseur positionnable + barre panoramique (retour de la v1.4.5
    // bis, perdue lors du deploiement v9 — restauree depuis le backup
    // WifiPage.qml.bak-ba93b329-20261223)
    property int secCursorPos: 0
    property real secViewOffset: 0
    property bool secHistoryOpen: false
    property int secNewLines: 0             // lignes arrivées pendant lecture plus haut
    property var secStatus: ({})
    // 16 préréglages — kind : 0 = cyan (direct) | 1 = orange | 2 = rouge
    readonly property var secPresets: [
        { id: "wifi-reset",       label: "Wi-Fi reset",       kind: 0,
          desc: "Déconnecte puis reconnecte le client wifi via le daemon.",
          seq: "printf 'POST /client/connect HTTP/1.0\\r\\n\\r\\n' | socat -t 3 - TCP:127.0.0.1:8090" },
        { id: "wifi-on",          label: "Wi-Fi ON",           kind: 0,
          desc: "Active la radio wlan et le client.",
          seq: "printf 'POST /wlan?on=1 HTTP/1.0\\r\\n\\r\\n' | socat -t 3 - TCP:127.0.0.1:8090" },
        { id: "wifi-off",         label: "Wi-Fi OFF",          kind: 0,
          desc: "Arrête proprement la radio wlan. SSH coupé si client — revenir par Wi-Fi ON ou chemin AP (10.10.0.1).",
          seq: "printf 'POST /wlan?on=0 HTTP/1.0\\r\\n\\r\\n' | socat -t 3 - TCP:127.0.0.1:8090" },
        { id: "ap-on",            label: "AP ON",              kind: 0,
          desc: "Démarre l'AP — rouvre le chemin SSH via le hotspot.",
          seq: "ap-up.sh · test udhcpd actif" },
        { id: "ap-off",           label: "AP OFF",             kind: 0,
          desc: "Arrête proprement l'AP.",
          seq: "ap-down.sh" },
        { id: "ssh-relance",      label: "SSH relance",        kind: 0,
          desc: "Redémarre le serveur SSH (port 2222).",
          seq: "systemctl restart <unité ssh> · test sshd actif" },
        { id: "client-huawei",    label: "Client HUAWEI",      kind: 0,
          desc: "Restaure la config connue-bonne puis reconnecte.",
          seq: "cp config.conf.bak-ssid-20261221 puis /client/connect" },
        { id: "etat-reseau",      label: "État réseau",         kind: 0,
          desc: "Affiche interfaces, routes et état du daemon.",
          seq: "ip addr · ip route · status 8090" },
        { id: "ping-test",        label: "Ping test",          kind: 0,
          desc: "Ping la passerelle puis 1.1.1.1.",
          seq: "ping -c 3 <gw> · ping -c 3 1.1.1.1" },
        { id: "logs-secours",     label: "Logs secours",       kind: 0,
          desc: "Bundle tar.gz de diagnostic dans /rw_data/wifi/.",
          seq: "dmesg + journal + ip + ps + logs → rescue-bundle-*.tar.gz" },
        { id: "snapshot-cfg",     label: "Snapshot cfg",       kind: 0,
          desc: "Photo manuelle des 4 configs réseau.",
          seq: "cp config/wpa/ap/udhcpd → snap-<ts>/" },
        { id: "restore-snap",     label: "Restaurer snap",     kind: 1,
          desc: "Restaure le snapshot le plus récent (photo auto prise avant).",
          seq: "cp snap-*/config* → /rw_data/wifi/ puis reconnect" },
        { id: "ap-defaut",        label: "AP → défaut",        kind: 1,
          desc: "SSID et PSK par défaut (remède incident du 21/12 matin).",
          seq: "printf 'POST /ap/config?ssid=X HTTP/1.0\\r\\n\\r\\n' | socat -t 15 - TCP:127.0.0.1:8093" },
        { id: "units-restore",    label: "Unités → origine",   kind: 1,
          desc: "Restaure iptables-manager et mediamanager d'origine (md5).",
          seq: "tar units-orig.tar.gz → /lib/systemd/system · md5 · restart" },
        { id: "hotfix-iptables",  label: "Hotfix iptables",    kind: 1,
          desc: "Recharge les règles pare-feu sans vider la table (correctif Bluelink).",
          seq: "iptables-restore --noflush < 20_harden 30_wl_static 50_log" },
        { id: "reboot-ui",        label: "Reboot UI",          kind: 2,
          desc: "Redémarre l'autoradio. Aucune photo nécessaire.",
          seq: "systemctl reboot" }
    ]
    function secPresetById(id) {
        for (var i = 0; i < secPresets.length; i++)
            if (secPresets[i].id === id) return secPresets[i]
        return null
    }
    function secElide(s, max) {
        s = String(s === undefined || s === null ? "" : s)
        return s.length > max ? s.substring(0, max - 1) + "…" : s
    }

    // ---- scan / join ---------------------------------------------------
    property bool scanning: false
    property string scanError: ""
    property bool joinDialog: false
    property string joinSsid: ""
    property string joinSecurity: "WPA2"
    property string joinIp: ""
    property string joinGw: ""
    property bool kbShift: false
    property int kbSym: 0
    // Rangées du clavier — source unique, partagée par la boîte de connexion
    // et l'onglet Secours. Test intégral : voir test-kb (simulation).
    readonly property var kbRows: root.kbSym === 2
        ? [["\"", "\\", "|", "<", ">", "[", "]", "{", "}", "`", "^"],
           ["\u00e9", "\u00e8", "\u00ea", "\u00e0", "\u00e2", "\u00e7",
            "\u00ee", "\u00f4", "\u00fb", "\u00f9"],
           ["\u00a8", "\u20ac", "\u00a7", "\u00b5", "\u00b0", "\u00b2",
            "\u00a3", "\u00ab", "\u00bb", "\u0153"],
           ["abc", "MORE", "SPACE", "BKSP"]]
        : root.kbSym === 1
        ? [["!", "@", "#", "$", "%", "&", "*", "-", "_", "+"],
           ["(", ")", ".", ",", "?", "/", "=", ":", ";", "~"],
           ["abc", "MORE", "SPACE", "BKSP"]]
        : [["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
           ["a", "z", "e", "r", "t", "y", "u", "i", "o", "p"],
           ["q", "s", "d", "f", "g", "h", "j", "k", "l", "m"],
           ["SHIFT", "w", "x", "c", "v", "b", "n", ",", "BKSP"],
           ["SYM", ".", "SPACE", "'"]]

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

    onApplyingChanged: if (!applying) apTarget = ""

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
        aaWant = true
        aaBusy = true
        aaBusyTimer.restart()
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
            refreshAa()
        }
        xhr.open("POST", "http://127.0.0.1:8092/aa")
        xhr.send()
    }

    // Arr\u00eater AA : pont local aa_btn_daemon (127.0.0.1:8092) -> aa-off.sh.
    // Coupe la pile AA \u2014 le t\u00e9l\u00e9phone cesse de boucler sur \u00ab connexion
    // Android Auto en cours \u00bb quand l'AP est \u00e9teint (BT reste libre pour
    // la musique et les appels).
    function postAaStop() {
        aaWant = false
        aaBusy = true
        aaBusyTimer.restart()
        aaFlash = "AA\u2026"
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "AA : erreur pont"
            if (xhr.status === 200 || xhr.status === 202) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    msg = d.already ? "AA d\u00e9j\u00e0 arr\u00eat\u00e9" : "AA : arr\u00eat\u2026"
                } catch (e) { msg = "AA : erreur pont" }
            }
            aaFlash = msg
            aaFlashTimer.restart()
            refreshAa()
        }
        xhr.open("POST", "http://127.0.0.1:8092/aa/stop")
        xhr.send()
    }

    // \u00c9tat r\u00e9el de la pile AA : GET /aa -> {"aa":"on"|"off"} (aa_btn_daemon).
    // Pilot le bouton 2 sens et lib\u00e8re le hachurage quand l'\u00e9tat vis\u00e9 est atteint.
    function refreshAa() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                root.aaOn = d.aa === "on"
                if (root.aaBusy && root.aaOn === root.aaWant) root.aaBusy = false
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8092/aa")
        xhr.send()
    }

    // Priorité navigation (v5) : GET /navprio -> {set, helper, live} — relu
    // dans le même cycle que TBT/AA tant que la tuile est ouverte.
    function refreshNav() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                root.navSet = d.set
                root.navHelper = d.helper === true
                root.navLive = d.live !== undefined ? d.live : null
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8092/navprio")
        xhr.send()
    }

    // Choix de priorité : POST /navprio?value=N. Le pont mémorise le choix
    // (survit au reboot) et applique tout de suite si le helper NDG est
    // chargé ; sinon le choix s'appliquera au prochain chargement du helper.
    function postNavPrio(v) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "Priorit\u00e9 : erreur pont"
            if (xhr.status === 200) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    var labels = ["Usine", "AA", "Les deux", "Voiture"]
                    if (d.set >= 0 && d.set <= 3)
                        msg = "Priorit\u00e9 : " + labels[d.set]
                              + (d.applied === true ? "  \u00b7  appliqu\u00e9e"
                                                    : "  \u00b7  m\u00e9moris\u00e9e (helper absent)")
                } catch (e) { msg = "Priorit\u00e9 : erreur pont" }
            }
            root.navFlash = msg
            navFlashTimer.restart()
            refreshNav()
        }
        xhr.open("POST", "http://127.0.0.1:8092/navprio?value=" + v)
        xhr.send()
    }

    // v7 : mode au demarrage — GET /bootmode -> {"ok":true,"mode":"client"|"ap"}
    function refreshBootmode() {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                if (d.mode === "client" || d.mode === "ap")
                    root.bootMode = d.mode
            } catch (e) {}
        }
        xhr.open("GET", "http://127.0.0.1:8092/bootmode")
        xhr.send()
    }

    // v7 : POST /bootmode?value=client|ap — persiste pour le PROCHAIN boot,
    // rien ne bascule sur le moment (le present reste aux boutons existants).
    function postBootmode(v) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            var msg = "D\u00e9marrage : erreur pont"
            if (xhr.status === 200) {
                try {
                    var d = JSON.parse(xhr.responseText)
                    if (d.mode === "client" || d.mode === "ap") {
                        root.bootMode = d.mode
                        msg = "Au d\u00e9marrage : " + (d.mode === "client" ? "client" : "AP")
                    }
                } catch (e) {}
            }
            root.bmFlash = msg
            bmFlashTimer.restart()
            refreshBootmode()
        }
        xhr.open("POST", "http://127.0.0.1:8092/bootmode?value=" + v)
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
        kbSym = 0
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
        kbSym = 0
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
        if (k === "SYM") { kbSym = 1; return }
        if (k === "abc") { kbSym = 0; return }
        if (k === "MORE") { kbSym = kbSym === 1 ? 2 : 1; return }
        if (k === "SPACE") { pskField.text += " "; return }
        if (k === "BKSP") {
            pskField.text = pskField.text.substring(0, pskField.text.length - 1)
            return
        }
        var ch = k
        if (kbShift && k !== k.toUpperCase()) ch = k.toUpperCase()
        pskField.text += ch
    }

    // ---- onglet Secours : HTTP vers l'écouteur 8094 ----------------------
    function secGet(params, done) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            done(xhr)
        }
        xhr.open("GET", secUrl + "?" + params)
        xhr.send()
    }

    function secPost(params, done) {
        var xhr = new XMLHttpRequest()
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            done(xhr)
        }
        xhr.open("POST", secUrl + "?" + params)
        xhr.send()
    }

    function secRefreshStatus() {
        secGet("op=status", function(xhr) {
            if (xhr.status !== 200) return
            try { root.secStatus = JSON.parse(xhr.responseText) } catch (e) {}
        })
    }

    function secRefreshLog() {
        secGet("op=logtail", function(xhr) {
            if (xhr.status !== 200) return
            secLogModel.clear()
            var lines = xhr.responseText.split("\n")
            for (var i = 0; i < lines.length; i++)
                if (lines[i] !== "") secLogModel.append({ line: lines[i] })
        })
    }

    function secRefreshHistory() {
        secGet("op=history", function(xhr) {
            if (xhr.status !== 200) return
            try {
                var d = JSON.parse(xhr.responseText)
                secHistoryModel.clear()
                for (var i = 0; i < d.length; i++)
                    secHistoryModel.append(d[i])
            } catch (e) {}
        })
    }

    function secRefreshCustom() {
        secGet("op=custom", function(xhr) {
            if (xhr.status !== 200) return
            var arr = []
            var lines = xhr.responseText.split("\n")
            for (var i = 0; i < lines.length; i++) {
                var f = lines[i].split("\u001f")
                if (f.length >= 3)
                    arr.push({ id: f[0], label: f[1], cmd: f[2] })
            }
            root.secCustom = arr
        })
    }

    function secSlotSave(slotId) {
        if (root.secInput === "") return
        secPost("op=custom-save&slot=" + slotId
                + "&cmd=" + encodeURIComponent(root.secInput), function(xhr) {
            secRefreshCustom()
            secRefreshLog()
        })
    }

    function secSlotClear(slotId) {
        secPost("op=custom-clear&slot=" + slotId, function(xhr) {
            secRefreshCustom()
            secRefreshLog()
        })
    }

    function secOpen() {
        secRefreshStatus()
        secRefreshLog()
        secRefreshHistory()
        secRefreshCustom()
    }

    function secRunPreset(id) {
        if (root.secBusy) return
        root.secBusy = true
        secPost("op=preset&name=" + id, function(xhr) {
            root.secBusy = false
            secRefreshLog()
            secRefreshStatus()
            secRefreshHistory()
        })
    }

    // Menu d'un préréglage : cyan = Lancer direct, orange/rouge/slot =
    // Confirmer ? sous 3 s (double appui), sinon retour d'origine.
    function secAction() {
        var p = secPresetById(root.secMenu)
        var isSlot = root.secMenu.indexOf("slot") === 0
        if (!p && !isSlot) return
        if (root.secBusy) return
        if ((isSlot || p.kind > 0) && root.secConfirmId !== root.secMenu) {
            root.secConfirmId = root.secMenu
            secConfirmTimer.restart()
            return
        }
        var id = root.secMenu
        root.secConfirmId = ""
        secConfirmTimer.stop()
        root.secMenu = ""
        secRunPreset(id)
    }

    function secExec() {
        if (root.secBusy || root.secInput === "") return
        if (!root.secExecConfirm) {
            root.secExecConfirm = true
            secConfirmTimer.restart()
            return
        }
        root.secExecConfirm = false
        secConfirmTimer.stop()
        var cmd = root.secInput
        root.secBusy = true
        secPost("op=exec&cmd=" + encodeURIComponent(cmd), function(xhr) {
            root.secBusy = false
            secRefreshLog()
            secRefreshStatus()
            secRefreshHistory()
        })
    }

    function secStop() {
        secPost("op=stop", function(xhr) {
            root.secBusy = false
            secRefreshLog()
            secRefreshStatus()
        })
    }

    function secLineColor(line) {
        if (line.indexOf("\u00c9CHEC") >= 0) return "#E57373"
        if (line.indexOf("INTERROMPU") >= 0) return "#FFB74D"
        if (line.indexOf("OK \u00b7") >= 0 || line.indexOf("photo auto") >= 0
            || line.indexOf("d\u00e9marr\u00e9") >= 0) return root.cConsoleText
        if (line.indexOf("$") >= 0) return "#DDE4EA"
        return "#9FB0C0"
    }

    // Clavier de l'onglet Secours — même logique que kbKey, cible secInput.
    // Largeurs clavier Secours : toutes les rangées finissent à x=714
    // (bord gauche de la barre Reconnexion moins 6 px). Spéciales 86,
    // normales réparties sur la rangée, barre espace = reliquat.
    function secKeyW(row, k) {
        var n = row.length, spec = 0, norm = 0, hasSpace = false, i, kk
        for (i = 0; i < n; i++) {
            kk = row[i]
            if (kk === "SHIFT" || kk === "BKSP" || kk === "SYM"
                    || kk === "MORE" || kk === "abc") spec++
            else if (kk === "SPACE") hasSpace = true
            else norm++
        }
        if (k === "SPACE")
            return 714 - spec * 86 - norm * 66 - (n - 1) * 6
        if (k === "SHIFT" || k === "BKSP" || k === "SYM"
                || k === "MORE" || k === "abc") return 86
        if (hasSpace) return 66
        return (714 - spec * 86 - (n - 1) * 6) / norm
    }

    function secKey(k) {
        if (k === "SHIFT") { kbShift = !kbShift; return }
        if (k === "SYM") { kbSym = 1; return }
        if (k === "abc") { kbSym = 0; return }
        if (k === "MORE") { kbSym = kbSym === 1 ? 2 : 1; return }
        if (k === "SPACE") {
            secInput = secInput.substring(0, secCursorPos) + " "
                    + secInput.substring(secCursorPos)
            secCursorPos++
            secEnsureCursorVisible()
            return
        }
        if (k === "BKSP") {
            if (secCursorPos > 0) {
                secInput = secInput.substring(0, secCursorPos - 1)
                        + secInput.substring(secCursorPos)
                secCursorPos--
                secEnsureCursorVisible()
            }
            return
        }
        var ch = k
        if (kbShift && k !== k.toUpperCase()) ch = k.toUpperCase()
        secInput = secInput.substring(0, secCursorPos) + ch
                + secInput.substring(secCursorPos)
        secCursorPos++
        secEnsureCursorVisible()
    }

    // Garde le curseur dans la fenetre visible de la barre (auto-suivi).
    // Mesure avec le MEME element que l'affichage (QText, police OEM) —
    // lecon v1.4.5 bis : deux polices = decalage cumule.
    function secEnsureCursorVisible() {
        var vis = secInputBar.width - 70
        if (vis <= 0) return
        var cur = secCursorMetrics.width
        var off = secViewOffset
        if (cur - off > vis) off = cur - vis
        if (cur - off < 0) off = cur
        var maxOff = Math.max(0, secInputMetrics.width - vis)
        secViewOffset = Math.max(0, Math.min(maxOff, off))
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

    // Flash du choix de priorité navigation (4 s)
    Timer {
        id: navFlashTimer
        interval: 4000
        onTriggered: root.navFlash = ""
    }

    // v7 : flash du choix du mode au demarrage (4 s)
    Timer {
        id: bmFlashTimer
        interval: 4000
        onTriggered: root.bmFlash = ""
    }

    // Garde-fou du hachurage AA : si l'état visé n'est jamais atteint
    // (script lent, pile récalcitrante), le bouton redevient cliquable.
    Timer {
        id: aaBusyTimer
        interval: 12000
        onTriggered: root.aaBusy = false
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

    // ---- onglet Secours : timers -----------------------------------------
    Timer {
        // Confirmation secours : 3 s sans 2e appui -> retour a l'origine
        // (double appui, accord user).
        id: secConfirmTimer
        interval: 3000
        onTriggered: { root.secConfirmId = ""; root.secExecConfirm = false }
    }

    Timer {
        // Statut secours (ecouteur, adresses, dernier verdict) : continu
        // tant que l'onglet est ouvert.
        interval: 2000
        running: root.visible && root.currentTab === 5
        repeat: true
        triggeredOnStart: true
        onTriggered: root.secRefreshStatus()
    }

    Timer {
        // Console secours : suivi des lignes pendant une action en cours.
        interval: 1000
        running: root.visible && root.currentTab === 5 && root.secBusy
        repeat: true
        triggeredOnStart: true
        onTriggered: root.secRefreshLog()
    }

    Timer {
        id: apFlashTimer
        interval: 8000
        onTriggered: root.apFlash = ""
    }

    // Etat TBT : relu en continu quand la tuile est ouverte, pour que la
    // pastille suive les changements faits hors de la tuile (armement auto
    // au boot, stop/start async du daemon qui repond avant la fin reelle).
    // L'etat AA (2 sens) profite du meme cycle : GET /aa, pas cher.
    Timer {
        interval: 2000
        running: root.visible
        repeat: true
        onTriggered: { root.refreshTbt(); root.refreshAa(); root.refreshNav(); root.refreshBootmode() }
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
            id: tbtButton
            anchors.left: saveLogsButton.right
            anchors.leftMargin: 10
            y: 22
            width: 170
            height: 46
            label: root.tbtFlash !== ""
                     ? root.tbtFlash
                     : (root.tbtOn ? "TBT ON"
                                   : (root.tbtConfirm ? "Confirmer ?" : "TBT OFF"))
            night: root.pageNight
            // TEST navprio (27/12) : neutralisé pendant l'essai (navfocus et
            // TBT touchent tous deux au focus navigation). État et pastille
            // restent affichés ; remettre navprioTestMode = false pour
            // réactiver.
            buttonEnabled: !root.navprioTestMode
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
            width: parent.width
            spacing: 0

            Repeater {
                model: ["WiFi", "R\u00e9seaux", "Ping", "SSH", "Log", "Secours"]
                delegate: Item {
                    width: Math.min(220, Math.floor(tabRow.width / 6))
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
                            if (index === 5) root.secOpen()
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

                // ---- Priorité navigation NDG (v5, test) : 4 chips ----------
                QText {
                    x: 32
                    y: 176
                    text: "PRIORIT\u00c9 NAVIGATION"
                    font.pixelSize: 14
                    textBold: true
                    color: root.cLabel
                }
                QText {
                    x: 230
                    y: 176
                    width: parent.width - 230 - 32
                    text: root.navFlash !== ""
                          ? root.navFlash
                          : (!root.navHelper
                             ? "helper NDG absent  \u00b7  choix m\u00e9moris\u00e9"
                             : (root.navLive && root.navLive.mode !== undefined
                                ? "actif  \u00b7  guide : "
                                  + (root.navLive.native === 1
                                     ? "la voiture"
                                     : (root.navLive.owner === 111
                                        ? "Android Auto"
                                        : (root.navLive.phone === 1
                                           ? "le t\u00e9l\u00e9phone" : "personne")))
                                : "pr\u00eat  \u00b7  s'applique au branchement AA"))
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    color: root.navFlash !== "" ? root.cWarn
                           : (root.navHelper && root.navLive
                              && root.navLive.mode !== undefined) ? root.cAccent
                           : root.cSub
                }
                Row {
                    x: 32
                    y: 194
                    spacing: 10
                    Repeater {
                        model: [
                            { v: 0, t: "Usine", d: "le dernier d\u00e9marr\u00e9 gagne" },
                            { v: 1, t: "AA", d: "le GPS voiture s'efface" },
                            { v: 2, t: "Les deux", d: "personne ne coupe" },
                            { v: 3, t: "Voiture", d: "nav t\u00e9l\u00e9phone refus\u00e9e" }
                        ]
                        Rectangle {
                            width: 204
                            height: 54
                            radius: 12
                            color: root.navSet === modelData.v ? root.cChipSel : root.cChipBg
                            border.color: root.navSet === modelData.v ? root.cAccent
                                          : root.cChipBorder
                            border.width: 1
                            scale: navMouse.pressed ? 0.95 : 1.0
                            Behavior on scale {
                                NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                            }
                            QText {
                                x: 14
                                y: 8
                                width: 180
                                text: modelData.t
                                font.pixelSize: 18
                                textBold: true
                                elide: Text.ElideRight
                                color: root.cInk
                            }
                            QText {
                                x: 14
                                y: 32
                                width: 180
                                text: modelData.d
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                color: root.cSub
                            }
                            MouseArea {
                                id: navMouse
                                anchors.fill: parent
                                onClicked: if (root.serviceOk) root.postNavPrio(modelData.v)
                            }
                        }
                    }
                }

                // v7 : separateur marque entre PRIORITE NAVIGATION et AU DEMARRAGE
                Rectangle {
                    x: 32
                    y: 250
                    width: parent.width - 64
                    height: 2
                    color: root.cPillBorder
                }

                // v7 : mode wifi au demarrage (client / AP) — choix persistant,
                // applique au PROCHAIN boot par aa-boot.sh v7. Rien sur le moment.
                QText {
                    x: 32
                    y: 266
                    text: "AU D\u00c9MARRAGE"
                    font.pixelSize: 12
                    textBold: true
                    color: root.cLabel
                }
                Row {
                    x: 150
                    y: 256
                    spacing: 8
                    Rectangle {
                        width: 110
                        height: 36
                        radius: 8
                        color: root.bootMode === "client" ? root.cChipSel : root.cChipBg
                        border.color: root.bootMode === "client" ? root.cAccent
                                      : root.cChipBorder
                        border.width: 1
                        scale: bmClientMouse.pressed ? 0.95 : 1.0
                        Behavior on scale {
                            NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                        }
                        QText {
                            anchors.centerIn: parent
                            text: "Client"
                            font.pixelSize: 15
                            textBold: true
                            color: root.cInk
                        }
                        MouseArea {
                            id: bmClientMouse
                            anchors.fill: parent
                            onClicked: if (root.serviceOk) root.postBootmode("client")
                        }
                    }
                    Rectangle {
                        width: 80
                        height: 36
                        radius: 8
                        color: root.bootMode === "ap" ? root.cChipSel : root.cChipBg
                        border.color: root.bootMode === "ap" ? root.cAccent
                                      : root.cChipBorder
                        border.width: 1
                        scale: bmApMouse.pressed ? 0.95 : 1.0
                        Behavior on scale {
                            NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                        }
                        QText {
                            anchors.centerIn: parent
                            text: "AP"
                            font.pixelSize: 15
                            textBold: true
                            color: root.cInk
                        }
                        MouseArea {
                            id: bmApMouse
                            anchors.fill: parent
                            onClicked: if (root.serviceOk) root.postBootmode("ap")
                        }
                    }
                }
                QText {
                    x: 150 + 110 + 8 + 80 + 12
                    y: 266
                    width: parent.width - (150 + 110 + 8 + 80 + 12) - 32
                    text: root.bmFlash !== ""
                          ? root.bmFlash
                          : "\u00b7  " + (root.bootMode === "client"
                                         ? "client au prochain d\u00e9marrage"
                                         : "AP au prochain d\u00e9marrage")
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    color: root.bmFlash !== "" ? root.cWarn : root.cSub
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
                    label: root.applying
                          ? (root.apTarget === "on"
                             ? "Active l'AP\u2026" : "Arr\u00eate l'AP\u2026")
                          : (root.mode === "carplay" ? "\u00c9teindre l'AP" : "Activer l'AP")
                    primary: true
                    night: root.pageNight
                    busy: root.applying
                    busyOn: root.apTarget === "on"
                    buttonEnabled: root.serviceOk
                                   && (!root.applying || root.mode === "carplay")
                    onClicked: {
                        root.apTarget = (root.mode === "carplay") ? "off" : "on"
                        root.post(root.mode === "carplay"
                                  ? "/mode?value=client" : "/carplay/start")
                    }
                }
                WifiButton {
                    x: 246
                    y: 190
                    width: 160
                    height: 48
                    label: root.aaFlash !== ""
                          ? root.aaFlash
                          : (root.aaOn ? "Arr\u00eater AA" : "Forcer AA")
                    primary: true
                    night: root.pageNight
                    busy: root.aaBusy
                    busyOn: root.aaWant
                    // TEST navprio (27/12) : neutralisé pendant l'essai — le
                    // lancement/arrêt AA peut bousculer le helper NDG. Remettre
                    // navprioTestMode = false pour réactiver.
                    buttonEnabled: root.serviceOk && !root.aaBusy
                                   && !root.navprioTestMode
                    onClicked: root.aaOn ? root.postAaStop() : root.postAa()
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
                height: 388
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
                height: 362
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
                height: 388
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
        // Onglet Secours : terminal de secours local (écouteur 8094,
        // loopback uniquement — fonctionne sans aucun réseau).
        // =================================================================
        Item {
            visible: root.currentTab === 5
            width: parent.width
            height: parent.height

            // largeur colonne gauche : tout sauf la colonne droite (400)
            readonly property real lw: parent.width - 400

            // ---- console (mêmes couleurs que l'onglet Log) ---------------
            Rectangle {
                x: 0
                y: 166
                width: parent.lw
                height: 164
                radius: 12
                color: root.cConsoleBg
                border.color: root.cConsoleBorder
                border.width: 1

                ListView {
                    id: secConsoleView
                    property bool follow: true
                    anchors.fill: parent
                    anchors.margins: 12
                    clip: true
                    model: secLogModel
                    delegate: QText {
                        width: secConsoleView.width
                        text: line
                        font.pixelSize: 14
                        color: root.secLineColor(line)
                        wrapMode: Text.WrapAnywhere
                    }
                    onContentYChanged: follow = atYEnd
                    onCountChanged: {
                        if (follow) positionViewAtEnd()
                        else root.secNewLines = root.secNewLines + 1
                    }
                    onAtYEndChanged: if (atYEnd) root.secNewLines = 0
                    Component.onCompleted: positionViewAtEnd()
                }

                // puce : nouvelles lignes arrivées pendant une lecture plus haut
                Rectangle {
                    visible: !secConsoleView.atYEnd && root.secNewLines > 0
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    width: secPuceText.width + 30
                    height: 28
                    radius: 14
                    color: root.cAccent
                    QText {
                        id: secPuceText
                        anchors.centerIn: parent
                        text: "\u2193 " + root.secNewLines + " nouvelles lignes"
                        font.pixelSize: 13
                        color: "#FFFFFF"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.secNewLines = 0
                            secConsoleView.positionViewAtEnd()
                        }
                    }
                }
            }

            // ---- barre de saisie + Exécuter/STOP ----------------------------
            // v1.4.6 : panoramique (glisser = revoir le debut d'une commande
            // longue), curseur fin pose au caractere, tap = position au doigt.
            Rectangle {
                id: secInputBar
                x: 0
                y: 334
                width: parent.lw - 560
                height: 44
                radius: 10
                color: root.cFieldBg
                border.color: root.cPillBorder
                border.width: 1
                clip: true

                QText {
                    x: 16 - root.secViewOffset
                    anchors.verticalCenter: parent.verticalCenter
                    text: ">"
                    font.pixelSize: 18
                    color: root.cAccent
                }
                QText {
                    x: 40 - root.secViewOffset
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(parent.width - 56,
                                    secInputMetrics.implicitWidth + 12)
                    text: root.secInput === "" ? " " : root.secInput
                    font.pixelSize: 18
                    color: root.cInk
                }
                QText {
                    id: secInputMetrics
                    visible: false
                    text: root.secInput
                    font.pixelSize: 18
                }
                QText {
                    id: secCursorMetrics
                    visible: false
                    text: root.secInput.substring(0, root.secCursorPos)
                    font.pixelSize: 18
                }
                QText {
                    id: secProbe
                    visible: false
                    font.pixelSize: 18
                    text: ""
                }
                Rectangle {
                    x: 44 + secCursorMetrics.width - root.secViewOffset
                    width: 3
                    height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.cAccent
                    visible: x >= 42 && x <= secInputBar.width - 5
                }
                MouseArea {
                    anchors.fill: parent
                    property real dragStartOffset: 0
                    property real dragStartX: 0
                    property bool wasDrag: false
                    onPressed: {
                        dragStartOffset = root.secViewOffset
                        dragStartX = mouse.x
                        wasDrag = false
                    }
                    onPositionChanged: {
                        var d = mouse.x - dragStartX
                        if (Math.abs(d) > 6) wasDrag = true
                        if (!wasDrag) return
                        var vis = secInputBar.width - 70
                        var maxOff = Math.max(0, secInputMetrics.width - vis)
                        root.secViewOffset = Math.max(0, Math.min(maxOff,
                                dragStartOffset - d))
                    }
                    onClicked: {
                        if (wasDrag) return
                        // tap : place le curseur au caractere vise (sonde lineaire)
                        var target = mouse.x - 44 + root.secViewOffset
                        if (target < 0) { root.secCursorPos = 0; return }
                        var n = root.secInput.length, i = 0
                        while (i < n) {
                            secProbe.text = root.secInput.substring(0, i + 1)
                            if (secProbe.width >= target) { i++; break }
                            i++
                        }
                        root.secCursorPos = i
                    }
                }
            }

            WifiButton {
                x: parent.lw - 552
                y: 334
                width: 100
                height: 44
                label: root.secHistoryOpen ? "Fermer" : "Historique"
                night: root.pageNight
                buttonEnabled: !root.secBusy
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    root.secHistoryOpen = !root.secHistoryOpen
                }
            }

            WifiButton {
                x: parent.lw - 444
                y: 334
                width: 180
                height: 44
                label: root.secBusy ? "STOP"
                     : (root.secExecConfirm ? "Confirmer ?" : "Exécuter")
                primary: true
                night: root.pageNight
                buttonEnabled: root.secBusy || root.secInput !== ""
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    if (root.secBusy) root.secStop()
                    else root.secExec()
                }
            }

            WifiButton {
                x: parent.lw - 256
                y: 334
                width: 160
                height: 44
                label: "Effacer"
                night: root.pageNight
                buttonEnabled: root.secInput !== "" && !root.secBusy
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    root.secInput = ""
                    root.secCursorPos = 0
                    root.secViewOffset = 0
                }
            }

            // ---- clavier (composant existant, source unique kbRows) --------
            Column {
                x: 0
                y: 382
                spacing: 6

                Repeater {
                    model: root.kbRows
                    delegate: Row {
                        spacing: 6
                        property var rowKeys: modelData
                        Repeater {
                            model: modelData
                            delegate: Rectangle {
                                width: root.secKeyW(rowKeys, modelData)
                                height: 40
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
                                        if (modelData === "MORE") return "=\\<"
                                        return (root.kbShift && modelData !== modelData.toUpperCase())
                                               ? modelData.toUpperCase() : modelData
                                    }
                                    font.pixelSize: ConstantModel.FONT_SIZE_18
                                    color: root.cInk
                                }

                                MouseArea {
                                    id: keyMouse
                                    anchors.fill: parent
                                    onPressed: {
                                        root.secKey(modelData)
                                        if (modelData === "BKSP")
                                            secBkspSlow.restart()
                                    }
                                    onReleased: {
                                        if (modelData === "BKSP") {
                                            secBkspSlow.stop()
                                            secBkspFast.stop()
                                        }
                                    }
                                    onCanceled: {
                                        secBkspSlow.stop()
                                        secBkspFast.stop()
                                    }
                                }
                                Timer {
                                    id: secBkspSlow
                                    interval: 400
                                    repeat: false
                                    onTriggered: secBkspFast.start()
                                }
                                Timer {
                                    id: secBkspFast
                                    interval: 110
                                    repeat: true
                                    onTriggered: root.secKey("BKSP")
                                }
                            }
                        }
                    }
                }
            }

            // ---- panneau historique (rappel, équivalent flèches haut/bas) --
            Rectangle {
                visible: root.secHistoryOpen
                x: 720
                y: 382
                width: Math.max(240, Math.min(parent.lw - 730, 520))
                height: 224
                radius: 10
                z: 5
                color: root.cCard
                border.color: root.cAccent
                border.width: 2

                QText {
                    x: 14
                    y: 10
                    text: "Historique (10)"
                    font.pixelSize: 14
                    textBold: true
                    color: root.cInk
                }

                ListView {
                    id: secHistoryView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 38
                    clip: true
                    spacing: 2
                    model: secHistoryModel
                    delegate: Rectangle {
                        width: secHistoryView.width
                        height: 34
                        radius: 6
                        color: histMouse.pressed ? root.cRowPress : root.cChipBg
                        border.color: root.cChipBorder
                        border.width: 1

                        Rectangle {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            color: kind === "preset" ? root.cAccent : "#8A9199"
                        }
                        QText {
                            x: 28
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 110
                            text: cmd
                            font.pixelSize: 13
                            color: root.cInk
                        }
                        QText {
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: time
                            font.pixelSize: 11
                            color: root.cLabel
                        }
                        MouseArea {
                            id: histMouse
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                root.secInput = cmd
                                root.secCursorPos = cmd.length
                                root.secViewOffset = 0
                                root.secHistoryOpen = false
                            }
                        }
                    }
                }
            }

            // ---- barre Reconnexion (où rebrancher le PC) --------------------
            Rectangle {
                x: 720
                y: 566
                width: Math.max(320, parent.lw - 730)
                height: 40
                radius: 10
                z: 2
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText {
                    x: 14
                    y: 3
                    text: "Reconnexion"
                    font.pixelSize: 12
                    textBold: true
                    color: root.cAccent
                }
                QText {
                    x: 14
                    y: 21
                    width: parent.width - 120
                    text: "Client : "
                          + root.secElide(root.secStatus.client_ssid, 14)
                          + " \u00b7 "
                          + (root.secStatus.client_ip || "sans IP")
                          + "      AP : "
                          + root.secElide(root.secStatus.ap_ssid, 12)
                          + " \u00b7 "
                          + (root.secStatus.ap_ip || "inactif")
                    font.pixelSize: 12
                    color: root.cSub
                }
                QText {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: 21
                    text: "ssh -p " + (root.secStatus.ssh_port || 2222)
                    font.pixelSize: 12
                    color: root.cSub
                }
            }

            // ---- carte Secours (écouteur, backups, dernier verdict) --------
            Rectangle {
                x: parent.lw + 20
                y: 150
                width: 380
                height: 104
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText {
                    x: 14
                    y: 10
                    text: "Secours"
                    font.pixelSize: 14
                    color: root.cLabel
                }
                Rectangle {
                    x: 82
                    y: 16
                    width: 12
                    height: 12
                    radius: 6
                    color: root.secStatus.listener === true ? "#66BB6A" : root.cErr
                }
                QText {
                    x: 14
                    y: 34
                    text: root.secStatus.listener === true
                          ? "\u00c9couteur : actif" : "\u00c9couteur : injoignable"
                    font.pixelSize: 16
                    textBold: true
                    color: root.cInk
                }
                QText {
                    x: 14
                    y: 58
                    text: "127.0.0.1:8094 \u00b7 loopback \u00b7 "
                          + (root.secStatus.backups || 0) + " backups"
                    font.pixelSize: 12
                    color: root.cSub
                }
                QText {
                    x: 14
                    y: 78
                    text: "Derni\u00e8re action : "
                          + (root.secStatus.last === undefined
                             || root.secStatus.last === "none"
                             ? "aucune"
                             : (root.secStatus.last === "OK" ? "OK" : "\u00c9CHEC"))
                    font.pixelSize: 12
                    color: root.secStatus.last === "ECHEC" ? root.cErr : root.cSub
                }
            }

            // ---- box préréglages : 16 boutons, 2 colonnes --------------------
            Rectangle {
                id: secPresetsBox
                x: parent.lw + 20
                y: 262
                width: 380
                height: 350
                radius: 12
                color: root.cCard
                border.color: root.cCardBorder
                border.width: 1

                QText {
                    x: 14
                    y: 8
                    text: "Pr\u00e9r\u00e9glages (r\u00e9parer sans clavier)"
                    font.pixelSize: 14
                    color: root.cLabel
                }

                Repeater {
                    model: root.secPresets
                    delegate: Rectangle {
                        x: (index % 2) === 0 ? 8 : 192
                        y: 32 + Math.floor(index / 2) * 34
                        width: 180
                        height: 30
                        radius: 7
                        color: presetMouse.pressed ? root.cKeyPress : root.cChipBg
                        border.color: modelData.kind === 0 ? root.cAccent
                                    : modelData.kind === 1 ? root.cWarn : root.cErr
                        border.width: 1

                        QText {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 12
                            color: root.cInk
                        }
                        MouseArea {
                            id: presetMouse
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                if (root.secMenu === modelData.id) {
                                    root.secMenu = ""
                                    root.secConfirmId = ""
                                } else {
                                    root.secMenu = modelData.id
                                    root.secConfirmId = ""
                                }
                            }
                        }
                    }
                }

                // ---- slots personnalisés : 4 emplacements programmables -----
                // Programmation : taper la commande dans la ligne du terminal,
                // ouvrir la bulle d'un slot, « Écraser (ligne) ».
                // À vos risques et périls : la commande tourne en root.
                QText {
                    x: 8
                    y: 307
                    text: "Personnalis\u00e9s \u2014 \u00e0 vos risques et p\u00e9rils"
                    font.pixelSize: 10
                    color: root.cLabel
                }
                Repeater {
                    model: 4
                    delegate: Rectangle {
                        property var entry: root.secCustom[index] || null
                        readonly property bool set: entry && entry.cmd !== ""
                        x: 8 + index * 89
                        y: 322
                        width: 86
                        height: 26
                        radius: 7
                        color: slotMouse.pressed ? root.cKeyPress : root.cChipBg
                        border.color: set ? root.cWarn : root.cChipBorder
                        border.width: 1

                        QText {
                            anchors.centerIn: parent
                            text: "Slot " + (index + 1)
                            font.pixelSize: 11
                            color: root.cInk
                        }
                        MouseArea {
                            id: slotMouse
                            anchors.fill: parent
                            onClicked: {
                                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                                root.secMenu = "slot" + (index + 1)
                                root.secConfirmId = ""
                            }
                        }
                    }
                }

                // ---- menu déroulant du préréglage sélectionné ---------------
                Rectangle {
                    id: secMenuPanel
                    visible: root.secMenu !== ""
                    readonly property var p: root.secPresetById(root.secMenu)
                    readonly property bool isSlot: root.secMenu.indexOf("slot") === 0
                    readonly property var slotEntry: {
                        if (!isSlot) return null
                        for (var i = 0; i < root.secCustom.length; i++)
                            if (root.secCustom[i].id === root.secMenu)
                                return root.secCustom[i]
                        return null
                    }
                    x: 8
                    y: 60
                    width: 364
                    height: isSlot ? 250 : 196
                    radius: 10
                    z: 5
                    color: root.cCard
                    border.color: root.cAccent
                    border.width: 2

                    QText {
                        x: 14
                        y: 10
                        text: secMenuPanel.isSlot
                              ? (secMenuPanel.slotEntry ? secMenuPanel.slotEntry.label : root.secMenu)
                              : (secMenuPanel.p ? secMenuPanel.p.label : "")
                        font.pixelSize: 15
                        textBold: true
                        color: root.cInk
                    }
                    QText {
                        x: 14
                        y: 34
                        width: 336
                        text: secMenuPanel.isSlot
                              ? "Commande personnalis\u00e9e \u2014 \u00e0 vos risques et p\u00e9rils (root, timeout 10 s)."
                              : (secMenuPanel.p ? secMenuPanel.p.desc : "")
                        font.pixelSize: 12
                        wrapMode: Text.WrapAnywhere
                        color: root.cSub
                    }
                    Rectangle {
                        x: 14
                        y: 82
                        width: 336
                        height: 44
                        radius: 6
                        color: root.cFieldBg
                        border.color: root.cChipBorder
                        border.width: 1
                        QText {
                            anchors.fill: parent
                            anchors.margins: 6
                            text: secMenuPanel.isSlot
                                  ? ((secMenuPanel.slotEntry
                                      && secMenuPanel.slotEntry.cmd !== "")
                                     ? secMenuPanel.slotEntry.cmd
                                     : "(vide \u2014 tape la commande dans la ligne du terminal, puis \u00c9craser)")
                                  : (secMenuPanel.p ? secMenuPanel.p.seq : "")
                            font.pixelSize: 11
                            wrapMode: Text.WrapAnywhere
                            color: root.cInk
                        }
                    }
                    WifiButton {
                        x: 14
                        y: 136
                        width: 150
                        height: 44
                        label: secMenuPanel.isSlot
                               ? (root.secConfirmId === root.secMenu
                                  ? "Confirmer ?" : "Lancer")
                               : (secMenuPanel.p && secMenuPanel.p.kind > 0
                                  ? (root.secConfirmId === secMenuPanel.p.id
                                     ? "Confirmer ?" : "Lancer")
                                  : "Lancer")
                        primary: true
                        night: root.pageNight
                        buttonEnabled: secMenuPanel.isSlot
                                       ? (secMenuPanel.slotEntry
                                          && secMenuPanel.slotEntry.cmd !== ""
                                          && !root.secBusy)
                                       : !root.secBusy
                        onClicked: {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            root.secAction()
                        }
                    }
                    WifiButton {
                        visible: secMenuPanel.isSlot
                        x: 192
                        y: 136
                        width: 158
                        height: 44
                        label: "\u00c9craser (ligne)"
                        night: root.pageNight
                        buttonEnabled: root.secInput !== ""
                        onClicked: {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            root.secSlotSave(root.secMenu)
                        }
                    }
                    WifiButton {
                        visible: secMenuPanel.isSlot
                        x: 14
                        y: 192
                        width: 166
                        height: 44
                        label: "Vider"
                        night: root.pageNight
                        buttonEnabled: secMenuPanel.slotEntry
                                       && secMenuPanel.slotEntry.cmd !== ""
                        onClicked: {
                            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                            root.secSlotClear(root.secMenu)
                        }
                    }
                    WifiButton {
                        visible: secMenuPanel.isSlot
                        x: 192
                        y: 192
                        width: 158
                        height: 44
                        label: "Fermer"
                        night: root.pageNight
                        onClicked: {
                            root.secMenu = ""
                            root.secConfirmId = ""
                        }
                    }
                    WifiButton {
                        visible: !secMenuPanel.isSlot
                        x: 174
                        y: 136
                        width: 90
                        height: 44
                        label: "Fermer"
                        night: root.pageNight
                        onClicked: {
                            root.secMenu = ""
                            root.secConfirmId = ""
                        }
                    }
                    QText {
                        x: 272
                        y: 148
                        width: 88
                        text: secMenuPanel.p && secMenuPanel.p.kind > 0
                               ? "photo auto avant action" : ""
                        font.pixelSize: 10
                        wrapMode: Text.WrapAnywhere
                        color: root.cLabel
                    }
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

                property var rows: root.kbRows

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
                                            || modelData === "MORE"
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
                                            if (modelData === "MORE") return "=\\<"
                                            return (root.kbShift && modelData !== modelData.toUpperCase())
                                                   ? modelData.toUpperCase() : modelData
                                        }
                                        font.pixelSize: ConstantModel.FONT_SIZE_18
                                        color: root.cInk
                                    }

                                    MouseArea {
                                        id: keyMouse
                                        anchors.fill: parent
                                        onPressed: {
                                            root.kbKey(modelData)
                                            pskField.forceActiveFocus()
                                            if (modelData === "BKSP")
                                                dlgBkspSlow.restart()
                                        }
                                        onReleased: {
                                            if (modelData === "BKSP") {
                                                dlgBkspSlow.stop()
                                                dlgBkspFast.stop()
                                            }
                                        }
                                        onCanceled: {
                                            dlgBkspSlow.stop()
                                            dlgBkspFast.stop()
                                        }
                                    }
                                    Timer {
                                        id: dlgBkspSlow
                                        interval: 400
                                        repeat: false
                                        onTriggered: dlgBkspFast.start()
                                    }
                                    Timer {
                                        id: dlgBkspFast
                                        interval: 110
                                        repeat: true
                                        onTriggered: root.kbKey("BKSP")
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
    ListModel { id: secLogModel }
    ListModel { id: secHistoryModel }
}
