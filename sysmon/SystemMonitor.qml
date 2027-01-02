import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: window

    property bool open: false
    readonly property int panelWidth: 560
    readonly property int gap: 12
    readonly property int slideTime: 250
    signal dismissed

    function close(): void { open = false; unload.restart() }
    function reopen(): void { unload.stop(); open = true; table.forceActiveFocus() }

    anchors.left: true          // no top/bottom anchor = vertically centred
    implicitWidth: panelWidth + gap
    implicitHeight: content.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs_sysmon"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Component.onCompleted: Qt.callLater(window.reopen)

    // Unload after the slide-out has finished
    Timer {
        id: unload
        interval: window.slideTime
        onTriggered: window.dismissed()
    }

    SysStats { id: stats }

    Column {
        id: content
        width: window.panelWidth
        x: window.open ? window.gap : -width
        spacing: 12

        Behavior on x {
            NumberAnimation { duration: window.slideTime; easing.type: Easing.OutCubic }
        }

        Row {
            spacing: 12

            UsageCell {
                width: (window.panelWidth - 12) / 2
                target: "CPU"
                icon: "\uf4bc"      // nf-oct-cpu
                percentage: stats.cpu
                detail: isNaN(stats.temperature) ? "No sensor" : Math.round(stats.temperature) + "°C"
                fillColor: "#89b4fa"
            }
            UsageCell {
                width: (window.panelWidth - 12) / 2
                target: "Memory"
                icon: "\uefc5"      // nf-fa-memory
                percentage: stats.memPercent
                detail: stats.memUsed.toFixed(1) + " of " + stats.memTotal.toFixed(1) + " GiB"
                fillColor: "#cba6f7"
            }
        }

        ProcessTable {
            id: table
            width: parent.width
            height: 440
            processes: stats.processes
            onCloseRequested: window.close()
        }
    }
}
