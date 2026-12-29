import Quickshell.Services.UPower
import QtQuick

// Hidden on machines without a battery. UPower pushes changes, so no polling.
Row {
    id: indicator

    readonly property var battery: UPower.displayDevice
    readonly property real level: battery.percentage   // 0..1
    readonly property bool low: UPower.onBattery && level <= 0.2

    visible: battery.ready && battery.isLaptopBattery
    spacing: 6

    Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: !UPower.onBattery
        text: "\uf492"   // nf-oct-plug
        color: "#cdd6f4"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 13
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(indicator.level * 100) + "%"
        color: "#cdd6f4"
        font.pixelSize: 12
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        // nf-fa-battery_0 .. battery_4
        text: ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"][Math.round(indicator.level * 4)] ?? "\uf244"
        color: indicator.low ? "#f38ba8" : "#a6e3a1"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16
    }
}
