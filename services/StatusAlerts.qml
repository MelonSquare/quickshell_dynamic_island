pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import QtQuick

// Conditions that get their own circle beside the pill
Singleton {
    id: root

    readonly property real lowLevel: 0.2   // battery levels are 0..1

    readonly property bool batteryLow: {
        const b = UPower.displayDevice
        return b.ready && b.isLaptopBattery && UPower.onBattery
            && b.percentage <= lowLevel
    }

    // Only devices that report a battery level
    readonly property bool bluetoothLow: Bluetooth.devices.values.some(
        d => d.connected && d.batteryAvailable && d.battery <= lowLevel)

    // No wired or Wi-Fi device is connected
    readonly property bool offline: !Networking.devices.values.some(d => d.connected)

    // Ignore short drops, and the empty device list at startup
    property bool offlineLongEnough: false
    onOfflineChanged: if (!offline) offlineLongEnough = false

    Timer {
        interval: 3000
        running: root.offline
        onTriggered: root.offlineLongEnough = true
    }

    readonly property var list: [
        batteryLow && { key: "status-battery", glyph: "\uf243" },           // nf-fa-battery_quarter
        bluetoothLow && { key: "status-bluetooth", glyph: "\udb80\udcaf" }, // nf-md-bluetooth
        offline && offlineLongEnough
            && { key: "status-network", glyph: "\udb81\uddaa" },             // nf-md-wifi_off
        CountdownState.active && { key: "status-timer", glyph: "\uea75" }
    ].filter(Boolean)
}
