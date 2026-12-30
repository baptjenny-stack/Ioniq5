import QtQuick 2.0
import "common"
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0


Item {
    height: home_ic_battery_.width
    width: home_ic_battery_.height
    property bool isKMC: typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC) : false
    property bool isLowBatery: typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.display_Batlevel <= AppPHEVModel.percentLowSoc) : false
    property string imgSource: isLowBatery ? ("image://AppHomeScreen/home/home_ic_battery_red_" + detailSource):
                                             ("image://AppHomeScreen/home/home_ic_battery_" + detailSource )

    property string detailSource: getBatCapacityImage()

    function getBatCapacityImage()
    {
        if (typeof AppPHEVModel != 'undefined'){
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
        }else{
            return ""
        }
    }

    // v1 rot3d-accueil : voiture 3D extraite de l'APK evDash (CC-BY 4.0,
    // dannzjs/Sketchfab) — remplace le visuel usine du provider binaire
    // (image://AppHomeScreen/home/home_ic_battery_*.png). Cale sur
    // l'empreinte usine sans toucher au chip Autonomie ni au calque de
    // charge ; variante rouge si batterie faible.
    // v2 : variante sombre le jour (theme clair), claire la nuit
    readonly property bool isDay: typeof AppHomeModel != 'undefined' ? (AppHomeModel.dayLightSuffix === "#GUI_DAY") : false
    property string rotSrc: isLowBatery ? (isDay ? "rot3d-accueil/accueil-red-day.png"
                                                 : "rot3d-accueil/accueil-red.png")
                                        : (isDay ? "rot3d-accueil/accueil-day.png"
                                                 : "rot3d-accueil/accueil.png")
    Image {
        id: home_ic_battery_
        source: rotSrc
        x: -192; y: -323
        width: 789; height: 455
        fillMode: Image.Stretch
        cache: true
    }

    Q_ThemeImage {
        id: img_etc_battery_charging
        height: sourceSize.height
        width: sourceSize.width
        source:defineModel.home_ic_battery_charging
        visible: typeof AppPHEVModel != 'undefined' ? (AppPHEVModel.batChgSts && (AppPHEVModel.fastChgSts || AppPHEVModel.stdChgSts)) : false
        anchors.left: parent.left
        anchors.top: parent.top
    }

}
