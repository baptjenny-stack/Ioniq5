import QtQuick 2.0
import "../"
import HMIEVENTS 1.0
import APPENUMS 1.0

QItem{
    id: root

    property alias  date:         date.text
    property alias  range:        range.text
    property alias  avg:          avg.text
    property int    labelYOffset :  0
    property bool   lineVisible: true
    property alias   isCbVisible: checkboxBtn.visible

    property alias btnWidth: rect.width
    property int btnHeight: 106
    property bool isSelected: false
    property bool isDeleted: false
    property var leftImages:["", defineModel.ev_list_history_s, defineModel.co_btn_bg_list_s_108_p, ""]
    property bool isSelectedRoot: false
    property int sourceY: 0
    property int sourceX: 0
    property int iconWidth: 0
    property int iconHeight: 0
    property bool mouseEnable: true
    property bool isExit: false
    property bool isRelease: false
    property string iconSource: ""

    readonly property int _NORMAL: 0
    readonly property int _SELECTED: 1
    readonly property int _PRESSED: 2
    readonly property int _FOCUSED: 3
    readonly property int _DISABLE: 4

    property int state: mousePressed |mousePresseLong ? _PRESSED :(isSelected && AppPHEVModel.isDeleteHistory !== 2 ? _SELECTED : (root.focus/*AppSettingModel.inScrFocus &&  root.focus  && root.parent.focus || forceFocus && !forceDisFocus*/?_FOCUSED:_NORMAL));
    Rectangle{
        visible: (lineVisible || AppPHEVModel.isDeleteHistory === 2)
        id: rect2
//        anchors.top: rect.bottom
        anchors.bottom: rect.bottom
        height: left_line_image.height
        color: "transparent"
        Q_ThemeImage{
            id: left_line_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_l
        }

        Q_ThemeImage{
            fillMode: Image.TileHorizontally
            verticalAlignment: Image.AlignLeft
            anchors.left: left_line_image.right
            width: btnWidth - left_line_image.width - right_list_image.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_m
        }

        Q_ThemeImage {
            id: right_list_image
            anchors.right: parent.right
            width: sourceSize.width
            height: sourceSize.height
            themeSource: defineModel.co_bg_list_line_r
        }
    }
    Rectangle{
        x: sourceX
        y: sourceY
        id: rect
        height: btnHeight
        width: 905
        color: "transparent"
        Q_ThemeImage{
            id: left_image
            anchors.left: parent.left
            width: sourceSize.width
            height: sourceSize.height
            themeSource: leftImages[root.state]
            visible: root.state!== _NORMAL
        }

    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.mouseEnable
        onPressed: {
            console.log("onPressedButton")
            if(!isExit){
                itemPressed()
                isRelease = false
            }
        }

        onExited: {
            console.log("onExited")
            mousePressed = false
            mousePresseLong = false
            if(isRelease){
                isRelease = false
                return
            }
            isExit = true
        }

        onCanceled: {
            mousePressed = false
            mousePresseLong = false
        }
        onReleased: {
            isRelease = true
            if((mousePressed || mousePresseLong) && !isExit){
                console.log("onReleasedButton")
                if(usingBeepSound){
                    QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_REQUEST_BEEP)
                }
                itemReleased()
            }else
            {
                mousePressed = false
                mousePresseLong = false
            }
            isExit = false
        }
        onPressAndHold: {
            console.log("onPressAndHoldButton")
            if(!isExit){
                mousePresseLong = true
                itemPressAndHold()
            }
        }
    }
    Q_ThemeImage {
        id: icon
        visible: !checkboxBtn.visible
        anchors.left: rect.left
        anchors.leftMargin: 33
        anchors.verticalCenter: rect.verticalCenter
        themeSource: iconSource
    }

    Q_ThemeImage {
        id: checkboxBtn
        anchors.left: rect.left
        anchors.leftMargin: 33
        anchors.verticalCenter: parent.verticalCenter
        width: sourceSize.width
        height: sourceSize.height
        themeSource: isDeleted ?((mousePressed || mousePresseLong) ? defineModel.co_btn_check_on_p : defineModel.co_btn_check_on_n) : ((mousePressed || mousePresseLong) ? defineModel.co_btn_check_off_p : defineModel.co_btn_check_off_n)
    }

    QText {
        id: date
        anchors.left: rect.left
        anchors.leftMargin: AppPHEVModel.isDeleteHistory === 2 ? 93 : 105
        anchors.verticalCenter: rect.verticalCenter
        width: AppPHEVModel.isDeleteHistory === 2 ? 326 : 233
        font.pixelSize: ConstantModel.FONT_SIZE_39
        color: ConstantModel.GENERAL_COLOR_WHITE
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: ConstantModel.FONT_SIZE_33
        font.family: "HKMC_FONT_R"
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    Item {
        id: rangeRec
        anchors.left: date.right
        anchors.leftMargin: AppPHEVModel.isDeleteHistory === 2 ? 33: (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 12 : 8)
        anchors.verticalCenter: rect.verticalCenter
        width: AppPHEVModel.isDeleteHistory === 2 ? 276 : (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 205 : 201)
        height: 108
        QText {
            id: range
            anchors.right: rangeUnit.left
            anchors.rightMargin: AppPHEVModel.isDeleteHistory === 2 ? 17 : (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 15 : 11)
            anchors.verticalCenter: parent.verticalCenter
            font.family: "HKMC_FONT_R"
            font.pixelSize: AppPHEVModel.isDeleteHistory === 2 ? ConstantModel.FONT_SIZE_45 : ConstantModel.FONT_SIZE_42
            color: HomeThemeHelper.selectedTextEVColor
            horizontalAlignment: Text.AlignRight
        }
        QText {
            id: rangeUnit
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 4
            font.family: "HKMC_FONT_R"
            font.pixelSize: ConstantModel.FONT_SIZE_33
            color: HomeThemeHelper.selectedTextEVColor
            horizontalAlignment: Text.AlignRight
            text:
            {//20170801007_Add Begin
                if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH || AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM )
                {
                    return TranslationsModel.STR_EV_UNIT_KM
                }else
                {
                    return TranslationsModel.STR_EV_UNIT_MILE
                }
            }
        }
    }

    Item {
        anchors.left: rangeRec.right
        anchors.leftMargin: AppPHEVModel.isDeleteHistory === 2 ? 33 : (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 35 : 47)
        anchors.verticalCenter: rect.verticalCenter
        width: AppPHEVModel.isDeleteHistory === 2 ? 463 : (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 276 : 272)
        height: 108
        QText {
            id: avg
            anchors.right: avgUnit.left
            anchors.rightMargin:  AppPHEVModel.isDeleteHistory === 2 ? 17: (AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC ? 15 : 11)
            anchors.verticalCenter: parent.verticalCenter
            font.family: "HKMC_FONT_R"
            font.pixelSize:  AppPHEVModel.isDeleteHistory === 2 ? ConstantModel.FONT_SIZE_45 : ConstantModel.FONT_SIZE_42
            color: HomeThemeHelper.selectedTextEVColor
            horizontalAlignment: Text.AlignRight
        }
        QText {
            id: avgUnit
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 4
            font.family: "HKMC_FONT_R"
            font.pixelSize: ConstantModel.FONT_SIZE_33
            color: HomeThemeHelper.selectedTextEVColor
            horizontalAlignment: Text.AlignRight
            text: AppPHEVModel.ecotype === APPENUMS.E_ECOCAR_PHEV ? AppPHEVModel.unitFuelHEV :   AppPHEVModel.unit//20170801007_Modify
        }
    }

    Component.onCompleted: {
        if(width === 0)
            width = rect.width
        if(height === 0)
            height = rect.height
    }

}
