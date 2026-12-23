import QtQuick 2.0

Item {
    width: 200
    height: 100

    property int selfDiagDisp: 0
    property bool isDay: AppHomeModel.dayLightSuffix == "#GUI_DAY"
    Text {
        id: diagDisp
        anchors.centerIn: parent
        font.pixelSize: 45
        font.family: "HKMC_FONT_R"
        color: isDay? "#000000"  : "#FFFFFF"
        width: 138
        text: {
            if(selfDiagDisp > 100 && selfDiagDisp < 256){
                return selfDiagDisp-1
            }
            else if(selfDiagDisp > 10 && selfDiagDisp <= 100 )
            {
                return "0"+(selfDiagDisp-1)
            }
            else if(selfDiagDisp < 11 && selfDiagDisp > 0)
            {
                return "00"+(selfDiagDisp-1)
            }
            else if(selfDiagDisp === 0)
            {
                return ""
            }
        }
    }//diagDisp
}

