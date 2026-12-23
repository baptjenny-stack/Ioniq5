import QtQuick 2.0
import "../common"

QItem {
    id: root

    Q_ThemeImage {
        id: lineTopIndex
        anchors.centerIn: parent
        width: parent.width
        themeSource: {
            if (width <= 295)
            {
                return defineModel.me_bg_list_line_t
            }
            else if (width <=375)
            {
                return defineModel.co_bg_list_line_t1
            }
            else if (width <= 641)
            {
                return defineModel.co_bg_list_line_t2
            }
            else if (width <=907)
            {
                return defineModel.co_bg_list_line_c
            }
            else if (width <= 988)
            {
                return defineModel.me_bg_list_line
            }
            else
            {
                return defineModel.co_bg_list_line_1920
            }
        }
    }
}
