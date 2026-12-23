import QtQuick 2.2
import "../"
import "../../"
import HMIEVENTS            1.0
import APPENUMS             1.0
import AppHome_Enum         1.0

Item {
    id: root
    width: 640
    height: 540

    property alias description: description.text
    property alias visibleDescription: description.visible
    property string imgSource: img.themeSource
    property bool allowMirror: true
    property alias textWidth: description.width
    property alias textColor: description.color
    property alias textSize: description.font.pixelSize
    property alias textFont: description.font.family
    property alias textSpacing: description.font.wordSpacing
    property bool isChangePositionImg: false
    property bool enableBlinkAnimation: false
    property string imgBlinkSource: blinkImg.themeSource
    property int aniDuration: 1000
    property alias aniTimeNumber: animation.loops
    property bool isGuideTextAlwaysVisible: false


    // function
    function getImgType(){
        var imgType = ""
        if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SEDAN){
            imgType = "sedan"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_HATCH){
            imgType = "hatch"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_SUV){
            imgType = "suv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_MPV){
            imgType = "mpv"
        }else if(AppHomeModel.vehicleBodyType === AppHome_Enum.E_VEHICLE_BODY_WAGON){
            imgType = "wagon"
        }else{
            imgType = ""
        }
        return imgType
    }

        Item {
            id: itemImg
            width: parent.width
            height: isChangePositionImg ? (root.height - description.contentHeight) : parent.height
            anchors{
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
            }
            Q_ThemeImage {
                id: img
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    verticalCenter: parent.verticalCenter
                }

                clip: true
                themeSource: imgSource.replace("@", getImgType())
            }

            Q_ThemeImage {
                id: blinkImg
                visible: enableBlinkAnimation
                anchors.fill: img
                themeSource: imgBlinkSource.replace("@", getImgType())
            }

            SequentialAnimation{
                id: animation
                running: enableBlinkAnimation
                OpacityAnimator {
                    target: blinkImg
                    from: 1
                    to: 0
                    easing.type: Easing.InCubic
                    duration: aniDuration
                }
                OpacityAnimator {
                    target: blinkImg
                    from: 0
                    to: 1
                    easing.type: Easing.InCubic
                    duration: aniDuration
                }
            }

        }

        QText {
            id: description
            visible: false
            z: img.z + 1
            width: 592
            height: 315
            anchors.top: parent.top
            anchors.topMargin: 40 - lineHeight/2
            clip: true
            verticalAlignment: Text.AlignTop
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: (lineCount > 4) ? 28 : 30
            color: HomeThemeHelper.normalTextColor
            wrapMode: Text.WordWrap
            anchors.horizontalCenter: parent.horizontalCenter
            lineHeight:lineCount > 4 ? 30 : 39
            lineHeightMode: Text.FixedHeight
        }

//        Loader {
//            id: strokeEffect
//            visible: modelUsm.focusArea == AppSetting_Enum.E_FOCUS_LEFT_MENU || isGuideTextAlwaysVisible
//            anchors.fill: description
//            source: AppSettingModel.qmlBasePath + "components/QHMI_Usm_Glow.qml"
//            onLoaded: {
//                if(status == Loader.Ready){
//                    strokeEffect.item.fillItem = description
//                }
//            }
//        }

    onAniTimeNumberChanged: {
        if(aniTimeNumber > 0){
            animation.restart()
        }
    }
    Component.onCompleted: {
    }
}
