import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    id: root

    // Whether the board is open. Lives here so IPC can reach it.
    property bool expanded: false

    // +1 = next board, -1 = previous board
    signal boardStep(int step)

    // True for a moment after focus moves
    property bool peeking: false

    Connections {
        target: NiriState
        function onFocusMoved(): void {
            root.peeking = true
            peekTimer.restart()
        }
    }

    Timer {
        id: peekTimer
        interval: 1000    // how long the indicator stays
        onTriggered: root.peeking = false
    }

    // Outside Variants: a target name must be unique
    IpcHandler {
        target: "island"

        function toggle(): void { root.expanded = !root.expanded }
        function open(): void { root.expanded = true }
        function close(): void { root.expanded = false }
        function next(): void { if (root.expanded) root.boardStep(1) }
        function previous(): void { if (root.expanded) root.boardStep(-1) }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: island
            required property var modelData
            screen: modelData
            // visible: modelData.name === "DP-1"

            color: "transparent"
            // Fits the largest view and never resizes on hover.
            // The extra width is for the OutBack bounce.
            implicitWidth: Math.ceil(pill.maxWidth) + 64
            implicitHeight: Math.ceil(pill.maxHeight)
            margins.top: 5
            anchors.top: true

            // Reserve only the closed pill (+13 is IslandPill's vertical padding)
            exclusiveZone: Math.ceil(Math.max(timeView.implicitHeight,
                                              dateView.implicitHeight)) + 13

            // Everything outside the pill is click-through
            mask: Region { item: pill }

            BackgroundEffect.blurRegion: Region {
                item: pill
                intersection: Intersection.Intersect
                radius: pill.radius
            }

            IslandPill {
                id: pill
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter

                // Decides what the island shows. Add new conditions here.
                current: root.expanded ? boardView
                       : root.peeking ? workspaceView
                       : hovered ? dateView
                       : timeView

                // Close only when the pointer *leaves*, so a board opened
                // by keybind stays open while the pointer is elsewhere
                onHoveredChanged: {
                    if (hovered)
                        leaveTimer.stop()
                    else if (root.expanded)
                        leaveTimer.restart()
                }

                Timer {
                    id: leaveTimer
                    interval: 50
                    onTriggered: if (!pager.busy && !resizeTimer.running) root.expanded = false
                }

                Timer {
                    id: resizeTimer
                    interval: 400
                }

                // Left click opens the board
                TapHandler {
                    enabled: !root.expanded
                    onTapped: root.expanded = true
                }
                // Right click closes it
                TapHandler {
                    enabled: root.expanded
                    acceptedButtons: Qt.RightButton
                    onTapped: root.expanded = false
                }

                IslandView {
                    id: timeView
                    ClockWidget {}
                }

                IslandView {
                    id: dateView
                    ClockWidget { detail: true }
                }

                IslandView {
                    id: workspaceView
                    WorkspaceIndicator { output: island.modelData.name }
                }

                IslandView {
                    id: boardView
                    reservedWidth: pager.maxPageWidth
                    reservedHeight: pager.maxPageHeight
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 6.5
                    anchors.horizontalCenter: parent.horizontalCenter
                    BoardPager {
                        id: pager
                        onImplicitWidthChanged: resizeTimer.restart()
                        onBusyChanged: if (!busy && !pill.hovered && root.expanded)
                                       leaveTimer.restart()

                        Connections {
                            target: root
                            function onBoardStep(step: int): void { pager.step(step) }
                        }
                    }
                }
            }
        }
    }
}
