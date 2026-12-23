import QtQuick 2.0
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Q_ThemeImage {
    visible: !icoDim && !isDummy && !isEmptyItem
    themeSource: iconSource[0]
}
