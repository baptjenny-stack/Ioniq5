import QtQuick 2.0
import HMIEVENTS 1.0
import APPENUMS  1.0

import "../common"
import "../../components"
import ".."


Q_Button_6States_PHEV {
    id: btn
    iconWidth: btn.width
    width: 905
    height:  108
    allowSelect: true
    mouseEnable: true
    usingBeepSound: true
    isSelectedRoot: isItemSelected && isRadioBtn
    hideLine: true
    wLine: parent.width
    themeHelperImages: getThemeHelperImages(_default)

    property int numItemTop:  -1
    property int numItemBottom: -1
    property bool isListLine: false
    property bool isItemSelected: false
    property int fontSpacing: 0
    property int _default: 108 + loaderText.item.offsetHeight
    property bool isRightMenuLevel1: false
    /*==========================Data==================================*/
    property var itemData;
    property bool isRightPre: false
    property bool isActived: typeof itemData.itemEnabled != 'undefined' ? itemData.itemEnabled : false
    property bool isCheckbox: typeof itemData.delegateType != 'undefined' ? itemData.delegateType == APPENUMS.PHEV_BTN_DLG_CHECKBOX : false
    property bool isArrowR:   typeof itemData.delegateType != 'undefined' ? itemData.delegateType != APPENUMS.PHEV_BTN_DLG_CHECKBOX && itemData.delegateType != APPENUMS.PHEV_BTN_DLG_RADIO && itemData.delegateType != APPENUMS.PHEV_BTN_DLG_NO_ARROW : false
    property bool isPreview:  typeof itemData.delegateType != 'undefined' ? itemData.delegateType == APPENUMS.PHEV_BTN_DLG_PREVIEW : false
    property bool isRadioBtn: typeof itemData.delegateType != 'undefined' ? itemData.delegateType == APPENUMS.PHEV_BTN_DLG_RADIO : false
    property bool isHasGuideText: typeof itemData.desc != 'undefined' ? itemData.desc !== "" : false
    property string label: typeof itemData.label != 'undefined' ? itemData.label : ""
    property string extraData: typeof itemData.preViewTxt != 'undefined' ? itemData.preViewTxt : ""
    property int idx: typeof itemData.idx != 'undefined' ? itemData.idx : 0
    visible: typeof itemData.itemVisible != 'undefined' ? itemData.itemVisible : false
    isDisable: !isActived
    /*==========================Data==================================*/
    property  var themHelperImageContentLevel2: [
        ['', defineModel.co_btn_bg_list_t2_108_s, defineModel.co_btn_bg_list_t2_108_p, '', defineModel.co_btn_bg_list_t2_108_f, defineModel.co_btn_bg_list_t2_108_sf],
        ['', defineModel.co_btn_bg_list_t2_141_s, defineModel.co_btn_bg_list_t2_141_p, '', defineModel.co_btn_bg_list_t2_141_f, defineModel.co_btn_bg_list_t2_141_sf],
        ['', defineModel.co_btn_bg_list_t2_147_s, defineModel.co_btn_bg_list_t2_147_p, '', defineModel.co_btn_bg_list_t2_147_f, defineModel.co_btn_bg_list_t2_147_sf],
        ['', defineModel.co_btn_bg_list_t2_174_s, defineModel.co_btn_bg_list_t2_174_p, '', defineModel.co_btn_bg_list_t2_174_f, defineModel.co_btn_bg_list_t2_174_sf],
        ['', defineModel.co_btn_bg_list_t2_180_s, defineModel.co_btn_bg_list_t2_180_p, '', defineModel.co_btn_bg_list_t2_180_f, defineModel.co_btn_bg_list_t2_180_sf],
        ['', defineModel.co_btn_bg_list_t2_186_s, defineModel.co_btn_bg_list_t2_186_p, '', defineModel.co_btn_bg_list_t2_186_f, defineModel.co_btn_bg_list_t2_186_sf],
        ['', defineModel.co_btn_bg_list_t2_207_s, defineModel.co_btn_bg_list_t2_207_p, '', defineModel.co_btn_bg_list_t2_207_f, defineModel.co_btn_bg_list_t2_207_sf],
        ['', defineModel.co_btn_bg_list_t2_213_s, defineModel.co_btn_bg_list_t2_213_p, '', defineModel.co_btn_bg_list_t2_213_f, defineModel.co_btn_bg_list_t2_213_sf],
        ['', defineModel.co_btn_bg_list_t2_219_s, defineModel.co_btn_bg_list_t2_219_p, '', defineModel.co_btn_bg_list_t2_219_f, defineModel.co_btn_bg_list_t2_219_sf],
        ['', defineModel.co_btn_bg_list_t2_225_s, defineModel.co_btn_bg_list_t2_225_p, '', defineModel.co_btn_bg_list_t2_225_f, defineModel.co_btn_bg_list_t2_225_sf],
        ['', defineModel.co_btn_bg_list_t2_246_s, defineModel.co_btn_bg_list_t2_246_p, '', defineModel.co_btn_bg_list_t2_246_f, defineModel.co_btn_bg_list_t2_246_sf],
        ['', defineModel.co_btn_bg_list_t2_252_s, defineModel.co_btn_bg_list_t2_252_p, '', defineModel.co_btn_bg_list_t2_252_f, defineModel.co_btn_bg_list_t2_252_sf],
        ['', defineModel.co_btn_bg_list_t2_285_s, defineModel.co_btn_bg_list_t2_285_p, '', defineModel.co_btn_bg_list_t2_285_f, defineModel.co_btn_bg_list_t2_285_sf],
    ]
    property  var themHelperImageContentLevel1: [
        ['', defineModel.co_btn_bg_list_c_108_s, defineModel.co_btn_bg_list_c_108_p, '', defineModel.co_btn_bg_list_c_108_f, defineModel.co_btn_bg_list_c_108_sf],
        ['', defineModel.co_btn_bg_list_c_141_s, defineModel.co_btn_bg_list_c_141_p, '', defineModel.co_btn_bg_list_c_141_f, defineModel.co_btn_bg_list_c_141_sf],
        ['', defineModel.co_btn_bg_list_c_147_s, defineModel.co_btn_bg_list_c_147_p, '', defineModel.co_btn_bg_list_c_147_f, defineModel.co_btn_bg_list_c_147_sf],
        ['', defineModel.co_btn_bg_list_c_174_s, defineModel.co_btn_bg_list_c_174_p, '', defineModel.co_btn_bg_list_c_174_f, defineModel.co_btn_bg_list_c_174_sf],
        ['', defineModel.co_btn_bg_list_c_180_s, defineModel.co_btn_bg_list_c_180_p, '', defineModel.co_btn_bg_list_c_180_f, defineModel.co_btn_bg_list_c_180_sf],
        ['', defineModel.co_btn_bg_list_c_186_s, defineModel.co_btn_bg_list_c_186_p, '', defineModel.co_btn_bg_list_c_186_f, defineModel.co_btn_bg_list_c_186_sf],
        ['', defineModel.co_btn_bg_list_c_207_s, defineModel.co_btn_bg_list_c_207_p, '', defineModel.co_btn_bg_list_c_207_f, defineModel.co_btn_bg_list_c_207_sf],
        ['', defineModel.co_btn_bg_list_c_213_s, defineModel.co_btn_bg_list_c_213_p, '', defineModel.co_btn_bg_list_c_213_f, defineModel.co_btn_bg_list_c_213_sf],
        ['', defineModel.co_btn_bg_list_c_219_s, defineModel.co_btn_bg_list_c_219_p, '', defineModel.co_btn_bg_list_c_219_f, defineModel.co_btn_bg_list_c_219_sf],
        ['', defineModel.co_btn_bg_list_c_225_s, defineModel.co_btn_bg_list_c_225_p, '', defineModel.co_btn_bg_list_c_225_f, defineModel.co_btn_bg_list_c_225_sf],
        ['', defineModel.co_btn_bg_list_c_246_s, defineModel.co_btn_bg_list_c_246_p, '', defineModel.co_btn_bg_list_c_246_f, defineModel.co_btn_bg_list_c_246_sf],
        ['', defineModel.co_btn_bg_list_c_252_s, defineModel.co_btn_bg_list_c_252_p, '', defineModel.co_btn_bg_list_c_252_f, defineModel.co_btn_bg_list_c_252_sf],
        ['', defineModel.co_btn_bg_list_c_285_s, defineModel.co_btn_bg_list_c_285_p, '', defineModel.co_btn_bg_list_c_285_f, defineModel.co_btn_bg_list_c_285_sf],
    ]
    property var colorTilte: [
        HomeThemeHelper.normalTextRadioBtnColor,        // Normal
        HomeThemeHelper.selectedTextRadioBtnColor,      // Select
        HomeThemeHelper.pressTextRadioBtnColor,         // Press
        HomeThemeHelper.disableTextRadioBtnColor,       // Disable
        HomeThemeHelper.focusTextRadioBtnColor,         // Focus
        HomeThemeHelper.selectedTextRadioBtnColor,      // Select Focus
    ]
    property var colorDesc: [
        HomeThemeHelper.normalDescTextRadioBtnColor,        // Normal
        HomeThemeHelper.selectedDescTextRadioBtnColor,      // Select
        HomeThemeHelper.pressDescTextRadioBtnColor,         // Press
        HomeThemeHelper.disableDescTextRadioBtnColor,       // Disable
        HomeThemeHelper.focusDescTextRadioBtnColor,         // Focus
        HomeThemeHelper.selectedDescTextRadioBtnColor,      // Select Focus
    ]

    property var imagesSelectedRadio: [
        defineModel.co_btn_radio_on_n,          // Normal
        defineModel.co_btn_radio_on_n,          // Select
        defineModel.co_btn_radio_on_p,          // Press
        defineModel.co_btn_radio_on_d,          // Disable
        defineModel.co_btn_radio_on_f,          // Focus
        defineModel.co_btn_radio_on_f           // Focus Select
    ]

    property var imagesUnselectedRadio: [
        defineModel.co_btn_radio_off_n,          // Normal
        defineModel.co_btn_radio_off_n,          // Select
        defineModel.co_btn_radio_off_p,          // Press
        defineModel.co_btn_radio_off_d,          // Disable
        defineModel.co_btn_radio_off_f,          // Focus
        defineModel.co_btn_radio_off_f           // Focus Select
    ]

    property var imagesCheckedCheckbox: [
        defineModel.co_btn_check_on_n,          // Normal
        defineModel.co_btn_check_on_n,          // Select
        defineModel.co_btn_check_on_p,          // Press
        defineModel.co_btn_check_on_d,          // Disable
        defineModel.co_btn_check_on_f,          // Focus
        defineModel.co_btn_check_on_f           // Focus Select
    ]

    property var imagesUncheckedCheckbox: [
        defineModel.co_btn_check_off_n,          // Normal
        defineModel.co_btn_check_off_n,          // Select
        defineModel.co_btn_check_off_p,          // Press
        defineModel.co_btn_check_off_d,          // Disable
        defineModel.co_btn_check_off_f,          // Focus
        defineModel.co_btn_check_off_f           // Focus Select
    ]


    function getThemeHelperImages(btnHeight){
        switch(btnHeight){
        case 108:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[0] : btn.themHelperImageContentLevel2[0]
        case 141:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[1] : btn.themHelperImageContentLevel2[1]
        case 147:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[2] : btn.themHelperImageContentLevel2[2]
        case 174:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[3] : btn.themHelperImageContentLevel2[3]
        case 180:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[4] : btn.themHelperImageContentLevel2[4]
        case 186:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[5] : btn.themHelperImageContentLevel2[5]
        case 207:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[6] : btn.themHelperImageContentLevel2[6]
        case 213:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[7] : btn.themHelperImageContentLevel2[7]
        case 219:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[8] : btn.themHelperImageContentLevel2[8]
        case 225:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[9] : btn.themHelperImageContentLevel2[9]
        case 246:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[10] : btn.themHelperImageContentLevel2[10]
        case 252:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[11] : btn.themHelperImageContentLevel2[11]
        case 285:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[12] : btn.themHelperImageContentLevel2[12]
        default:
            return isRightMenuLevel1 ? btn.themHelperImageContentLevel1[12] : btn.themHelperImageContentLevel2[12]
        }
    }

    Q_LineImage {
        id: lineTopIndex
        anchors.bottom: parent.top
        width: parent.width
        visible: numItemTop === index
    }

    Loader {
        id: loaderText
        anchors.verticalCenter: parent.verticalCenter
        sourceComponent: {
            if(isPreview) {
                return delegatePreview
            } else if(isHasGuideText) {
                return delegateHaveGuide
            } else {
                return delegateNormal
            }
        }
    }

    Loader {
        id: loaderBtnLeft
        y: isHasGuideText ? loaderText.item.offsetButton : btn.height/2 - height/2
        anchors {
            left: btn.left
            leftMargin: 33
        }
        sourceComponent: {
            if(isRadioBtn) {
                return radioBtn
            } else if (isCheckbox) {
                return checkboxBtn
            } else return undefined
        }
    }

    Loader {
        id: loaderIconRight
        anchors {
            verticalCenter: btn.verticalCenter
            right: btn.right
            rightMargin: 33
        }
        sourceComponent: {
            if(isArrowR) {
                return arrowRight
            } else return undefined
        }
    }

    Component{
        id: delegateNormal
        Q_MarqueeText {
            id: txtNormal
            x: isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? 105 : 33
            text.text: TranslationsModel.getDefineLocalize(label)
            text.width: isArrowR ? (isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? (btn.width - 216) : (btn.width - 132))
                                 : (isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? (btn.width - 138) : (btn.width - 33 * 2))
            width: text.width
            fontSize: 39
            text.color: isActived? colorTilte[btn.state] : colorTilte[_DISABLED]
            opacity: isActived? 1 : 0.2
            isFocus: btn.forceFocus
            text.horizontalAlignment: Text.AlignLeft
            fontBold: false
            fontSpacing: btn.fontSpacing
            property int offsetHeight: txtNormal.text.contentHeight - fontSize
        }
    }

    Component{
        id: delegatePreview
        QItem{
            width: btn.width
            height: txtPreView.height + (extraData == "" ? 0: preContent.height) + 11
            property int offsetHeight: (txtPreView.text.contentHeight - txtPreView.fontSize) + (preContent.text.contentHeight - preContent.fontSize)
            Q_MarqueeText {
                id: txtPreView
                x: 33
                text.text: TranslationsModel.getDefineLocalize(label)
                width: text.width
                text.width: isArrowR ? (parent.width - 144)
                                     : isRightPre ? (parent.width - preContent.width - 126)
                                                  : (parent.width - 33 * 2)
                fontSize: 39
                text.color: isActived? colorTilte[btn.state] : colorTilte[_DISABLED]
                opacity: isActived? 1 : 0.2
                isFocus: btn.forceFocus
                fontBold: false
                clip: false
            }

            Q_MarqueeText {
                id: preContent
                anchors.left: isRightPre ? txtPreView.right : parent.left
                anchors.leftMargin: isRightPre ? 60 : 33
                y: isRightPre ? txtPreView.y : txtPreView.y + txtPreView.height + 11
                width: isRightPre ? text.width : txtPreView.width
                text.width: preContent.width
                text.text: isPreview ? TranslationsModel.getDefineLocalize(extraData) : ""
                fontSize: 33
                lHeight: 33
                text.color: isActived? colorDesc[btn.state] : colorDesc[_DISABLED]
                opacity: isActived? 1 : 0.2
                text.horizontalAlignment: isRightPre ?  Text.AlignRight : Text.AlignLeft
                isFocus: btn.forceFocus
            }
        }
    }

    Component{
        id: delegateHaveGuide
        QItem{
            id: textHaveGuide
            width: btn.width
            height: txtNormalHaveGuide.height + txtGuide.height + 11
            property int offsetHeight: (txtNormalHaveGuide.text.contentHeight - txtNormalHaveGuide.fontSize) + (txtGuide.text.contentHeight - txtGuide.fontSize)
            property int offsetButton: (txtNormalHaveGuide.lineCount - 1)*19
            Q_MarqueeText {
                id: txtNormalHaveGuide
                x: isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? 105 : 33
                text.text: TranslationsModel.getDefineLocalize(label)
                width: text.width
                text.width: isArrowR ? (isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? (parent.width - 216) : (parent.width - 132))
                                     : (isCheckbox || (typeof(isRadioBtn) == 'undefined' ? false : isRadioBtn) ? (parent.width - 138) : (parent.width - 33 * 2))
                fontSize: 39
                text.color: isActived? colorTilte[btn.state] : colorTilte[_DISABLED]
                opacity: isActived? 1 : 0.2
                isFocus: btn.forceFocus
                fontBold: false
                clip: false
            }

            Q_MarqueeText {
                id: txtGuide
                anchors.left: txtNormalHaveGuide.left
                y: txtNormalHaveGuide.y + txtNormalHaveGuide.height + 11
                width: isRightPre ? text.width : txtNormalHaveGuide.width
                text.width: txtNormalHaveGuide.width
                text.text: TranslationsModel.getDefineLocalize(itemData.desc)
                fontSize: 33
                lHeight: 33
                text.color: isActived? colorDesc[btn.state] : colorDesc[_DISABLED]
                opacity: isActived? 1 : 0.2
                text.horizontalAlignment: isRightPre ?  Text.AlignRight : Text.AlignLeft
                isFocus: btn.forceFocus
            }
        }
    }

    Component {
        id: checkboxBtn
        Q_ThemeImage {
            width: 60
            height: sourceSize.height
            themeSource: getCheckIcon(idx) ? imagesCheckedCheckbox[btn.state]: imagesUncheckedCheckbox[btn.state]
        }
    }

    Component{
        id: radioBtn
        Q_ThemeImage {
            width: sourceSize.width
            height: sourceSize.height
            themeSource: isItemSelected ? imagesSelectedRadio[btn.state] : imagesUnselectedRadio[btn.state]
        }
    }

    Component{
        id: arrowRight
        Q_ThemeImage {
            width: sourceSize.width
            height: sourceSize.height
            themeSource: isActived ? defineModel.co_ic_my_arrow_n : defineModel.co_ic_my_arrow_d
        }
    }
}
