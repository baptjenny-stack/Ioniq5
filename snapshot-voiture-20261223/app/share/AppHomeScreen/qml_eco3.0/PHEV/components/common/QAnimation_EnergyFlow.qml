import QtQuick 2.0
import "../../../component/common"

Q_ThemeImage {
    id: aniImg
    themeSource: listSource[idx]

    property bool reversed: false
    property var listSource: []
    property int idx: aniImg.reversed ? (listSource.length-1) : 0
    property int durationAni: 83
}


