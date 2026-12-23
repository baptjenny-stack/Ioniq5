import QtQuick 2.2
import HMIEVENTS 1.0

Item {
    id: root

    signal closePopupFinish();

    property bool isShowing: false
    property bool isHiding: false

    function startCloseAnimation(){
        isHiding = true;
        closePopupFinish()
    }

    function startOpenAnimation(){
        isShowing = true;
    }

    Connections {
        target: AppHomeModel
        onSwitchToOtherApp: {
            if(isShowing)
            {
                isShowing = false
            }
            if(isHiding)
            {
                isHiding = false
                closePopupFinish()
            }
        }
    }
}
