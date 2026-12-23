import QtQuick 2.0
import HMIEVENTS 1.0

import "../../component/common"

Q_ListView {
    id: root
    property var itemState: []
    property bool disFocus: false
    signal notifyInteractItem(var id)
    property int spacing
    property bool btnEnable: true

    interactive: root.contentHeight > 540
    height: 108*5
    width: 640
    currentIndex: 0
    clip: true

    delegate: Loader {
        id: dlgList
        width: parent.width
        property string name : label
        property bool _visible : itemVisible
        property var _btnEnable: itemEnable
        property var isActived : itemActive
        property int _index: index
        property int id: idx
        sourceComponent: if(isCheckbox == true){
                             return compCheckbox
                         } else if (label != ""){
                             return subTitle
                         } else {
                             return dividedLine
                         }
    }

    Component {
        id: subTitle
        Item {
            width: 640
            height: (subText.lineCount < 2) ? 63 : 93

            Q_Text {
                id: subText
                width: 566
                height: (subText.lineCount < 2) ? 63 : 93
                text: ""
                anchors.left: parent.left
                anchors.leftMargin: 42
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.verticalCenter: parent.verticalCenter
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight:ConstantModel.FONT_SIZE_33
                font.pixelSize: ConstantModel.FONT_SIZE_33
                color: "#6a6a6a" //Day and Night same
                onTextChanged: {
                    if(subText.text === "") return
                    subText.font.pixelSize =  ConstantModel.FONT_SIZE_33
                    subText.lineHeight = ConstantModel.FONT_SIZE_33
                    if(subText.lineCount > 2){
                        subText.font.pixelSize =  ConstantModel.FONT_SIZE_30
                        subText.lineHeight = ConstantModel.FONT_SIZE_30
                    }
                }
                Component.onCompleted: {
                    subText.text = name
                }
            }
            Q_ThemeImage {
                id: imgBorder_top
                themeSource: defineModel.co_bg_list_line_t2
                width: 639
                height: 2
                anchors.left: parent.left
                anchors.bottom: parent.top
            }
            Q_ThemeImage {
                id: imgBorder_hor_l
                themeSource: defineModel.co_bg_list_line_t2
                width: 639
                height: 2
                anchors.left: parent.left
                anchors.bottom: parent.bottom
            }
        }
    }

    Component {
        id: dividedLine
        Item {
            width: 640
            height: 2
            Q_ThemeImage {
                themeSource: defineModel.co_bg_list_line_t2
            }
        }
    }

    Component {
        id: compCheckbox
        Q_DelegateClmSetting {
            id: delUSM
            numItemTop: findItemTop()
            themeHelperImages:["","", defineModel.co_btn_bg_list_c_108_p, ""]
            height: _visible ? _default : 0
            heightBox: _default
            onVisibleChanged: height = _visible ? _default : 0
            onHeightChanged: {
                if(!_visible) height = 0;
            }
            width: root.width
            textDisplay: name
            //isListLine: true
            checkboxState: itemState[id]
            fontSpacing: spacing
            itemSelected: root.currentIndex == _index
            forceDisFocus: disFocus
            itemIsFocused: false //isCheckbox && isSelectedRoot && activeFocus && modelUsm.focusArea == AppSetting_Enum.E_FOCUS_RIGHT_MENU
            mouseEnable: enableMouse()
            onDiffCanceled: {
                root.cancelAll()
            }
            onReleased: {
                root.currentIndex = _index
                root.notifyInteractItem(id)
            }

            onMouseEnableChanged: {
                if(root.count > 0)
                {
                    if(root.currentIndex == _index && (root.model.get(_index).isActived === false)){
                        for(var i = _index ;  i < root.count; i ++){
                            if(i !== _index && root.model.get(i).isActived && root.model.get(i)._visible){
                                if(i <= root.count - 1){
                                    root.currentIndex = i
                                    return
                                }
                            }
                        }

                        for( i = _index ;  i >= 0 ; i --){
                            if(i !== _index && root.model.get(i).isActived && root.model.get(i)._visible){
                                if(i <= root.count - 1){
                                    root.currentIndex = i
                                    return
                                }
                            }
                        }

                    }
                }
            }
            //17082017 _a trDM
            function enableMouse(){
                if(btnEnable){
                    return isActived && _visible
                }else{
                    return false
                }
            }
        }
    }
    function findItemTop(){
        for (var i =0 ; i< root.count;i++){
            if(typeof root.model.get(i)._visible === "boolean"){
                if(root.model.get(i)._visible) return i;
            }else{
                return i;
            }
        }
        return -1;
    }
    function findItemBottom(){
        for (var i = (root.count-1) ; i>=0;i--){
            if(typeof root.model.get(i)._visible === "boolean"){
                if(root.model.get(i)._visible) return i;
            }else{
                return i;
            }
        }
        return -1;
    }

    Timer{
        id: delayClick
        interval: 500
        repeat: false
        running: false
        onRunningChanged: {
            if(running){
                btnEnable = false
            }else{
                btnEnable = true
            }
        }
    }

    Connections {
        target: appClimateModel

        onClmSettingFeedbacked: {
            if(!result){
                QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_SET_CAN_CLIMATE)
            }
        }
    }

    Q_StraightScrollBarClimateSettings {
        id: scrollbar
        anchors {
            top: parent.top
            right: parent.right
        }
        heightSet: appClimateModel.vehicleMode == 2 ? 108*4 : root.height
        z: 10
        listContentY:root.contentY
        listContentHeight:root.contentHeight
        listHeight:root.height
        visible: root.contentHeight > root.height
    }
}
