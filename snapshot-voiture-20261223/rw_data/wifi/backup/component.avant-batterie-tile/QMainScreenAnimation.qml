import QtQuick 2.2
import "common"
import HMIEVENTS 1.0
import AppHome_Enum 1.0

Q_Item{
    id: root
    property Item opacityTarget: root.parent
    property Item positionTarget: null
    property int aniDuration: 150
    signal scrTransitionComplete(bool _isComplete)
    function startAnimation(){
        if(AppHomeModel.preventScreenAnimation)
        {
            console.log("[3] Do not run animation")
//            AppHomeModel.preventScreenAnimation = false
            return;
        }

        if(!AppHomeModel.isStopAni)
        {
            AppHomeModel.editHomeWidgetPos = 0
            opacityTarget.opacity = 0
            positionTarget.x = positionTarget.width
            opacityAnimator.start()
            xAnimator.start()
            positionTarget.enabled = false
        }else
        {
            xAnimator.stop()
            opacityAnimator.stop()
            opacityTarget.opacity = 1
            positionTarget.x = 0
            positionTarget.enabled = true
        }
    }
    OpacityAnimator{
        id: opacityAnimator
        target: opacityTarget
        from: 0
        to: 1
        duration: root.aniDuration
        easing.type: Easing.InCubic
    }

    XAnimator{
        id: xAnimator
        target: positionTarget
        from: Math.round(positionTarget.width/2)
        to: 0
        duration: root.aniDuration
        easing.type: Easing.OutQuad
        onRunningChanged: {
            if(!running)
            {
                scrTransitionComplete(true)
                positionTarget.enabled = true //affter animator end. user can touch to item in screen
                console.log("[3] TanBTXAnimator: scrTransitionComplete")
            }
        }
    }
    Connections{
        target: AppHomeModel
        onSwitchToOtherApp: {
            xAnimator.stop()
            opacityAnimator.stop()
            opacityTarget.opacity = 1
            positionTarget.x = 0
        }
    }
    Component.onDestruction:
    {
        AppHomeModel.isStopAni = false
    }
}

