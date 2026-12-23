import QtQuick 2.0
import "."
import "../"

Item {
    id: root
    property alias itemLabel: itemLable.text
    property alias itemFontSize: itemLable.fontSize
    property alias itemValue: itemValue.text
    property alias itemUnit: itemUnit.text
//    property alias loadingVisible: loadingIcon.visible
    property bool loadingVisible: false
    property int unitMargin: 6
    width:  icon.width + itemValue.width + itemUnit.width + itemLable.width + 21
    height: 49

    Item{
        id: valueSec

        width:icon.width + itemValue.width + itemUnit.width + itemLable.width + 21
        anchors.fill:parent

        Q_ThemeImage {
            id: icon
            anchors{
                verticalCenter: parent.top
                verticalCenterOffset: 26
                left: parent.left
            }
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.ev_ic_climate_02
        }

        QText{
            id: itemLable//State ON OFF
            fontSize: ConstantModel.FONT_SIZE_27
            anchors{
                verticalCenter: icon.verticalCenter
                left: icon.right
                leftMargin: 8
            }
            horizontalAlignment: Text.AlignRight
        }

        QText{
            id: itemValue
            fontSize: ConstantModel.FONT_SIZE_27
            anchors{
                left: itemLable.right
                leftMargin: 13
                verticalCenter: itemLable.verticalCenter
            }
            horizontalAlignment: Text.AlignRight
//            visible: !loadingIcon.visible
        }

        QText{
            id: itemUnit
            fontSize: ConstantModel.FONT_SIZE_27
            anchors
            {
                left: itemValue.right
                verticalCenter: itemLable.verticalCenter
            }
            horizontalAlignment: Text.AlignRight
//            visible: !loadingIcon.visible
        }



    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors.top: root.top
//        anchors.topMargin: 5
//        anchors.left: root.left
//        visible: false
//    }
}

