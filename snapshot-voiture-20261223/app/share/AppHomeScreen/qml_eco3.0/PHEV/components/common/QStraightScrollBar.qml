import QtQuick 2.0
import "../../components/common"

Item {

        width: bgr.width
        height: bgr.height
        property int showHight: 105*5
        property int scrollHight: 0
        property int itemHeight: 0
        property int moveArea: 0
        property Flickable flk: null
        visible: (scrollHight > showHight)? true : false

        Component.onCompleted: {
            moveArea = scrollHight - showHight
        }

        onScrollHightChanged: {
            moveArea = scrollHight - showHight
        }

    //background
    Q_ThemeImage {
        id: bgr
        width: sourceSize.width
        height: (showHight == 525) ? sourceSize.height : (sourceSize.height-95)
        themeSource: defineModel.co_bg_drop_scroll
        Item {
            id: scroll

                Q_ThemeImage {
                    id: scroll_t
                    x: ConstantModel.X_COORDINATE_DEFAULT
                    y: ConstantModel.X_COORDINATE_DEFAULT
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_drop_scroll_bar_t
                }

                Q_ThemeImage {
                    id: scroll_m
                    x: scroll_t.x
                    y: scroll_t.y + scroll_t.height
                    width: sourceSize.width
                    height: (flk.contentY < - 1)
                            ?Math.max(((showHight/scrollHight)*bgr.height - Math.abs(flk.contentY)), 60)
                            :(flk.contentY > (scrollHight - showHight))
                            ?Math.max(((showHight/scrollHight)*bgr.height - (flk.contentY - (scrollHight - showHight))),120)
                            :(showHight/scrollHight)*bgr.height
                    themeSource: defineModel.co_bg_drop_scroll_bar_m
                }

                Q_ThemeImage {
                    id: scroll_b
                    x: scroll_t.x
                    y: scroll_m.y + scroll_m.height
                    width: sourceSize.width
                    height: sourceSize.height
                    themeSource: defineModel.co_bg_drop_scroll_bar_b
                }
        }
    }

    Connections {
        target: flk
        onContentYChanged: {
            scroll_t.y = Math.min(Math.max((flk.contentY*100/moveArea)*(bgr.height-scroll_m.height-scroll_t.height*2)/100, 0), (bgr.height-scroll_m.height-scroll_t.height*2))
        }
    }
}
