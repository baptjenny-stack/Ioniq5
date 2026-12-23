import QtQuick 2.2

Image {
    id: rootImage
    property string themeSource: ""
    source: themeSource !== "" ? ((themeSource.indexOf("file://") === 0) ? themeSource : (themeSource + AppHomeModel.dayLightSuffix)) : themeSource
} 
