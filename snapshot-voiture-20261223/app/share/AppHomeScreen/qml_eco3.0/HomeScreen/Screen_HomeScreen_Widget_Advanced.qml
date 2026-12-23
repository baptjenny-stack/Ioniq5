import QtQuick 2.0
import "../component"
import "../component/common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0
import QtGraphicalEffects 1.0

Item {
    id: itemPage0
    width: AppHomeModel.isWideScr? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
    height: DEVICE_HEIGHT
    property bool _isWideScr: AppHomeModel.isWideScr
    property bool _isEV: AppHomeModel.ecoType === AppHome_Enum.E_ECO_EV_TYPE
    property bool isNotSupportWeather: (AppHomeModel.region === AppHome_Enum.E_CountryVariantAustralia && !AppHomeModel.teleVariantFlg ) || (AppHomeModel.teleVariantFlg && !(AppHomeModel.WISService && (AppHomeModel.provStatus_valet === 2 || AppHomeModel.provStatus_valet === 3 ||AppHomeModel.provStatus_valet === 4)))
    signal setButtonWidgetActive(bool value)

    function getAMPMText() {
        if(AppHomeModel.timeValid)
        {
            if(AppHomeModel.isTimeFormat12)  {
                if(AppHomeModel.CurrentTimeHour < 12)
                    return "AM"
                else
                    return "PM"
            }
            else
                return ""
        }
        else
        {
//            if(AppHomeModel.isTimeFormat12)  {
//                return "AM/PM"
//            }
//            else
//            {
                return ""
//            }
        }
    }

    function getHourTime() {
        if(AppHomeModel.timeValid) {
            if(!AppHomeModel.isTimeFormat12) {
                if(AppHomeModel.CurrentTimeHour < 10)
                {
                    return  "0" + AppHomeModel.CurrentTimeHour.toString();
                }
                else
                {
                   return AppHomeModel.CurrentTimeHour.toString();
                }
            }
            else
            {
                if(AppHomeModel.CurrentTimeHour > 12){
                    var crtHour = AppHomeModel.CurrentTimeHour - 12
                    return crtHour.toString();
                }
                else if(AppHomeModel.CurrentTimeHour === 0){
                    return "12";
                }
                else{
                    return AppHomeModel.CurrentTimeHour.toString();
                }
            }
        }
        else
        {
//            if(AppHomeModel.isTimeFormat12)  {
//                return "-"
//            }
//            else
//            {
                return "--"
//            }
        }
    }

    function getMinuteTime() {
        if(AppHomeModel.timeValid) {
            if(AppHomeModel.CurrentTimeMin < 10)
            {
                return "0" + AppHomeModel.CurrentTimeMin.toString();
            }
            else
            {
                return AppHomeModel.CurrentTimeMin.toString();
            }
        }
        else
        {
            return "--"
        }
    }

    function getTimeSplit() {
        if(AppHomeModel.language == AppHome_Enum.E_LANGUAGE_FN) {
            return "."
        }
        else
        {
            return ":"
        }
    }

    Q_ThemeImage {
        id: home_nomap_bg
        width: AppHomeModel.isWideScr? DEVICE_WIDTH : ConstantModel.SCREEN_WIDTH
        anchors.top: parent.top
        themeSource: AppHomeModel.isWideScr ? defineModel.home_nomap_bg : defineModel.home_nomap_bg_02
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Item {
        id: content
        anchors.right: parent.right
        width: 836
        height: 720
        Loader {
            id: loadMap
            anchors.fill: parent
            sourceComponent: AppHomeModel.naviWidget[0] !== undefined ? AppHomeModel.naviWidget[0].sourceInput : null
            visible: AppHomeModel.isNaviBinExist && AppHomeModel.isNaviAvailable && AppHomeModel.isNaviBootCompleted && AppHomeModel.naviSupport && !AppHomeModel.isShowLoadingNavi
            MouseArea{
                anchors.fill: parent
                onClicked: {
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                    AppHomeEngine.requestMAPByTouchWidget()
                }
            }
        }
    }

//    ShaderEffectSource {
//        id: effectSource

////        sourceItem: content
////        anchors.centerIn: image_bug
//        width: 754
//        height: 720
//        sourceRect: Qt.rect(x,y, width, height)
//    }

//    LinearGradient {
//        id: mask
//        x: 0
//        width: 754
//        height: 720
//        gradient: Gradient {
//            GradientStop { position: 0.769230769230769; color: "#FFFFFFFF" }
//            GradientStop { position: 0.777188328912467; color: "#F7FFFFFF" }
//            GradientStop { position: 0.785145888594164; color: "#F0FFFFFF" }
//            GradientStop { position: 0.793103448275862; color: "#E8FFFFFF" }
//            GradientStop { position: 0.80106100795756; color: "#E0FFFFFF" }
//            GradientStop { position: 0.809018567639257; color: "#D9FFFFFF" }
//            GradientStop { position: 0.816976127320955; color: "#D1FFFFFF" }
//            GradientStop { position: 0.824933687002653; color: "#C9FFFFFF" }
//            GradientStop { position: 0.83289124668435; color: "#C2FFFFFF" }
//            GradientStop { position: 0.840848806366048; color: "#BAFFFFFF" }
//            GradientStop { position: 0.848806366047745; color: "#B3FFFFFF" }
//            GradientStop { position: 0.856763925729443; color: "#ABFFFFFF" }
//            GradientStop { position: 0.864721485411141; color: "#A3FFFFFF" }
//            GradientStop { position: 0.872679045092838; color: "#9CFFFFFF" }
//            GradientStop { position: 0.880636604774536; color: "#94FFFFFF" }
//            GradientStop { position: 0.888594164456233; color: "#8CFFFFFF" }
//            GradientStop { position: 0.896551724137931; color: "#85FFFFFF" }
//            GradientStop { position: 0.904509283819629; color: "#7DFFFFFF" }
//            GradientStop { position: 0.912466843501326; color: "#75FFFFFF" }
//            GradientStop { position: 0.920424403183024; color: "#6EFFFFFF" }
//            GradientStop { position: 0.928381962864722; color: "#66FFFFFF" }
//            GradientStop { position: 0.936339522546419; color: "#5EFFFFFF" }
//            GradientStop { position: 0.944297082228117; color: "#57FFFFFF" }
//            GradientStop { position: 0.952254641909814; color: "#4FFFFFFF" }
//            GradientStop { position: 0.960212201591512; color: "#47FFFFFF" }
//            GradientStop { position: 0.96816976127321; color: "#3BFFFFFF" }
//            GradientStop { position: 0.976127320954907; color: "#2EFFFFFF" }
//            GradientStop { position: 0.984084880636605; color: "#21FFFFFF" }
//            GradientStop { position: 0.992042440318302; color: "#14FFFFFF" }
//            GradientStop { position: 1; color: "#08FFFFFF" }

//        }
//        start: Qt.point(0, 0)
//        end: Qt.point(754, 0)
//        visible: false
//    }

//    MaskedBlur {
//        anchors.fill: effectSource
//        source: effectSource
//        maskSource: mask
//        radius: 10
//        samples: 24
//        fast: true // Use FastBlur (Gaussian Blur cause shattered lines in board)
//    }

    Q_ThemeImage {
        id: leftBG
        width: parent.width
        height: parent.height
        themeSource: AppHomeModel.isWideScr ? defineModel.home_map_bg : defineModel.home_map_bg_02
    }

    Q_ThemeImage {
        id: home_bg_wallpape
        visible: _isEV && _isWideScr
        themeSource: defineModel.home_bg_wallpaper
        sourceSize: Qt.size(parent.width, parent.height)
        anchors.centerIn: parent
    }
    Item {
        width: 1920
        height: 163
        anchors.right: parent.right
        anchors.top: parent.top
//        Loader {
//            id: loaderLoading
//            anchors.fill: parent
//            source: "../component/common/QLoadingComponent.qml"
//            visible: !load.visible
//        }

        Loader {
            id: load
            anchors.fill: parent
            sourceComponent: isNotSupportWeather ? empty : AppHomeModel.weatherWidgetDL3
            visible: load.status === Loader.Ready
            onLoaded: {
                if(!isNotSupportWeather){
                    load.item.weatherGuiVariant = AppHomeModel.guiVariant
                }
            }
        }

//        Text{
//            id: idTextTemp

//            x: 210
//            y: 579

//            text: AppHomeModel.ignStatus && (AppHomeModel.tempF < 255) && (AppHomeModel.tempC < 255) ? (AppHomeModel.tempUnit ===2 ? (AppHomeModel.tempF-40) : (AppHomeModel.tempC-40)) : "--:--"
//            font.family: "HKMC_FONT_R"
//            color: "#ffffff"
//            font.pixelSize: 40
//        }

//        Text{
//            id: idTextTempType
//            anchors.verticalCenter: idTextTemp.verticalCenter
//            anchors.left: idTextTemp.right
//            anchors.leftMargin: 15
//            visible: AppHomeModel.ignStatus && (AppHomeModel.tempF < 255) && (AppHomeModel.tempC < 255)

//            text: AppHomeModel.tempUnit ===2 ?"℉" : "℃"
//            font.family: "HKMC_FONT_R"
//            color: "#ffffff"
//            font.pixelSize: 40
//        }
    }

    MouseArea{
        width: (clock.width + clockAMPM.width + 26) * 1.1
        height: 170
        anchors.top: dateTime.top
        anchors.left: dateTime.left
        onClicked: {
            console.log("[3] request clock app")
            QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
            AppHomeEngine.request_clock();
        }
    }

    QText {
        id: clock
        font.pixelSize: 120
        text: getHourTime() + getTimeSplit() + getMinuteTime()
        color: HomeThemeHelper.normalOptTextColor
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 399
        verticalAlignment: Text.AlignVCenter
        anchors.left: parent.left
        anchors.leftMargin: 75
    }
    QText {
        id: clockAMPM
        font.pixelSize: 45
        text: getAMPMText()
        color: "#6a6a6a"
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 370
        anchors.left: clock.right
        anchors.leftMargin: 26
    }
    QText{
        id: dateTime
        font.pixelSize: 34
        width: (clock.contentWidth + clockAMPM.contentWidth + 26)
        text: AppHomeModel.dateInfo
        color: HomeThemeHelper.normalOptTextColor
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 303
        anchors.left: parent.left
        anchors.leftMargin: 81
    }

    Q_ThemeImage {
        id: loadingImg
        width: 117
        height: 117
        visible: AppHomeModel.naviSupport ? (!AppHomeModel.isNaviAvailable || !AppHomeModel.isNaviBootCompleted) : false
        anchors{
            verticalCenter: parent.verticalCenter
            right: parent.right
            rightMargin: 359
        }
        property int index: 0
        NumberAnimation on index{
            running: loadingImg.visible
            loops: Animation.Infinite
            duration : defineModel.img_loading.length * 33
            easing.type: Easing.Linear
            from: 0
            to: defineModel.img_loading.length - 1
        }
        themeSource: defineModel.img_loading[index]
    }
    Loader{
        id: factoryOSDLoader
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        sourceComponent: AppHomeModel.isFactoryMode ? factoryOSDComponent : null
    }

    Component {
             id: empty
             Item{

             }
         }

    Component{
        id: factoryOSDComponent
        Item {
            id: factoryOSD
            height: 216
            width: 550
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            visible: AppHomeModel.isFactoryMode
            Column {
                id: bground
                width: parent.width
                height: parent.height
                Q_ThemeImage {
                    id: bgTop
                    themeSource: defineModel.co_bg_osd_org_t
                    height: sourceSize.height
                    width: sourceSize.width
                }

                Q_ThemeImage {
                    id: bgMid
                    height: bground.height - bgTop.height - bgBottom.height
                    width: sourceSize.width
                    fillMode: Image.TileVertically
                    themeSource: defineModel.co_bg_osd_org_m
                }

                Q_ThemeImage {
                    id: bgBottom
                    themeSource: defineModel.co_bg_osd_org_b
                    height: sourceSize.height
                    width: sourceSize.width
                }
            }

            QText{
                id: contentOSD
                width: AppHomeModel.language == AppHome_Enum.E_LANGUAGE_CN_TC? 500 : 434
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.top: parent.top
                anchors.topMargin: 34 -lineHeight/2
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: 33
                color: HomeThemeHelper.normalTextColor
                lineHeightMode: Text.FixedHeight
                lineHeight: 45
                text: TranslationsModel.STR_PROFILE_FACTORYMODE_CHANGE_USERMODE_GUIDE + AppHomeModel.textUpdate
            }
            QEnlargedHorizontalButton {
                id: addBtn
                anchors.left: parent.left
                anchors.leftMargin: (parent.width - width)/2
                anchors.top: parent.top
                anchors.topMargin: 120
                width: 434
                btnWidth: 434
                btnHeight: 78
                labelFont: "HKMC_FONT_R"
                icons: ["", "", ""]
                leftImages: [defineModel.co_btn_bottom_l_n, defineModel.co_btn_bottom_l_p]
                middleImages: [defineModel.co_btn_bottom_m_n, defineModel.co_btn_bottom_m_p]
                rightImages: [defineModel.co_btn_bottom_r_n, defineModel.co_btn_bottom_r_p]
                label: TranslationsModel.STR_PROFILE_FACTORYMODE_SWITCH_TO_USERMODE + AppHomeModel.textUpdate
                txtColor: HomeThemeHelper.normalTextColor
                labelSize: ConstantModel.FONT_SIZE_39
                isBeepSound: true
                mouseEnable: true

                mouseWidthLeftMultiple: 1.1
                mouseWidthRightMultiple: 1.1
                mouseHeightTopMultiple: 1.5
                mouseHeightBottomMultiple: 1.5

                onButtonClicked: {
                    AppHomeEngine.onClickSwitchMode()
                }
            }
        }
    }
    Component{
        id:comEV
        QButtonBatteryHomeItemEco3{
            id: idEV
            visible: _isEV && _isWideScr

            onReleased: AppHomeEngine.requestShowEVApp()
        }
    }
    Loader{
        id: evLoader
        anchors.left: parent.left
        anchors.leftMargin: 520
        anchors.top: parent.top
        anchors.topMargin: 290
        sourceComponent: _isEV ? comEV : null
    }

    Item {
        id: idAvwidget
        width: AppHomeModel.isWideScr ? ((_isEV && _isWideScr ) ? 617 : 970) :  620
        height: 720

        Loader{
            id: loaderAvwidget
            anchors.fill: parent
            sourceComponent: AppHomeModel.avWidgetHome
        }

        MouseArea{
            width: AppHomeModel.isWideScr ? ((_isEV && _isWideScr ) ? 617 : 970) :  620
            height: 250

            anchors.bottom: parent.bottom
            anchors.left: parent.left
            onClicked: {
                console.log("[3] Click AV in Home Widget")
//                QML_Handler.qmlSendEvtKey(HMIEVENTS.EVT_HOME_SOUND_BEEP_PLAY)
                AppHomeEngine.handleAVWidgetAdvanceClicked()
            }
        }
    }
}

