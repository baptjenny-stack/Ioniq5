import QtQuick 2.2
import HMIEVENTS 1.0

Item {
    id: root
    function startCloseAnimation(){
        fadeOut.running = true;
    }

    function startOpenAnimation(){
        fadeIn.running = true;
    }

    signal closePopupFinish();

    opacity: 0
    property int aniDuration: 100

    OpacityAnimator {
        id: fadeIn
        target: root
        from:  0
        to: 1
        easing.type: Easing.InOutQuad
        easing.amplitude: 1
        easing.period: 100
        duration: root.aniDuration
        running: false
    }

    OpacityAnimator {
        id: fadeOut
        target: root
        from: 1
        to: 0
        easing.type: Easing.InOutQuad
        easing.amplitude: 1
        easing.period: 100
        duration: root.aniDuration
        running: false
        onStopped: closePopupFinish()
    }

    Connections {
        target: AppHomeModel
        onSwitchToOtherApp: {
            if(fadeOut.running)
            {
                fadeOut.complete()
            }
            if(fadeIn.running)
            {
                fadeIn.complete()
            }
        }
    }
}
