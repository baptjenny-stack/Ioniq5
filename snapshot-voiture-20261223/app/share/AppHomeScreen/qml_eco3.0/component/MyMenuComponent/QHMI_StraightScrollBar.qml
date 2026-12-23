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

    //    Q_ThemeImage {
    //        id: bground
    //        x: ConstantModel.X_COORDINATE_DEFAULT
    //        y: ConstantModel.Y_COORDINATE_DEFAULT
    //        width:  ConstantModel.STRAIGHT_SCROLL_WIDTH
    //        height: (heightSet==0)? ConstantModel.STRAIGHT_SCROLL_HEIGHT : heightSet
    //        themeSource: defineModel.scroll_menu_list_bg
    //    }

    Column {
        id: bground
        x: ConstantModel.X_COORDINATE_DEFAULT
        y: ConstantModel.Y_COORDINATE_DEFAULT
        width:  ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet

        Q_ThemeImage {
            id: scrollBgTop
            themeSource: defineModel.co_bg_scroll_t
        }

        Q_ThemeImage {
            id: scrollBgMid
            height: bground.height - scrollBgTop.height - scrollBgBottom.height
            fillMode: Image.TileVertically
            themeSource: defineModel.co_bg_scroll_m
        }

        Q_ThemeImage {
            id: scrollBgBottom
            themeSource: defineModel.co_bg_scroll_b
        }
    }

    Q_ThemeImage {
        id: source_scroll
        visible: false
        width: ConstantModel.STRAIGHT_SCROLL_WIDTH
        y: ConstantModel.Y_COORDINATE_DEFAULT
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
        Q_ThemeImage {
            id: scrollImgTop
            y: ConstantModel.Y_COORDINATE_DEFAULT
            themeSource: defineModel.co_bg_scroll_bar_t
        }
        Q_ThemeImage {
            id: scrollImgMid
            y: scrollImgTop.sourceSize.height
            fillMode: Image.TileVertically
            height: ((heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet) - scrollImgTop.sourceSize.height*2
            themeSource: defineModel.co_bg_scroll_bar_m
        }
        Q_ThemeImage {
            id: scrollImgBot
            y: ((heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet) - sourceSize.height
            themeSource: defineModel.co_bg_scroll_bar_b
        }
    }

    Q_ThemeImage {
        id: mask
        y: ConstantModel.Y_COORDINATE_DEFAULT
        width: ConstantModel.STRAIGHT_SCROLL_WIDTH
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
        visible: false
        Item {
            y: listContentY/(listContentHeight-listHeight) * (((heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet) - height)
            height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet)
            Q_ThemeImage {
                anchors.top: parent.top
                id: scrllImgTop_mask
                themeSource: defineModel.co_bg_scroll_bar_t
            }
            Q_ThemeImage {
                id: scrllImgMid
                y: scrllImgTop_mask.sourceSize.height
                fillMode: Image.TileVertically
                height: listHeight/listContentHeight*((heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet) - scrllImgTop_mask.sourceSize.height*2
                themeSource: defineModel.co_bg_scroll_bar_m
            }
            Q_ThemeImage {
                id: scrllImgBot_mask
                anchors.bottom: parent.bottom
                themeSource: defineModel.co_bg_scroll_bar_b
            }
        }
    }

    OpacityMask {
        x: ConstantModel.X_COORDINATE_DEFAULT
        y: ConstantModel.Y_COORDINATE_DEFAULT
        clip: true
        width: 15
        height: (heightSet==0)?ConstantModel.STRAIGHT_SCROLL_HEIGHT:heightSet
        themeSource: source_scroll
        maskSource: mask
    }
}



