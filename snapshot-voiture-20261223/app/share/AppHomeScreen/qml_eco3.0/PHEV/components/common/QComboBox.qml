import QtQuick 2.0
import "./ev"

Item{
    property alias selectedValue: idTxt.text
    property int currentIndex: listview.currentIndex
    property bool isOpened: false

    property alias model: listview.model

    QEvButtonBox{
        id: idBtn
        imagePattern: "general/co_bg_box_74"
        btnWidth: parent.width
        btnHeight: 74
        QText{
            id: idTxt
            width: 402
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 12
            color:idBtn.mBtnState === idBtn._DISABLE? "#666666":"#111111"
        }

        Q_ThemeImage{
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            themeSource: isOpened ? defineModel.co_ic_arrow_close : idBtn.mBtnState === idBtn._DISABLE ? defineModel.co_ic_arrow_open_d:defineModel.co_ic_arrow_open_n
        }

        onReleased: {
            isOpened = !isOpened
        }
    }

    Timer{
        id: forceQuit
        interval: 5000
        running: isOpened
        onTriggered: {
            isOpened = false
        }
    }

    ListView{
        id: listview
        width: 468
        height: 105*count
        anchors.top: idBtn.bottom
        anchors.topMargin: 8
        anchors.left: idBtn.lefts
        delegate:QEvButtonBox{
            id: idItem
            imagePattern: "general/co_bg_box"
            btnWidth: 468
            btnHeight: 105
            QText{
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 30
                color:idItem.mBtnState === idItem._DISABLE? "#b8b8b8":"#111111"
                text: value
            }

            onReleased: {
                isOpened = false
                currentIndex = index
            }
        }

        visible: isOpened
        boundsBehavior: Flickable.StopAtBounds
    }
}

