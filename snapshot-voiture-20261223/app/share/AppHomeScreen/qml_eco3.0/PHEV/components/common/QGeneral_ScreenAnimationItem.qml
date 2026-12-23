import QtQuick 2.2

Item {
    id: root
    property Item target: null
    property bool isRunning: opacityAnimator.running || xAnimator.running
    property int startX: root.target.width/2
    function startAnimation(){
        if(AppHomeModel.preventScreenAnimation)
        {
            console.log("[3] Do not run animation")
            //AppHomeModel.preventScreenAnimation = false
            return;
        }
        if(!root.isRunning)
        {
            if(root.target){
                console.log("startAnimation")
                root.target.opacity = 0
                root.target.x = Math.round(root.startX)
                opacityAnimator.start()
                xAnimator.start()
            }

        }
    }
    function stopAnimation(){
        if(root.target){
            console.log("stopAnimation")
            root.target.opacity = 1
            root.target.x = 0
            if(opacityAnimator.running){
                opacityAnimator.stop()
            }
            if(xAnimator.running){
                xAnimator.stop()
            }
        }
    }

    property int aniDuration: 150
    OpacityAnimator{
        id: opacityAnimator
        target: root.target
        from: 0
        to: 1
        duration: root.aniDuration
        easing.type: Easing.InCubic
    }

    XAnimator{
        id: xAnimator
        target: root.target
        from: Math.round(root.startX)
        to: 0
        duration: root.aniDuration
        easing.type: Easing.OutQuad
    }

    Connections{
        target: AppHomeModel
        onSwitchToOtherApp: {
            if(root.target){
                if(xAnimator.running){
                    xAnimator.stop()
                }
                if(opacityAnimator.running){
                    opacityAnimator.stop()
                }
                root.target.opacity = 1
                root.target.x = 0
            }
        }
    }
}

