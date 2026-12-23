import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS 1.0
import "../../../../components/common"
import "../../../../components/common/ev"

QEvMenuCard {
    id: root
    /************************************ PROPERTIES ************************************/
    width: isWideScreen && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH ? 463 : 303
    height: 189
    title: TranslationsModel.STR_EV_EV_SETTINGS
    enabled: !AppPHEVModel.isIgnOnTimerForEVSettingActive

    Q_ThemeImage{
        id: idEcoImgBG
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        themeSource: AppPHEVModel.isIgnOnTimerForEVSettingActive ? ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_setting_d.png" : ConstantModel.IMAGE_PROVIDER+"ev/ev_ic_setting.png"
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
