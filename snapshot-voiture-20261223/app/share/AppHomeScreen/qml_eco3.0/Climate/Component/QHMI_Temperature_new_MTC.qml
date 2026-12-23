import QtQuick 2.1
import "../../component/common"

Item {
    id: root
    width: 501
    height: 51

    /**PROPERTIES**/
    property int level: 1
    property bool isOff: false

    // background image
    Q_ThemeImage {
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_bg.png"
    }

    // temperature image(blue)
    Q_ThemeImage {
        visible: (level == 2)
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_b.png"
    }

    Q_ThemeImage {
        x: 80
        visible: (level >= 2 && level <= 3)
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_b.png"
    }

    Q_ThemeImage {
        x: 80*2
        visible: (level >= 2 && level <= 4)
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_b.png"
    }

    // temperature image(red)
    Q_ThemeImage {
        x: 80*3
        visible: level >= 5
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_r.png"
    }

    Q_ThemeImage {
        x: 80*4
        visible: level >= 6
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_r.png"
    }

    Q_ThemeImage {
        x: 80*5
        visible: level >= 7
        themeSource: "image://AppHomeScreen/climate/clm_top_temp_led_r.png"
    }
}
