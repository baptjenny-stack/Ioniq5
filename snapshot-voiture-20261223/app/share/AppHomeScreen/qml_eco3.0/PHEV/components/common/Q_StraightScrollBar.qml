import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../common"

Item {
    property int heightSet: 0
    width:  ConstantModel.STRAIGHT_SCROLL_WIDTH
    height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
    property real listContentY: 0
    property real listContentHeight: 0
    property real listHeight: 0
    property real yPos: 0

    Q_ThemeImage {
        id: source_scroll_bg
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        Q_ThemeImage {
            id: scrollImgTop_bg
            themeSource: defineModel.co_bg_scroll_t
        }
        Q_ThemeImage {
            id: scrollImgMid_bg
            y: scrollImgTop_bg.sourceSize.height
            height: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrollImgTop_bg.sourceSize.height*2
            themeSource: defineModel.co_bg_scroll_m
        }
        Q_ThemeImage {
            y: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - sourceSize.height
            id: scrollImgBot_bg
            themeSource: defineModel.co_bg_scroll_b
        }
    }
    Q_ThemeImage {
        id: source_scroll
        visible: false
        width:  scrllImgTop.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        anchors.horizontalCenter: parent.horizontalCenter
        Q_ThemeImage {
            id: scrllImgTop
            width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
            themeSource: defineModel.co_bg_scroll_bar_t
        }
        Q_ThemeImage {
            id: scrllImgMid
            y: scrllImgTop.sourceSize.height
            width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
            height: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrllImgTop.sourceSize.height*2
            themeSource: defineModel.co_bg_scroll_bar_m
        }
        Q_ThemeImage {
            id: scrllImgBot
            y: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - sourceSize.height
            width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
            themeSource: defineModel.co_bg_scroll_bar_b
        }
    }
    Q_ThemeImage {
        id: mask
        visible: false
        width: scrllImgTop_mask.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        anchors.horizontalCenter: parent.horizontalCenter
        Item{
            y: listContentY/(listContentHeight-listHeight) * (((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - height)
            width: ConstantModel.STRAIGHT_SCROLL_WIDTH
            height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet)
            Q_ThemeImage {
                id: scrllImgTop_mask
                width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
                anchors.top: parent.top
                themeSource: defineModel.co_bg_scroll_bar_t
            }
            Q_ThemeImage {
                id: scrllImgMid_mask
                y: scrllImgTop_mask.sourceSize.height
                width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
                height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrllImgTop_mask.sourceSize.height*2
                themeSource: defineModel.co_bg_scroll_bar_m
            }
            Q_ThemeImage {
                id: scrllImgBot_mask
                width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
                anchors.bottom: parent.bottom
                themeSource: defineModel.co_bg_scroll_bar_b
            }
        }
    }

    OpacityMask {
        clip: true
        anchors.horizontalCenter: parent.horizontalCenter
        width: mask.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
        source: source_scroll
        maskSource: mask
    }
}
