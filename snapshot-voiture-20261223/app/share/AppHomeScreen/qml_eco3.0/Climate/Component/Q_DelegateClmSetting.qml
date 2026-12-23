import QtQuick 2.0
import HMIEVENTS 1.0
import AppHome_Enum 1.0
import "../../component/common"

Q_Button_ClmSetting {
    id: btn
    iconWidth: btn.width
    width: 630
    height: 108
    visible: _visible
    allowSelect: false
    mouseEnable: true
    usingBeepSound: true
    isSelectedRoot: itemSelected
    wLine: parent.width
    themeHelperImages: getThemHelperImages(_default)

    property bool checkboxState: false
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    property int numItemTop:  -1
    property int numItemBottom: -1
    property string textDisplay: ""
    property bool itemSelected: false
    property alias fontSpacing: txtNormal.fontSpacing
    property int _default: txtNormal.lineCount > 2? 147 : 108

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
    property var colorTilte: [
        isDay? ConstantModel.ECO_DAY_TEXT_COLOR : ConstantModel.ECO_NIGHT_TEXT_COLOR,      // Normal
        isDay? "#62797f" : "#b6c1c8",      // Select
        isDay? "#62797f" : "#b6c1c8",      // Press
        isDay? "#62797f" : "#b6c1c8",      // Disable
        isDay? "#62797f" : "#b6c1c8"      // Focus
    ]

    function getThemHelperImages(btnHeight){
        switch(btnHeight){
            case 108:
                return btn.themHelperImageContentLevel2[0]
            case 141:
                return btn.themHelperImageContentLevel2[1]
            case 147:
                return btn.themHelperImageContentLevel2[2]
            case 174:
                return btn.themHelperImageContentLevel2[3]
            case 180:
                return btn.themHelperImageContentLevel2[4]
            case 186:
                return btn.themHelperImageContentLevel2[5]
            case 207:
                return btn.themHelperImageContentLevel2[6]
            case 213:
                return btn.themHelperImageContentLevel2[7]
            case 219:
                return btn.themHelperImageContentLevel2[8]
            case 225:
                return btn.themHelperImageContentLevel2[9]
            case 246:
                return btn.themHelperImageContentLevel2[10]
            case 252:
                return btn.themHelperImageContentLevel2[11]
            case 285:
                return btn.themHelperImageContentLevel2[12]
            default:
                return btn.themHelperImageContentLevel2[12]
        }
    }
    Q_LineHorizontal{
        id: lineTopIndex
        anchors.bottom: parent.top
        width: parent.width
        //visible: numItemTop === index
    }
    Q_MarqueeText {
        id: txtNormal
        property string displayText: text.text
        anchors {
            left: parent.left;
            leftMargin: 105
            verticalCenter: parent.verticalCenter
        }
        width: text.width
        text.text: ""
        text.width: 503
        fontSize: ConstantModel.FONT_SIZE_39
        text.color: isActived ? colorTilte[btn.status] : colorTilte[_DISABLED]
        opacity: isActived ? 1: 0.2
        isFocus: btn.forceFocus
        text.horizontalAlignment: Text.AlignLeft
        fontBold: false
        onDisplayTextChanged: {
            if(txtNormal.text.text === "") return
            txtNormal.fontSize =  ConstantModel.FONT_SIZE_39
            txtNormal.lHeight = ConstantModel.FONT_SIZE_39
            if(txtNormal.lineCount > 2){
                txtNormal.fontSize =  ConstantModel.FONT_SIZE_36
                txtNormal.lHeight = ConstantModel.FONT_SIZE_36
            }
        }
        Component.onCompleted: {
            txtNormal.text.text = textDisplay
        }
    }

    Q_ThemeImage {
        id: checkboxBtn
        x: 33
        y: (parent.height/2-height/2)
        opacity: isActived ? 1 : 0.3
        width: 60
        height: sourceSize.height
        themeSource: getSourceCheckBox()
    }

    function getSourceCheckBox()
    {
        if(checkboxState)
        {
            if(!mouseEnable) return defineModel.co_btn_check_on_d
            else if(isPressed()) return defineModel.co_btn_check_on_p
            else return defineModel.co_btn_check_on_n

        }else{
            if(!mouseEnable) return defineModel.co_btn_check_off_d
            else if(isPressed()) return defineModel.co_btn_check_off_p
            else return defineModel.co_btn_check_off_n
        }
    }
}
