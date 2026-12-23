import QtQuick 2.0

ListView {
    id: climateSettingList
    width: 0
    height: 0
    x: 0
    y: 0
    model: clmSettingModel
    delegate: clmSettingDelegate
}
