import QtQuick 2.0
import QtGraphicalEffects 1.0
import "../../component/common"

Item {
    property int heightSet: 0
    width:  ConstantModel.STRAIGHT_SCROLL_WIDTH
    height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
    property real listContentY: 0
    property real listContentHeight: 0
    property real listHeight: 0
    property real yPos: 0

    Q_Image {
        id: source_scroll_bg
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        Q_ThemeImage {
            id: scrollImgTop_bg
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_t.png"
        }
        Q_ThemeImage {
            id: scrollImgMid_bg
            y: scrollImgTop_bg.sourceSize.height
            height: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrollImgTop_bg.sourceSize.height*2
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_m.png"
        }
        Q_ThemeImage {
            y: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - sourceSize.height
            id: scrollImgBot_bg
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_b.png"
        }
    }
    Q_Image {
        id: source_scroll
        visible: false
        width:  ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        Q_ThemeImage {
            id: scrllImgTop
            width: ConstantModel.STRAIGHT_SCROLL_WIDTH
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_t.png"
        }
        Q_ThemeImage {
            id: scrllImgMid
            y: scrllImgTop.sourceSize.height
            width: ConstantModel.STRAIGHT_SCROLL_WIDTH
            height: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrllImgTop.sourceSize.height*2
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_m.png"
        }
        Q_ThemeImage {
            id: scrllImgBot
            y: ((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - sourceSize.height
            width: ConstantModel.STRAIGHT_SCROLL_WIDTH
            themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_b.png"
        }
    }
    Q_Image {
        id: mask
        visible: false
        width:   scrllImgTop_mask.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet
        Item{
            y: listContentY/(listContentHeight-listHeight) * (((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - height)
            width: ConstantModel.STRAIGHT_SCROLL_WIDTH
            height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet)
            Q_ThemeImage {
                id: scrllImgTop_mask
                width: sourceSize.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
                anchors.top: parent.top
                themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_t.png"
            }
            Q_ThemeImage {
                id: scrllImgMid_mask
                y: scrllImgTop_mask.sourceSize.height
                width: ConstantModel.STRAIGHT_SCROLL_WIDTH
                height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_STRAIGHT_SCROLL_HEIGHT:heightSet) - scrllImgTop_mask.sourceSize.height*2
                themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_m.png"
            }
            Q_ThemeImage {
                id: scrllImgBot_mask
                width: ConstantModel.STRAIGHT_SCROLL_WIDTH
                anchors.bottom: parent.bottom
                themeSource: "image://AppHomeScreen/general/co_bg_scroll_bar_b.png"
            }
        }
    }

    OpacityMask {
        clip: true
        width: mask.width//ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
        source: source_scroll
        maskSource: mask
    }
}
