import QtQuick 2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0


Item {
    height: img_etc_battery.width
    width: img_etc_battery.height
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC
    property bool isLowBatery: AppPHEVModel.lowBatteryWarnType !== APPENUMS.E_GREEN_BATTERY
    property string imgSource: isLowBatery ? (ConstantModel.IMAGE_PROVIDER  +  "ev/ev_etc_battery_red_" + detailSource) :
                                             (ConstantModel.IMAGE_PROVIDER  + "ev/ev_etc_battery_"   + detailSource)

    property string detailSource: getBatCapacityImage()

    Q_ThemeImage {
        id: img_etc_battery
        themeSource: imgSource
        height: sourceSize.height
        width: sourceSize.width
        anchors.left: parent.left
        anchors.top: parent.top
    }

    Q_ThemeImage {
        id: img_etc_battery_charging
        height: sourceSize.height
        width: sourceSize.width
        themeSource: defineModel.ev_etc_battery_charging
        visible: AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)
        anchors.left: parent.left
        anchors.top: parent.top
    }

    function getBatCapacityImage(){
        if (AppPHEVModel.display_Batlevel < 0){
            return "20.png"
        }
        switch(AppPHEVModel.batCapacity)
        {
        case 0:  return "20.png"
        case 1:  return "19.png"
        case 2:  return "18.png"
        case 3:  return "17.png"
        case 4:  return "16.png"
        case 5:  return "15.png"
        case 6:  return "14.png"
        case 7:  return "13.png"
        case 8:  return "12.png"
        case 9:  return "11.png"
        case 10: return "10.png"
        case 11: return "09.png"
        case 12: return "08.png"
        case 13: return "07.png"
        case 14: return "06.png"
        case 15: return "05.png"
        case 16: return "04.png"
        case 17: return "03.png"
        case 18: return "02.png"
        case 19: return "01.png"
        case 20: return "00.png"
        default: return "20.png"
        }
    }

}
