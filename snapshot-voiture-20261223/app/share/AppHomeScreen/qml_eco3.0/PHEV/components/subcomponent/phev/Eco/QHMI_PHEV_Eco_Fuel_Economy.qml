import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import GraphPainter         1.0
import AppHome_Enum         1.0
import "../../../../components/common"
import "../../../../components/common/ev"

Item {
    /********************************************* ID ***************************************************/
    id: root
    height : 540
    width : isFullMode ? 1545 : 905
    property string elecUnit: "kW"


    readonly property bool isFullMode: AppHomeModel.isFullMode && DEVICE_WIDTH === ConstantModel.SCREEN_FULL_WIDTH
    property var horValues:  [5,10,15,20,25,30,35,40,45,50,55,60]
    property var verValues:  AppPHEVModel.unitFuelHEV === "MPG" ? [75, 50, 25] : AppPHEVModel.unitFuelHEV === "L/100km" ? [15, 10, 5] : [30, 20, 10]
    property var verValues_electric:  [15, 10, 5]
    property var avgFCL_Line: AppPHEVModel.unitFuelHEV === "MPG" ? (AppPHEVModel.avgFCL >= 75 ? 75 :AppPHEVModel.avgFCL)
                                                                 : (AppPHEVModel.unitFuelHEV === "L/100km" ? (AppPHEVModel.avgFCL >= 15 ? 15 :AppPHEVModel.avgFCL)
                                                                                                           : (AppPHEVModel.avgFCL >= 30 ? 30 :AppPHEVModel.avgFCL))

    //property var verValuesWide: [TranslationsModel.STR_HEV_POPUP_NOW,5,10,15,20,25,30,35,40,45]

    QEvButtonBoxExtendnew{
        id: idBtnReset
        imagePattern: "ev/ev_btn_bg_h72"
        y : 6
        anchors.right: parent.right
        anchors.rightMargin: isFullMode ? 18 : 9
        btnWidth: labelWidth + 36
        btnHeight: 72
        label: TranslationsModel.STR_HEV_RESET
        labelSize: ConstantModel.FONT_SIZE_39
        widthLeftMultiple: 1.5
        widthRightMultiple: 1.2//max
        heightBottomMultiple: 1.5
        heightTopMultiple: 1.5
        onReleased: {
            console.log("[3] Reset Fuel Economy")
            AppPHEVModel.popupCtrl = APPENUMS.E_POPUP_FUEL_ECONOMY_RESET_GRAPH
            QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_SHOW_POPUP_YESNOECODRIVING)
        }

    }

    QText {
        id: txt_unit
        font.pixelSize: ConstantModel.FONT_SIZE_24
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        anchors.verticalCenter: idBtnReset.verticalCenter
        anchors.verticalCenterOffset: -2
        anchors.right: idBtnReset.left
        anchors.rightMargin: 51
        color: HomeThemeHelper.selectedTextEVColor
        text: AppPHEVModel.unitFuelHEV
    }

    QText {
        id: txt_val
        font.pixelSize: ConstantModel.FONT_SIZE_42
        anchors.verticalCenter: txt_unit.verticalCenter
        anchors.verticalCenterOffset: -6
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        anchors.right: txt_unit.right
        anchors.rightMargin: txt_unit.width + 17
        color: HomeThemeHelper.selectedTextEVColor
        text: (AppPHEVModel.avgFCL < 0) ? "--.-" : ((AppPHEVModel.avgFCL < 100) ? (AppPHEVModel.avgFCL).toFixed(1): (AppPHEVModel.avgFCL).toFixed(0))
    }

    QText {
        id: txt_average
        font.pixelSize: ConstantModel.FONT_SIZE_30
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        anchors.right: txt_val.right
        anchors.rightMargin: txt_val.width + 37
        anchors.verticalCenter: txt_val.verticalCenter
        anchors.verticalCenterOffset: -1
        text: TranslationsModel.STR_PHEV_ECO_AVERAGE
    }

    Q_ThemeImage {
        anchors.right: txt_average.left
        anchors.rightMargin: 10
        anchors.verticalCenter: txt_average.verticalCenter
        themeSource: defineModel.phev_etc_indi_aver
    }

    Item{
        id: idFuelEngine
        anchors
        {
            left: parent.left
            leftMargin: 33
            top: parent.top
            topMargin: 63
        }
        width: isFullMode ? 1512 : 872
        height: 195

        QText {
            id: txt_fuel_engine_use
            font.pixelSize: ConstantModel.FONT_SIZE_27
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 10
            text: TranslationsModel.STR_PHEV_FUEL_ENGINE_USE
        }

        QText{
            id: idVerUnit
            anchors
            {
                right: parent.left
                rightMargin: -84
                bottom: parent.bottom
            }
            height: ConstantModel.FONT_SIZE_21
            font.pixelSize: ConstantModel.FONT_SIZE_21
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            color: ConstantModel.GENERAL_COLOR_GREY
            text: AppPHEVModel.unitFuelHEV
        }

        // Vertical unit
        Column{
            id: idVerValue
            anchors
            {
                left: parent.left
                leftMargin: 57
                top: txt_fuel_engine_use.verticalCenter
                topMargin: 43
            }
            spacing: 16

            Repeater{
                model: verValues.length//AppPHEVModel.fullMode ? verValuesWide.length : verValues.length
                delegate:
                    Item{
                    width: 27
                    height: ConstantModel.FONT_SIZE_23
                    QText {
                        width: 27
                        height: ConstantModel.FONT_SIZE_23
                        font.pixelSize: ConstantModel.FONT_SIZE_23
                        text: verValues[index]
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                        color: ConstantModel.GENERAL_COLOR_GREY
                    }
                }
            }
        }

        // Average line
        Q_ThemeImage{
            id: averageLineID
            anchors.left: parent.left
            anchors.leftMargin: 100
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: (AppPHEVModel.avgFCL >= 0) ? (AppPHEVModel.unitFuelHEV === "MPG" ? (182 - 1.6 * avgFCL_Line)
                                                                                                           : (AppPHEVModel.unitFuelHEV === "L/100km" ? (182 - 8 * avgFCL_Line) : (182 - 4 * avgFCL_Line))) : 182 //180/45
            visible: AppPHEVModel.avgFCL >= 0
            themeSource: defineModel.ev_etc_eco_aver_line_02
        }

        Q_ThemeImage{
            anchors
            {
                left: parent.left
                leftMargin: 127
                top: parent.top
                topMargin: 62
            }
            themeSource: defineModel.ev_etc_eco_graph_bg

            GraphPainter{
                id : _graphArea
                anchors
                {
                    left: parent.left
                    leftMargin: 38 - 7.5
                    top: parent.top
                    topMargin: -7.5
                }

                width: 1330 + 15
                height: 120 + 15
                numPoints: 26
                yMax: AppPHEVModel.unitFuelHEV === "MPG" ? 75 : (AppPHEVModel.unitFuelHEV === "L/100km" ? 15 : 30)
                imageSeed: "#f1ff0f"
                checkmodel: 1 //DL3_MQ4
                rawData: AppPHEVModel.listAvgFCI
                onRawDataChanged: {
                    _graphArea.requestUpdate()
                }

                visible: AppPHEVModel.avgFCL !== -2

                Connections
                {
                    target: AppPHEVModel
                    onUnitFuelHEVChanged: _graphArea.requestUpdate()
                }
            }
        }
    }

    Item{
        id: idElectricMotor
        anchors
        {
            left: idFuelEngine.left
            top: idFuelEngine.bottom
            topMargin: 31
        }
        width: isFullMode ? 1512 : 872
        height: 251

        QText {
            id: txt_electric_motor_use
            font.pixelSize: ConstantModel.FONT_SIZE_27
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: 10
            text: TranslationsModel.STR_PHEV_ELECTRIC_MOTOR_USE
        }

        QText{
            id: idNow
            anchors
            {
                left: parent.left
                leftMargin: 127
                verticalCenter: parent.bottom
                verticalCenterOffset: -39
            }
            width: 76
            height: ConstantModel.FONT_SIZE_23
            font.pixelSize: ConstantModel.FONT_SIZE_23
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: ConstantModel.GENERAL_COLOR_GREY
            text: TranslationsModel.STR_HEV_POPUP_NOW
        }

        //horizontal time
        Row{
            id: idHorTime_electric
            anchors
            {
                left: idNow.right
                leftMargin: 55
                verticalCenter: idNow.verticalCenter
            }
            spacing: 79
            Repeater{
                model: horValues.length
                Item{
                    width: 27; height: ConstantModel.FONT_SIZE_23
                    QText{
                        width: 27
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: ConstantModel.FONT_SIZE_23
                        text: horValues[index]
                        color: ConstantModel.GENERAL_COLOR_GREY
                    }
                }
            }
        }

        QText{
            anchors
            {
                right: parent.right
                rightMargin: 9
                verticalCenter: idNow.verticalCenter
            }
            width: 48
            height: ConstantModel.FONT_SIZE_23
            font.pixelSize: ConstantModel.FONT_SIZE_23
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: ConstantModel.GENERAL_COLOR_GREY
            text: TranslationsModel.STR_EV_MIN
        }

        // Vertical unit
        Item{
            id: idVerUnit_electric
            anchors
            {
                left: parent.left
                leftMargin: 57
                verticalCenter: parent.bottom
                verticalCenterOffset: -70
            }
            width: 84
            height: ConstantModel.FONT_SIZE_21
            QText{
                font.pixelSize: ConstantModel.FONT_SIZE_21
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                color: ConstantModel.GENERAL_COLOR_GREY
                text: elecUnit
            }
        }

        Column{
            id: idVerValue_electric
            anchors
            {
                left: parent.left
                leftMargin: 57
                top: txt_electric_motor_use.verticalCenter
                topMargin: 43
            }
            spacing: 16

            Repeater{
                model: verValues_electric.length
                delegate:
                    Item{
                    width: 27
                    height: ConstantModel.FONT_SIZE_23
                    QText {
                        width: 27
                        height: ConstantModel.FONT_SIZE_23
                        font.pixelSize: ConstantModel.FONT_SIZE_23
                        text: verValues_electric[index]
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                        color: ConstantModel.GENERAL_COLOR_GREY
                    }
                }
            }
        }

        Q_ThemeImage{
            anchors
            {
                left: parent.left
                leftMargin: 127
                top: parent.top
                topMargin: 62
            }
            themeSource: defineModel.ev_etc_eco_graph_bg

            GraphPainter{
                id : _graphArea_electric
                anchors
                {
                    left: parent.left
                    leftMargin: 38 - 7.5
                    top: parent.top
                    topMargin: -7.5
                }

                width: 1330 + 15
                height: 120 + 15
                numPoints: 26
                yMax: 15
                imageSeed: "#0dcaca"
                checkmodel: 1 //DL3_MQ4
                rawData: AppPHEVModel.listAvgMGPwr
                onRawDataChanged: {
                    _graphArea.requestUpdate()
                }

                visible: AppPHEVModel.avgFCL !== -2
            }
        }
    }

    Component.onCompleted:
    {
        if(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_ECODRIVING === AppHomeModel.currentScreen)
        {
            if(AppPHEVModel.isReloadCurrentIndex)
            {
                AppPHEVModel.isDeleteHistory = 0
            }
            else if (AppPHEVModel.isDeleteHistory ===1)
                AppPHEVModel.isDeleteHistory = 0
        }
        AppHomeModel.listOptMenu = Qt.binding(function(){return [{indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}]})

        if(HMIEVENTS.EVT_GOTO_SCREEN_PHEV_MAIN === AppHomeModel.currentScreen){
            AppHomeModel.listOptMenu = Qt.binding(function(){return [
                                                                 {indexOptItem: AppHome_Enum.E_OPT_MANUAL,  label: TranslationsModel.STR_HOME_MANUAL + " > " + AppPHEVModel.manualTextEV, isItemSelect: false, isEnabled: true},
                                                                 {indexOptItem: AppHome_Enum.E_OPT_SPLIT_SCREEN,     label: TranslationsModel.STR_HOME_SPLIT_SCREEN, isItemSelect: true,     isEnabled: true}
                                                             ]})
        }
    }
}

