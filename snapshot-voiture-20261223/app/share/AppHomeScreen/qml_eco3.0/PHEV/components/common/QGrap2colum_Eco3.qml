import QtQuick 2.0
import APPENUMS             1.0

Item {
    id: two_colum
    width: 172
    height: 427
    property alias economy_value: ev_economy_value.text
    property alias date: date_.text
    property string range: ""
    property int max_value: 30
    property int minimum_height: 11 // height top + mid + bottom
    property bool isKMC: AppPHEVModel.currentBuyer === APPENUMS.E_BUYER_KMC

    Q_ThemeImage{
        id:line
        anchors.right: parent.right
        anchors.top: parent.top
        themeSource: defineModel.ev_etc_eco_driving_line_03
    }
    QText{
        id:ev_economy_value
        font.pixelSize: 27
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        anchors.left: parent.left
        anchors.leftMargin: 57
        anchors.verticalCenter:  eco.top
        anchors.verticalCenterOffset: -27
        color: isKMC ? "#17beb0" : "#07abe8"
        width: 60
    }

    QText{
        id: date_
        font.pixelSize: 24
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        anchors.left: parent.left
        anchors.verticalCenter:  parent.bottom
        anchors.verticalCenterOffset: -70
        color: HomeThemeHelper.fifthTextPHEVColor
        width: 171
    }
    QText{
        id: range_
        font.pixelSize: 36
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        anchors.left: parent.left
        anchors.verticalCenter:  parent.bottom
        anchors.verticalCenterOffset: -26
        text:
        {
            if(AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KM_KWH || AppPHEVModel.unitForDrivingHistory === APPENUMS.E_DRIVING_HISTORY_EV_KWH_KM )
            {
                return range + " " + TranslationsModel.STR_EV_UNIT_KM
            }else
            {
                return range + " " + TranslationsModel.STR_EV_UNIT_MILE
            }
        }
        color: HomeThemeHelper.firstTextPHEVColor
        width: 171
    }

    Item{
        id: eco
        visible: !isKMC
        height:Number(economy_value) >= max_value ? 282 : Number(economy_value) * 282 / max_value < minimum_height ? minimum_height
                                                                                                                           : Number(economy_value) * 282 / max_value
        width: 24
        clip: true
        anchors.left: parent.left
        anchors.leftMargin: 75
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 101
        Q_ThemeImage{
            id: drivingGraph
            height:282
            width: 24
            themeSource: defineModel.ev_etc_eco_driving_graph
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
        }
    }
    Q_3ImageVertical{
        id: drivingGraph_KMC
        visible: isKMC
        height:Number(economy_value) >= max_value ? 282 : Number(economy_value) * 282 / max_value < minimum_height ? minimum_height
                                                                                                                           : Number(economy_value) * 282 / max_value
        width: 24
        imagePattern: "ev/ev_etc_eco_driving_graph"
        anchors.left: parent.left
        anchors.leftMargin: 75
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 101
    }

}

