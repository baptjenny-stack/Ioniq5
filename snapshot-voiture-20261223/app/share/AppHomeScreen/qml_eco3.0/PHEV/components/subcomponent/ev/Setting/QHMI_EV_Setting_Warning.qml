import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    id : root
    height : 540
    width : DEVICE_WIDTH === 1920 ? 1545 : 905

    /********************************FUNCTION***********************************/
    function getSource(){

        if(linetab.mousePressed && !isExit && AppPHEVModel.alertCheck)
            return defineModel.co_btn_check_on_p
        else if(AppPHEVModel.alertCheck)
            return defineModel.co_btn_check_on_n
        else if(linetab.mousePressed && !isExit && !AppPHEVModel.alertCheck)
            return defineModel.co_btn_check_off_p
        else if(!AppPHEVModel.alertCheck)
            return defineModel.co_btn_check_off_n
    }

    property bool isExit: linetab.isExit

    QHorizontalListButton{
        leftImages:[defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_s, defineModel.co_btn_bg_list_l_p]
        id : linetab
        anchors.top: parent.top
        height: 108
        btnWidth: 905

        Q_ThemeImage {
            id: btnCheckBox
            anchors.left: parent.left
            anchors.leftMargin: 33
            anchors.top: parent.top
            anchors.topMargin: 23
            themeSource: getSource()
        }

        QText {
            id : textCheckBox
            anchors.left: btnCheckBox.right
            anchors.leftMargin: 12
            anchors.verticalCenter: btnCheckBox.verticalCenter
            width: 767
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: ConstantModel.FONT_SIZE_39
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            text : TranslationsModel.STR_EV_DESTINATION_UNREACHABLE_WARNING
            font.pixelSize: ConstantModel.FONT_SIZE_39
            color: ConstantModel.GENERAL_COLOR_WHITE
        }

        onReleased: {
            console.log("onReleasedButton")
            AppPHEVModel.alertCheck = !AppPHEVModel.alertCheck
        }
    }

    QText {
        id : textDescript
        anchors.top: parent.top
        anchors.topMargin: 134
        anchors.left: linetab.left
        anchors.leftMargin: 45
        width: 815
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 45
        text : TranslationsModel.STR_EV_RAGNE_WARNING_HELP
        font.pixelSize: ConstantModel.FONT_SIZE_33
        color: ConstantModel.GENERAL_COLOR_GREY
    }
}
