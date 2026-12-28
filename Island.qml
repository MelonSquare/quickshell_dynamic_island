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

            color: "transparent"
            // Fixed canvas: only the pill inside it moves. Must fit the largest view.
            implicitWidth: 400
            implicitHeight: 35
            margins.top: 5
            anchors.top: true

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
                current: hovered ? dateView : timeView

                IslandView {
                    id: timeView
                    ClockWidget {}
                }

                IslandView {
                    id: dateView
                    ClockWidget { detail: true }
                }
            }
        }
    }
}
