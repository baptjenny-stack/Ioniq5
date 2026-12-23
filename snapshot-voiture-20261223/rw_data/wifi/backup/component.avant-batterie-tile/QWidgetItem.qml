import QtQuick 2.0
import "common"
import AppHome_Enum 1.0

Item {
    id: rootWidget
    width: 627
    height: 405

    property alias sourceComponent: load.sourceComponent
    property alias iconBtn: bg.source
    property alias pluginOpacity: load.opacity
    property bool isVisibleBG: true
    property bool isPressState: false
    property bool showLoading: true
    property bool asynchronous: true
    property bool naviWidgetPress: false
    property bool isAdvanced: false
    property bool isWidgetLoaded: false
    property bool isNaviWidget: false
    property bool displayNaviError: (AppHomeModel.region === AppHome_Enum.E_CountryVariantTurkey)
                                    && (AppHomeModel.vehicleVariant === AppHome_Enum.E_VEHICLE_AC3)
                                    && !AppHomeModel.isNaviBinExist


    Q_ThemeImage {
        visible: isVisibleBG
        anchors.fill: parent
        themeSource: !isAdvanced ? "image://AppHomeScreen/home/widget_bg_widget_n.png" : "image://AppHomeScreen/home/widget_bg_ad_widget_n.png"
    }

    Q_ThemeImage {
        id: bg
        width: rootWidget.width
        height: rootWidget.height
    }

    Loader {
        id: loaderLoading
        anchors.fill: parent
        source: showLoading ? "common/QLoadingComponent.qml" : ""
        opacity: pluginOpacity
        visible: isNaviWidget? !displayNaviError : true
    }

    Loader {
        id: load
        width: isAdvanced? (rootWidget.width - 4) : rootWidget.width
        height: isAdvanced? (rootWidget.height - 4) : rootWidget.height
        anchors.centerIn: parent
        asynchronous: rootWidget.asynchronous
        onLoaded: {
            load.item.sendMouseEventToHostApp.connect(onReceiveMouseEvent)
        }
        visible: isNaviWidget? (load.status === Loader.Ready && isWidgetLoaded && !displayNaviError) : load.status === Loader.Ready
    }

    QText{
        id: navi_notsp_text
        visible: (isNaviWidget && displayNaviError) ? true : false
        width: rootWidget.width
        height: rootWidget.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: 39
        wrapMode: Text.Wrap
        color: defineModel.TextColorNormal
        text: TranslationsModel.STR_HOME_WIDGET_NAVI_NOT_SUPPORT + AppHomeModel.textUpdate
    }

    Q_ThemeImage {
        width: rootWidget.width
        height: rootWidget.height
        themeSource: defineModel.widget_bg_widget_media_p
        visible: isPressState
        opacity: 0.7
    }

    Q_ThemeImage {
        width: rootWidget.width
        height: rootWidget.height
        themeSource: defineModel.widget_bg_map_widget_p
        visible: naviWidgetPress
    }
}
