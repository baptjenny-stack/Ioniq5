import QtQuick 2.0
Rectangle {
    property string label: ""
    property bool night: false
    property bool busy: false
    property bool buttonEnabled: true
    property bool primary: false
    signal clicked()
}
