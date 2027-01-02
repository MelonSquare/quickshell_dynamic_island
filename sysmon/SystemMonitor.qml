import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: window

    property bool open: false
    property bool rightSide: false
    property bool moving: false     // slid out, on the way to the other edge
    property bool target: false
    property bool animate: true
    readonly property bool shown: open && !moving
    readonly property int panelWidth: 560
    readonly property int gap: 12
    readonly property int slideTime: 250
    signal dismissed
    signal sideRequested(bool right)

    function close(): void { swap.stop(); open = false; moving = false; unload.restart() }
    function reopen(): void { unload.stop(); open = true; table.forceActiveFocus() }

    // Slide out, change edge while hidden, slide back in
    function moveTo(right: bool): void {
        if (!open || moving || right === rightSide)
            return
        target = right
        moving = true
        swap.start()
    }

    // No top/bottom anchor = vertically centred
    anchors.left: !rightSide
    anchors.right: rightSide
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

    Timer {
        id: swap
        interval: window.slideTime
        onTriggered: {
            window.animate = false              // jump to the other edge unseen
            window.sideRequested(window.target)
            window.animate = true
            Qt.callLater(() => window.moving = false)
        }
    }

    SysStats { id: stats }

    Column {
        id: content
        width: window.panelWidth
        x: window.rightSide ? (window.shown ? 0 : window.implicitWidth)
                            : (window.shown ? window.gap : -width)
        spacing: 12

        Behavior on x {
            enabled: window.animate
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
            onMoveRequested: right => window.moveTo(right)
        }
    }
}
