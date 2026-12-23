import QtQuick              2.0
import HMIEVENTS            1.0
import APPENUMS             1.0
import QtGraphicalEffects   1.0
import "../../components/common"
import "../../components/common/ev"
import "../../components/"

Item {
    id: rootContainLeft
    property real itemContentY: lsv.contentY
    property real itemContentHeight: 0
    property real itemHeight: 96
    property int  listCount: lsvCount()
//    property string currentRightQml: getRightQml()
    property string containSource:  ""

    /********************** CONECTION **********************/


    /********************** SIGNALS **********************/

    signal requestRightContain(var sourcePath)
    signal requestRightContainReload(var sourcePath)

    /********************** FUNCTIONS **********************/

    function getModelLeft(){
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return AppPHEVModel.phev_ecoModel
        case APPENUMS.E_EV_LEFT_SETTING:
            return AppPHEVModel.settingModel
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.chargeManModel
        case APPENUMS.E_PHEV_LEFT_ENERGY_INFO:
            return AppPHEVModel.phev_energyInfoModel
        default:
            console.error("Have not model left")
            break
        }

    }

    function getMyMenuCommand()
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return AppPHEVModel.phev_ecoCurrentIndex
        case APPENUMS.E_EV_LEFT_SETTING:
            return AppPHEVModel.settingCurrentIndex
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return AppPHEVModel.chargeManCurrentIndex
        case APPENUMS.E_PHEV_LEFT_ENERGY_INFO:
            return AppPHEVModel.phev_energyInfoCurrentIndex
        default:
            console.error("Have not model left")
            break
        }
    }

    function setMyMenuCommand(data)
    {
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            AppPHEVModel.phev_ecoCurrentIndex = data
            break
        case APPENUMS.E_EV_LEFT_SETTING:
            AppPHEVModel.settingCurrentIndex = data
            break
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            AppPHEVModel.chargeManCurrentIndex = data
            break
        case APPENUMS.E_PHEV_LEFT_ENERGY_INFO:
            AppPHEVModel.phev_energyInfoCurrentIndex = data
            break
        default:
            console.error("Have not model left")
            break
        }
    }

    function lsvCount(){
        var _count = 0;

        for(var i = 0; i < lsv.model.length; i ++){
            _count++
        }
        return _count
    }

    function getContainSource(name){
        switch(AppPHEVModel.leftType){
        case APPENUMS.E_PHEV_LEFT_ECO:
            return "../components/subcomponent/phev/Eco/QHMI_PHEV_Eco_" + name + ".qml"
        case APPENUMS.E_EV_LEFT_SETTING:
            return "../components/subcomponent/ev/Setting/QHMI_EV_Setting_" + name + ".qml"
        case APPENUMS.E_EV_LEFT_CHARGE_MANAGEMENT:
            return "../components/subcomponent/ev/ChargeManagement/QHMI_EV_ChargeMan_" + name + ".qml"
        case APPENUMS.E_PHEV_LEFT_ENERGY_INFO:
            return "../components/subcomponent/phev/EnergyInformation/QHMI_PHEV_EnergyInfo_" + name + ".qml"
        default:
            console.error("Have not contain source")
            break
        }

    }

    /********************** UI **********************/

    ListView{
        id: lsv
        readonly property int delegateWidth: 624
        anchors.top: parent.top
        anchors.topMargin: 12
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: 1254
        height: 96
        snapMode: ListView.SnapToItem
        model: getModelLeft()
        boundsBehavior: Flickable.StopAtBounds
        orientation: ListView.Horizontal
        spacing: 6
        delegate:
            QDelegateTop{
            id: delegateID
            btnWidth: lsv.delegateWidth
            anchors.top: parent.top
            height: 96
            dlgLabel: TranslationsModel.getDefineLocalize(model.modelData.label)
            isSelected: lsv.currentIndex == index
            onVisibleChanged: {
                delegateID.width = delegateID.visible ? btnWidth : 0
            }
            onWidthChanged: {
                if(!visible) btnWidth = 0;
            }

            onReleased: {
                lsv.currentIndex = index
                setMyMenuCommand(index)
                console.log("released: mymenuCommand " + getMyMenuCommand())
                console.log("released: AppPHEVModel.phev_ecoCurrentIndex " + AppPHEVModel.phev_ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " + AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex + "AppPHEVModel.phev_energyInfoCurrentIndex " + AppPHEVModel.phev_energyInfoCurrentIndex)
            }
        }

        onCurrentIndexChanged: {
            if(lsv.currentIndex >= 0)
                rootContainLeft.containSource = getContainSource(lsv.model[lsv.currentIndex].qmlSource)//requestRightContain(lsv.model[lsv.currentIndex].qmlSource)
            lsv.positionViewAtIndex(lsv.currentIndex, ListView.Contain)
        }
    }

    Component.onCompleted: {
        lsv.currentIndex = getMyMenuCommand()
        lsvCount()
        console.log("1 AppPHEVModel.phev_ecoCurrentIndex " + AppPHEVModel.phev_ecoCurrentIndex + "AppPHEVModel.settingCurrentIndex " + AppPHEVModel.settingCurrentIndex + "AppPHEVModel.chargeManCurrentIndex " + AppPHEVModel.chargeManCurrentIndex + "AppPHEVModel.phev_energyInfoCurrentIndex " + AppPHEVModel.phev_energyInfoCurrentIndex)
    }
}
