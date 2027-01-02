import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 10
    implicitWidth: 420

    // True while a slider is held, so the island must not close
    readonly property bool busy: displayOsd.dragging || soundOsd.dragging || music.dragging

    // Network: a connected cable wins over Wi-Fi
    readonly property var netDevices: Networking.devices.values
    readonly property var wired: netDevices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var wifi: netDevices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetwork: wifi?.networks.values.find(n => n.connected) ?? null

    // Bluetooth: first connected device
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var btDevice: Bluetooth.devices.values.find(d => d.connected) ?? null
    readonly property var earphone: Bluetooth.devices.values.find(
        d => d.connected && d.icon.startsWith("audio-")) ?? null

    // Audio: volume and muted are only valid while the node is tracked
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    readonly property real volume: audio?.volume || 0
    readonly property bool muted: audio?.muted ?? false

    PwObjectTracker { objects: [page.sink] }

    // Brightness can change from keybinds, so re-read it while on screen
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: page.visible
        onTriggered: Brightness.refresh()
    }

    Column {
        // width: parent.width
        width: page.implicitWidth
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        // Header
        Item {
            width: parent.width
            implicitHeight: 24

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uf313"   // nf-linux-nixos
                    color: Theme.accent
                    font.family: "Symbols Nerd Font"
                    font.pixelSize: 18
                }
                ClockWidget {
                    id: timeText
                    anchors.verticalCenter: parent.verticalCenter
                    text: Time.time
                    color: Theme.textBright
                    font.pointSize: 13
                }
                ClockWidget {
                    anchors.baseline: timeText.baseline
                    text: Time.date
                    color: Theme.subtext
                    font.pointSize: 10
                }
            }

            BatteryIndicator {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Network and Bluetooth, side by side
        Row {
            id: cardRow
            readonly property real cardWidth: (width - spacing) / 2

            width: parent.width
            spacing: 8

            ControlCenterCard {
                width: cardRow.cardWidth
                icon: page.wired ? "\uef09" : "\uf1eb"
                content: page.wired ? "Ethernet" : "Wi-Fi"
                host: page.wired ? page.wired.name   // interface name
                    : !Networking.wifiEnabled ? "Off"
                    : page.wifiNetwork?.name ?? "Not connected"
                checkable: !page.wired && page.wifi !== null
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }

            ControlCenterCard {
                width: cardRow.cardWidth
                // nf-md-bluetooth / nf-md-bluetooth_off
                icon: page.adapter?.enabled ? "\udb80\udcaf" : "\udb80\udcb2"
                content: earphone?.batteryAvailable
                       ? `Bluetooth (${Math.round(earphone.battery * 100)}%)`
                       : "Bluetooth"
                host: !page.adapter ? "No adapter"
                    : !page.adapter.enabled ? "Off"
                    : page.btDevice?.name ?? "Not connected"
                checkable: page.adapter !== null
                checked: page.adapter?.enabled ?? false
                onToggled: page.adapter.enabled = !page.adapter.enabled
                onDetailsRequested: Quickshell.execDetached(["blueman-manager"])
            }
        }

        OSD {
            id: displayOsd
            width: parent.width
            visible: Brightness.available
            content: "Display"
            icon: "\uf522"   // nf-oct-sun
            value: Brightness.value
            onMoved: v => Brightness.set(v)
        }

        OSD {
            id: soundOsd
            width: parent.width
            content: AudioOutput.label
            icon: page.muted ? "\ueee8"            // nf-fa-volume_xmark
                : page.volume < 0.01 ? "\uf026"    // nf-fa-volume_off
                : page.volume < 0.5 ? "\uf027"     // nf-fa-volume_low
                : "\uf028"                         // nf-fa-volume_high
            value: page.volume
            onMoved: v => {
                if (!page.sink?.ready || !page.audio)
                    return
                page.audio.muted = false
                page.audio.volume = v
            }
            onDetailsRequested: Quickshell.execDetached(["pavucontrol"])
        }

        MusicPlayerModule {
            id: music
            width: parent.width
        }
    }
}
