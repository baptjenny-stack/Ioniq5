import QtQuick 2.0
import HMIEVENTS 1.0

Item {
    anchors.fill: parent

    Q_ThemeImage {
        id: loadingImg
        width: 117
        height: 117
        anchors.top : parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 180
        visible: isNaviWidget? (showLoading && (load.status !== Loader.Ready || !isWidgetLoaded))
                             : (showLoading && load.status !== Loader.Ready)
        property int index: 0
        NumberAnimation on index{
            running: loadingImg.visible
            loops: Animation.Infinite
            duration : defineModel.img_loading.length * 100
            easing.type: Easing.Linear
            from: 0
            to: defineModel.img_loading.length - 1
        }
        themeSource: defineModel.img_loading[index]
    }

    QText {
        id: idLabel
        text: AppHomeModel.language != -1 ? TranslationsModel.STR_HOME_WIDGET_PREPARING : TranslationsModel.STR_HOME_WIDGET_PREPARING // to refresh when language changed.
        anchors.verticalCenter: loadingImg.bottom
        anchors.verticalCenterOffset: 56
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 42
        visible: isNaviWidget? (showLoading && (load.status !== Loader.Ready || !isWidgetLoaded))
                             : (showLoading && load.status !== Loader.Ready)
    }
}

