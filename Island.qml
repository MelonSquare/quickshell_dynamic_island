import Quickshell
import Quickshell.Wayland
import QtQuick

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: island
            required property var modelData
            screen: modelData
            visible: modelData.name === "DP-1"

            // Whether the board is open (one value per screen)
            property bool expanded: false

            color: "transparent"
            // Fits the largest view and never resizes on hover.
            // The extra width is for the OutBack bounce.
            implicitWidth: Math.ceil(pill.maxWidth) + 64
            implicitHeight: Math.ceil(pill.maxHeight)
            margins.top: 5
            anchors.top: true

            // Reserve only the closed pill (+13 is IslandPill's vertical padding).
            // Without this, the whole window height is reserved.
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
                current: island.expanded ? boardView
                       : hovered ? dateView
                       : timeView

                // Left click opens the board
                TapHandler {
                    enabled: !island.expanded
                    onTapped: island.expanded = true
                }
                // Right click closes it, leaving left clicks for board content
                TapHandler {
                    enabled: island.expanded
                    acceptedButtons: Qt.RightButton
                    onTapped: island.expanded = false
                }

                Timer {
                    interval: 50
                    running: island.expanded && !pill.hovered
                    onTriggered: island.expanded = false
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
                    id: boardView
                    Board {}
                }
            }
        }
    }
}
