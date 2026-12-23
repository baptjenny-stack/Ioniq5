import QtQuick 2.0
import HMIEVENTS 1.0
import "../common/ev"

Item {
    id: root
    property bool itemClimateOn: true
    property string btnTextClolor: ""
    property alias btnTextStatusS: text_status
    property alias btnTextDistance: text_value_distance
    property alias btnTextUnit: text_unit_distance
    property alias btnIcon: icon_climate
//    property alias loading: loadingIcon.visible
    property bool loading: false
    property string tyleVal: "BIG_SS_OFF"

    height:itemClimateOn? 85 : 75
    width: text_value_distance.contentWidth + 10 + text_unit_distance.width


    property var tyleItem: switch(tyleVal){
                                case "BIG_SS_OFF"   : return [        24,           60,      30,               58,         -10,       46,]
                                case "BIG_SS_ON"    : return [        24,           60,      30,             56.6,        -9.8,       46,]
                                case "SMALL_SS_OFF" : return [        18,           48,      24,               55,          -7,       40,]
                                case "SMALL_SS_ON"  : return [        18,           48,      24,               55,          -7,       40,]
                                default             : return [        24,           60,      30,               58,         -10,       46,]
                                    //                   [sizeStatus, sizeDistance,sizeUnit,distanceVerticalM,unitVertical,unitWidth,]
                           }
    readonly property int sizeStatus       : 0
    readonly property int sizeDistance     : 1
    readonly property int sizeUnit         : 2
    readonly property int distanceVerticalM: 3
    readonly property int unitVertical     : 4
    readonly property int unitWidth        : 5

    property var tyleItem1000orMore: [        18,           48,      24,               0,           0,        0]
                //                   [sizeStatus, sizeDistance,sizeUnit,distanceVerticalM,unitVertical,unitWidth]


    property bool  checkDistance1000orMore: false




    Q_ThemeImage{
        id: icon_climate
        anchors.top: parent.top
        anchors.left: parent.left
        height: sourceSize.height
        width: sourceSize.width
    }

    QText{
        id:text_status
        anchors.left: icon_climate.right
        anchors.leftMargin: 3
        anchors.verticalCenter: icon_climate.verticalCenter
        width: 50
        font.pixelSize:checkDistance1000orMore ? tyleItem1000orMore[sizeStatus] : tyleItem[sizeStatus]
        color: btnTextClolor
    }

    QText{
        id:text_value_distance
        anchors.left: parent.left
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset:tyleItem[distanceVerticalM]   //DistanceVerticalM
        width: contentWidth
        font.pixelSize:checkDistance1000orMore ? tyleItem1000orMore[sizeDistance] : tyleItem[sizeDistance]
        color: btnTextClolor
//        visible: !loadingIcon.visible
    }

    QText{
        id:text_unit_distance
        anchors.left: text_value_distance.right
        anchors.leftMargin: 3.4
        anchors.verticalCenter: text_value_distance.verticalCenter
        anchors.verticalCenterOffset: - tyleItem[unitVertical]
        width: tyleItem[unitWidth]
        font.pixelSize:checkDistance1000orMore ? tyleItem1000orMore[sizeUnit] : tyleItem[sizeUnit]
        color: btnTextClolor
//        visible: !loadingIcon.visible
    }

//    QEv_IconAnimationLoading{
//        id: loadingIcon
//        anchors.top: icon_climate.bottom
//        anchors.left: icon_climate.left
//        visible: false
//    }
}



