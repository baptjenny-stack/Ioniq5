import QtQuick                  2.2
import HMIEVENTS                        1.0
import AppHome_Enum                     1.0
import "../component/common"
import "../component/battmon"

Rectangle {
    /******************************************************************************
      ID
      *****************************************************************************/
    id: root

    /******************************************************************************
      Properties
      *****************************************************************************/
    width:  DEVICE_WIDTH
    height: DEVICE_HEIGHT

    property var current_loader: loader_1
    property bool isDrawed: false
    property bool isFullMode: AppHomeModel.isFullMode
    property bool isFullModeforSS: AppHomeModel.isFullModeforSS
    property bool btnEnable: true
    property int animationDuration: 200
    property bool isShowingOSD: loader_3.sourceComponent !== null? loader_3.item !== null? loader_3.item.isShowingOSD : false : false
    property int currentScreen: -1

    onIsShowingOSDChanged: {
        if (isShowingOSD) {
            loader_3.z = 10
        }
        else {
            loader_3.z = 0
        }
    }

    /* ***************************************************************** */
    /* Base screen Management                                            */
    /* ***************************************************************** */
    /* Common screen Loader */
    function screen_Transition()
    {
        isDrawed = false
        console.log("[3] SCREEN_STATE: START DRAW")
        current_loader.sourceComponent = null
        loader_1.objectName = ""
        loader_2.objectName = ""
        current_loader.objectName = "ldCurrentLoader"
        current_loader.sourceComponent = screenNext
    }

    function switch_current_loader(from, to)
    {
        if ( from.item !== null ) {
            from.item.visible = false
            from.sourceComponent = null
        }
        if ( to.item !== null ) {
            to.item.visible = true
        }
        current_loader = from;
        isDrawed = true
//        timerHidePopup.start()
        console.log("[3] SCREEN_STATE: DRAW FINISHED")
    }

    Loader {
        id: loader_1
        onLoaded: {
            switch_current_loader( loader_2, loader_1 );
        }
    }

    Loader {
        id: loader_2
        onLoaded: {
            switch_current_loader( loader_1, loader_2 );
        }
    }

    //AW background
    Rectangle {
        x: AppHomeModel.usingRHD ? (isFullMode ? -640:0) : (isFullMode ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)
        y: 0
        width: 640
        height: 720
        visible: !AppHomeModel.screenNotSupportSS
        color: "#000000"
    }

    // AW Placeholder for asynchronous booting.
    Component {
        id: compAWDummy
        Q_ThemeImage {
            anchors.fill: parent
            id:  bgAwDummy
            themeSource: "image://AppHomeScreen/split/split_bg_screen.png"
            visible: !AppHomeModel.screenNotSupportSS && loader_3.status != Loader.Ready
            Q_ThemeImage {
                id: loadingImage
                width: 117
                height: 117
                anchors.top : parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: 207
                property int index: 0
                NumberAnimation on index{
                    running: loadingImage.visible
                    loops: Animation.Infinite
                    duration : defineModel.img_loading.length * 33
                    easing.type: Easing.Linear
                    from: 0
                    to: defineModel.img_loading.length - 1
                }
                themeSource: defineModel.img_loading[index]
            }

            QText {
                id: idLabel
                width: 572
                anchors.verticalCenter: loadingImage.bottom
                anchors.verticalCenterOffset: 55
                anchors.horizontalCenter: parent.horizontalCenter
                text: AppHomeModel.language != -1 ? TranslationsModel.STR_HOME_WIDGET_PREPARING : TranslationsModel.STR_HOME_WIDGET_PREPARING // to refresh when language changed.
                font.pixelSize: 42
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Loader {
        x: AppHomeModel.usingRHD ? (AppHomeModel.isFullModeforSS ? -640:0) : ((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)
        y: 90
        width: 640
        height: 630
        sourceComponent:  !AppHomeModel.screenNotSupportSS && loader_3.status != Loader.Ready ? compAWDummy : undefined
    }

    // Loader for AW
    Loader {
        id: loader_3
        x: AppHomeModel.usingRHD ? (AppHomeModel.isFullModeforSS ? -640:0) : ((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)
        y: 0
        width: 640
        height: 720
        visible: AppHomeModel.visibleSS
        sourceComponent: AWComponent
        asynchronous: true

        Behavior on x {
            enabled: AppHomeModel.hasAnimation && AppHomeModel.isTouchSSBtn
            NumberAnimation {
                id: animator
                duration: animationDuration
                easing.type: Easing.OutQuad
                onRunningChanged: {
                    if (!running) {
//                        AppHomeModel.isFullMode = isFullModeforSS
                        timerAfterAnimatorStop.restart()
                        AppHomeModel.isTouchSSBtn =false
                    } else {
//                        if (!loader_3.visible)
//                            loader_3.visible = true
//                        if(AppHomeModel.screenNotSupportSS){
//                            if (loader_3.visible) {
//                                loader_3.visible = false
//                            }
//                        }
                    }
                }
            }
        }
        onXChanged: {
//            loader_3.visible = !(AppHomeModel.screenNotSupportSS || isFullModeforSS && loader_3.x === DEVICE_WIDTH)
//            AppHomeModel.notifyScreenStatus((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? 1:0)
        }

//        onVisibleChanged: {
//            if(!AppHomeModel.isAtOtherApp)
//            {
//                console.log("[3] SS visible change: " + visible)
//                AppHomeModel.notifyScreenStatus(visible ? 1:0)
//            }
//        }
        Connections {
            target: AppHomeModel
            onSwitchToOtherApp: {
                if(animator.running)
                {
                    console.log("[3] SS X: ", loader_3.x)
                    console.log("[3] TB X: ", AppHomeModel.usingRHD ? (AppHomeModel.isFullModeforSS ? -640:0) : ((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH))
                    if (loader_3.x !== (AppHomeModel.usingRHD ? (AppHomeModel.isFullModeforSS ? -640:0) : ((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)))
                    {

                        AppHomeModel.hasAnimation = false
                        loader_3.x = 1920;
                        loader_3.x = Qt.binding(function() {return AppHomeModel.usingRHD ? (AppHomeModel.isFullModeforSS ? -640:0) : ((AppHomeModel.isFullModeforSS || AppHomeModel.screenNotSupportSS) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH)})
                        AppHomeModel.hasAnimation = true
                    }
                }
            }
        }
    }

    Timer {
        id: timerAfterAnimatorStop
        interval: 20
        onTriggered: {
            AppHomeModel.isFullMode = isFullModeforSS
        }
    }
    MouseArea{
            id: recSplit
            anchors.right: parent.right
            visible: splitBtn.visible
            width: 71
            height: 185
            y: 313
            onPressed: {
            }
    }

    Item{
        id: idContent
        anchors
        {
            top: parent.top
            topMargin: ConstantModel.MENU_BAR_Y
            left: parent.left
        }
        width: parent.width
        height: ConstantModel.CONTENT_WITH_MENUBAR_AREA_HEIGHT
    }

    QButton {
        id: splitBtn
        visible: !(loader_3.item != undefined && loader_3.item.isShowingOSD ) && (AppHomeModel.isWideScr &&(AppHomeModel.isAtMediaGate|| (!AppHomeModel.screenNotSupportSS
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_WIDGETS_ADVANCED
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_MENUS
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_EDIT_HOMELAYOUT
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_INFOMATION
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_ALL_MENUS_REARRANGE_ADVANCED
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_SUBMENU_SETUP
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_HOME_SCREEN
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVER_TALK
                                                                         && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_MANUAL_DRIVING_INFO)))
        enabled: !AppHomeModel.sosStatus
        usingBeepSound: true
        anchors.right: idContent.right
        anchors.verticalCenter: idContent.verticalCenter
        iconWidth: 71
        icons: !AppHomeModel.isFullMode? [defineModel.split_btn_on_n, defineModel.split_btn_on_n, defineModel.split_btn_on_p, defineModel.split_btn_on_d]
                                       : [defineModel.split_btn_off_n, defineModel.split_btn_off_n, defineModel.split_btn_off_p, defineModel.split_btn_off_d]
        onReleased: {
            if (!delaySplitScreen.running)
            {
                AppHomeModel.isTouchSSBtn = true
                if(!AppHomeModel.isFullModeforSS){
                    btnEnable = false;
                    delaySplitScreen.restart()
                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                    AppHomeModel.isFullMode = !AppHomeModel.isFullMode
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                }
                else
                {
                    btnEnable = false;
                    delaySplitScreen.restart()
                    AppHomeModel.isFullModeforSS = !AppHomeModel.isFullModeforSS
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_HOME_CLICK_SPLIT_BUTTON)
                }

                if(AppHomeModel.optMenuAnimation)
                {
                    console.log("[3] Request hide opt menu")
                    AppHomeModel.optMenuAnimation = false
                }
            }
        }

        Timer{
            id: delaySplitScreen
            interval: animationDuration
            running: false
            repeat: false
            onTriggered: {
                btnEnable = true
                AppHomeModel.isTouchSSBtn= false
//                AppHomeModel.isFullMode = isFullModeforSS
            }
        }
    }

    Item {
        anchors.fill: splitBtn
        visible: !btnEnable
        MouseArea {
            anchors.fill: parent
            onPressed: {
                console.log("[3] Click SS button when SS's Animation is running")
            }
        }
    }

    // Loader for Status bar
    Loader {
        id: loader_4
        z: 2
        width:  if(AppHomeModel.isWideScr) {
                    return DEVICE_WIDTH
                } else {
                    return ConstantModel.SCREEN_WIDTH
                }
        height: 90
        sourceComponent: STComponent
        visible: AppHomeModel.showStatusbar && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_LOADING
        x: AppHomeModel.isAtMediaGate? 0 : (currentScreen != HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED ? 0 : (AppHomeModel.isWideScr? Math.max(0, 1920 - AppHomeModel.homeMainContentX) : Math.max(0, 1280 - AppHomeModel.homeMainContentX)))
    }

    // WiFi status icons - AP in service / client connected with IP (wifi chantier 20261219)
    Item {
        id: wifiStatusOverlay
        z: 2
        width:  if(AppHomeModel.isWideScr) {
                    return DEVICE_WIDTH
                } else {
                    return ConstantModel.SCREEN_WIDTH
                }
        height: 90
        x: AppHomeModel.isAtMediaGate? 0 : (currentScreen != HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED ? 0 : (AppHomeModel.isWideScr? Math.max(0, 1920 - AppHomeModel.homeMainContentX) : Math.max(0, 1280 - AppHomeModel.homeMainContentX)))
        visible: AppHomeModel.showStatusbar && AppHomeModel.currentScreen !== HMIEVENTS.EVT_GOTO_SCREEN_LOADING

        property bool wifiApActive: false
        property bool wifiClientUp: false
        property int wifiRssi: 0            // v3 : dBm du client (0 = inconnu)

        // v2 : les icones wifi se calent a GAUCHE du groupe natif visible
        // (rune B, bluetooth connecte, LIVE) au lieu d'une marge fixe.
        // Le 19/12 la marge 114 avait ete mesuree bluetooth eteint : des
        // que l'IVI affiche ses icones bluetooth, le groupe natif grandit
        // vers la gauche et chevauchait nos icones. On mesure donc, dans
        // la barre chargee (loader_4), le bord gauche de l'element natif
        // visible le plus a gauche dans la zone droite (x > largeur-420 :
        // horloge ~x985-1135 et date ~x1222-1466 exclues), et on s'ancre
        // 7 px avant, l'ecart LIVE<->B mesure au chantier.
        // clusterLeftX = -1 (rien trouve / barre pas chargee) => repli sur
        // la marge historique 114, comportement identique a l'actuel.
        property real clusterLeftX: -1

        function scanCluster() {
            var bar = loader_4.item
            if (bar === null || bar === undefined) { clusterLeftX = -1; return }
            var best = -1
            var stack = [bar]
            while (stack.length > 0) {
                var it = stack.pop()
                if (it === null || it === undefined) continue
                if (it.visible === false || it.opacity === 0) continue
                var kids = it.children
                for (var i = 0; i < kids.length; i++) stack.push(kids[i])
                if (it.item !== undefined && it.item !== null) stack.push(it.item)  // Loaders imbriques
                if (it === bar) continue
                if (kids.length > 0) continue          // conteneurs : mesures aux feuilles
                if (!(it.width > 1 && it.height > 1)) continue
                var p = it.mapToItem(bar, 0, 0)
                if (p.x < bar.width - 420) continue    // hors zone droite
                if (p.x > bar.width - 40) continue     // pathologique : jamais colle au bord
                if (p.y > bar.height - 4) continue
                if (best < 0 || p.x < best) best = p.x
            }
            clusterLeftX = best
        }

        function refreshWifiStatus() {
            var xhr = new XMLHttpRequest()
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        try {
                            var d = JSON.parse(xhr.responseText)
                            wifiApActive = d.ap_active === true
                            wifiClientUp = (d.mode === "client")
                                           && (typeof d.ip === "string") && d.ip !== ""
                                           && d.ip !== "0.0.0.0"
                            wifiRssi = (typeof d.signal === "number") ? Math.round(d.signal) : 0
                        } catch (e) {
                            wifiApActive = false
                            wifiClientUp = false
                        }
                    }
                }
            }
            xhr.open("GET", "file:///rw_data/wifi/status.json")
            xhr.send()
        }

        Timer {
            interval: 3000
            running: wifiStatusOverlay.visible
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                wifiStatusOverlay.refreshWifiStatus()
                wifiStatusOverlay.scanCluster()
            }
        }

        // marge droite dynamique : 7 px a gauche du bord gauche du groupe
        // natif mesure ; repli 114 si la barre n'a pas pu etre lue
        readonly property real rightShift: clusterLeftX > 0
                                           ? width - clusterLeftX + 7
                                           : 114

        Image {
            source: "file:///app/share/AppHomeScreen/wifi/wifi_icon_AP.png"
            visible: wifiStatusOverlay.wifiApActive
            width: 46
            height: 46
            anchors.right: parent.right
            anchors.rightMargin: wifiStatusOverlay.rightShift
            anchors.verticalCenter: parent.verticalCenter
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        // v3 : icone client dynamique — elevant 4 arcs dessine en Canvas, la
        // force suit le RSSI du status.json ("signal", deja lu toutes les 3 s).
        // Seuils : >-50 = 4 arcs, >-60 = 3, >-70 = 2, >-80 = 1, <=-80 = 0
        // (contour seul) — l'icone reste affichee des que le client est
        // connecte, meme ultra-faible. Couleur teal = celle des icones AP.
        Canvas {
            id: wifiClientFan
            visible: wifiStatusOverlay.wifiClientUp && !wifiStatusOverlay.wifiApActive
            width: 46; height: 46
            anchors.right: parent.right
            anchors.rightMargin: wifiStatusOverlay.rightShift
            anchors.verticalCenter: parent.verticalCenter
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var s = wifiStatusOverlay.wifiRssi
                var lit = 0
                if (s > -50)      lit = 4
                else if (s > -60) lit = 3
                else if (s > -70) lit = 2
                else if (s > -80) lit = 1
                var cx = width / 2, by = height - 6
                var radii = [33, 26, 19, 12]   // du plus externe au plus interne
                for (var i = 0; i < radii.length; i++) {
                    var r = radii[i]
                    ctx.beginPath()
                    ctx.arc(cx, by, r, Math.PI * 1.25, Math.PI * 1.75, false)
                    ctx.strokeStyle = (i >= radii.length - lit) ? "#22C8CD" : "#3A4750"
                    ctx.lineWidth = (i >= radii.length - lit) ? 4.5 : 3.5
                    ctx.stroke()
                }
                ctx.beginPath()
                ctx.arc(cx, by, 4.5, 0, Math.PI * 2)
                ctx.fillStyle = "#22C8CD"
                ctx.fill()
            }
            Component.onCompleted: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            Connections { target: wifiStatusOverlay; onWifiRssiChanged: wifiClientFan.requestPaint() }
        }

        // DC charge power - gradient orange/red, font of the date (chantier 20261219)
        // centre entre la fin de la date (x1466) et le bord gauche de l'icone
        // wifi — v2 : suit le decalage dynamique de l'icone wifi (x1760 si
        // groupe natif non mesure, sinon clusterLeftX - 53)
        Canvas {
            id: dcPowerLabel
            width: 300
            height: 90
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: ((1466 + (wifiStatusOverlay.clusterLeftX > 0 ? wifiStatusOverlay.clusterLeftX - 53 : 1760)) / 2) - (wifiStatusOverlay.width / 2)
            anchors.verticalCenter: parent.verticalCenter
            visible: BattMon.chgDC && BattMon.chargeValid && BattMon.chargeKw > 0
            property real phase: 0
            Timer {
                interval: 50
                running: dcPowerLabel.visible
                repeat: true
                onTriggered: {
                    dcPowerLabel.phase = (dcPowerLabel.phase + 4) % 1000000
                    dcPowerLabel.requestPaint()
                }
            }
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var kw = Math.round(BattMon.chargeKw) + " kW"
                var pre = "DC "
                ctx.textBaseline = "alphabetic"
                ctx.font = "32px sans-serif"
                var wDc = ctx.measureText(pre).width
                ctx.font = "46px sans-serif"
                var wKw = ctx.measureText(kw).width
                var x0 = (width - (wDc + wKw)) / 2
                var tw2 = wDc + wKw
                var p = phase % tw2
                var grad = ctx.createLinearGradient(x0 - tw2 + p, 22, x0 + tw2 + p, 64) // vague diagonale defilante (periode tw2, bouclage sans saut)
                grad.addColorStop(0, "#FF9500")
                grad.addColorStop(0.25, "#E02A2A")
                grad.addColorStop(0.5, "#FF9500")
                grad.addColorStop(0.75, "#E02A2A")
                grad.addColorStop(1, "#FF9500")
                ctx.fillStyle = grad
                ctx.font = "32px sans-serif"
                ctx.fillText(pre, x0, 59)
                ctx.font = "46px sans-serif"
                ctx.fillText(kw, x0 + wDc, 59)
            }
            Component.onCompleted: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            Connections {
                target: BattMon
                onChargeKwChanged: dcPowerLabel.requestPaint()
                onChgDCChanged: dcPowerLabel.requestPaint()
            }
        }
    }

//    //Loader for widget
//    Loader {
//        id: loader_5
//        visible: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_MAIN_HOME_SCREEN) && AppHomeModel.screenNotSupportSS
//        width: DEVICE_WIDTH
//        height: DEVICE_HEIGHT
//    }

    //Loader for EV Navi widget
//    Loader {
//        id: loader_6
//        x: 15
//        y: 189
//        visible: AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_EV_MAIN
//        width: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ?939:619
//        height: 324
//        source: typeof AppPHEVModel === 'undefined' ? "" : "../PHEV/components/subcomponent/ev/MainScreen/QHMI_EV_MainScreenStationMap.qml"
//    }

    Item {
        id: statusBarLeftCopy
        z: 3
        width: (AppHomeModel.currentScreen === HMIEVENTS.EVT_GOTO_SCREEN_WIDE_ADVANCED)? (AppHomeModel.userProVariantFlg? 180 + 75 : 0) : (AppHomeModel.isWideScr? 384 : 348)
        height: 90
        MouseArea {
            id: mouseClickOutside
            anchors.fill: parent
            propagateComposedEvents: true
            onPressed: {
                mouse.accepted = false
                if(AppHomeModel.optMenuAnimation){
                    console.log("[3] Request hide opt menu")
                    AppHomeModel.optMenuAnimation = false
                }
            }
            onClicked: {
                mouse.accepted = false
                if(AppHomeModel.optMenuAnimation)
                {
                    console.log("[3] Request hide opt menu: click")
                    AppHomeModel.optMenuAnimation = false
                }
            }
        }
    }
    Item {
        id: statusBarRightCopy
        z: 3
        x: AppHomeModel.isWideScr? (statusBarLeftCopy.width + 180 + 45) : (statusBarLeftCopy.width + 162 + 40)
        width: AppHomeModel.isWideScr? (1920 - statusBarLeftCopy.width - 180 - 45) : (1280 - statusBarLeftCopy.width - 162 - 40)
        height: 90
        MouseArea {
            id: mouseClickClock
            anchors.fill: parent
            propagateComposedEvents: true
            onPressed: {
                mouse.accepted = false
                if(AppHomeModel.optMenuAnimation){
                    AppHomeModel.optMenuAnimation = false
                }
            }

            onClicked: {
                mouse.accepted = false
                if(AppHomeModel.optMenuAnimation)
                {
                    AppHomeModel.optMenuAnimation = false
                }
            }
        }
    }

    Item {
        id: dimStatusBar
        anchors.fill: loader_4

//        width: loader_4.width * 2
//        height: loader_4.height
//        anchors.horizontalCenter: loader_4.left

        visible: AppHomeModel.isOnScrShowing || (AppHomeModel.sysPopupShowing && (!AppHomeModel.screenNotSupportSS || AppHomeModel.currentHomeAdvancedPageIdx !== 0))
        z: 3
        Rectangle {
            id : dimStatusbarBtn
            anchors.top: parent.top
            width:  parent.width
            height: 90
            color: "#000000"
            opacity:0.7
        }
        MouseArea
        {
            anchors.fill: parent
            onClicked:
            {
                if(AppHomeModel.sysPopupShowing)
                {
                    AppHomeModel.sendDbusHideGlobalPopup()
                }
            }
        }
    }

    /* ***************************************************************** */
    /* Onscreen Management                                               */
    /* ***************************************************************** */
    //OnsData Initialize
    ListModel {
        id: onsDataList
        ListElement{osdSource:""}
        ListElement{osdSource:""}
        ListElement{osdSource:""}
        ListElement{osdSource:""}
    }

    function load_OSD(Onsdata) {
        for(var onsCnt = 0; onsCnt < onsDataList.count; onsCnt++ ) {
            onsDataList.setProperty(onsCnt,"osdSource",Onsdata[onsCnt])
        }
    }

    Repeater {
        id:ons_Creator
        model:onsDataList
        anchors.left: parent.left;
        Loader {
            id: osd_Loader
            anchors.left: parent.left; anchors.leftMargin: AppHomeModel.usingRHD ? (AppHomeModel.screenNotSupportSS ? 0 : 640):0
            width:  (AppHomeModel.isFullMode && AppHomeModel.isWideScr) ? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
            height: 720 - 90
            source: osdSource
            z: 4
        }
    }

    Rectangle {
        id: dimBG
        anchors.top: parent.top
        anchors.topMargin: ((AppHomeModel.currentHomeAdvancedPageIdx === 0 && AppHomeModel.screenNotSupportSS) && !AppHomeModel.isOnScrShowing) ? 0:90
        width: (AppHomeModel.isFullMode && AppHomeModel.isWideScr) || (AppHomeModel.screenNotSupportSS && AppHomeModel.isWideScr) ? ConstantModel.SCREEN_WIDE_WIDTH : ConstantModel.SCREEN_WIDTH
        height:   (AppHomeModel.currentHomeAdvancedPageIdx === 0)? parent.height : parent.height - 90
        visible: AppHomeModel.sysPopupShowing
        opacity:0.7
        color: "#000000"
        z: 4
        MouseArea
        {
            anchors.fill: parent
        }
    }

    Connections {
        target: AppHomeModel
//        onInFirstDepthChanged: {
//            loader_3.visible = !(AppHomeModel.screenNotSupportSS || isFullModeforSS)
//        }
        onRequestLoadWidget: {
//            if(loader_5.sourceComponent === null)
//            {
//                console.log("[3] load widget screen OK")
//                loader_5.source = "Screen_HomeScreen_Widget.qml"
//            }
        }
        onListOptMenuChanged: {
            var _length = AppHomeModel.listOptMenu.length
            if(_length === 0
                    || (!AppHomeModel.isWideScr && _length === 1 && AppHomeModel.listOptMenu[0].indexOptItem === AppHome_Enum.E_OPT_SPLIT_SCREEN))
            {
                AppHomeEngine.requestShowMenuBtn(false)
            }
            else
            {
                AppHomeEngine.requestShowMenuBtn(true)
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        visible: AppHomeModel.disableTouch
        onVisibleChanged: {
            if (visible)
            {
                timerEnableTouch.restart()
            }
            else
            {
                timerEnableTouch.stop()
            }
        }
    }

    Timer {
        id: timerEnableTouch
        interval: 1000
        repeat: false
        onTriggered: {
            console.log("[3] Re-enable touch")
            AppHomeModel.disableTouch = false
        }
    }

    //Timer to request hide Global popup when screeen change: HKGENVW-26664
    Timer {
        id: timerHidePopup
        interval: 5
        repeat: false
        onTriggered: {
            AppHomeEngine.requestHideGlobalPopup()
        }
    }

    MouseArea {
        id: coverScreen
        anchors.fill: parent
        z: -9999
        onPressed: {
            console.log("[3] Touch the cover screen")
        }
    }

    Connections {
        target: AppHomeEngine
        onNotifyHomeMainChanged: {
            currentScreen = AppHomeModel.currentScreen
        }
    }
}
