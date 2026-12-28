import Quickshell // for PanelWindow
import Quickshell.Wayland
import QtQuick

Scope {
    Variants {
        model: Quickshell.screens;

        PanelWindow {
            id: island
            required property var modelData;
            screen: modelData;

            property bool isFocused: false;

            color: "transparent"
            // implicitWidth: contents.implicitWidth;
            implicitWidth: 400
            implicitHeight: contents.implicitHeight;
            margins.top: 5;

            visible: modelData.name === "DP-1";

            anchors {
                top: true;
                // left: true;
                // right: true;
            }

            mask: Region { item: contents }

            BackgroundEffect.blurRegion: Region {
                item: contents
                intersection: Intersection.Intersect
                radius: 20;
            }

            MouseArea {
                hoverEnabled: true;
                anchors.fill: parent;
                onEntered: island.isFocused = true; // 'ddd MMM d hh:mm:ss'
                onExited: island.isFocused = false; // 'hh:mm'
            }

            Rectangle {
                id: contents
                property real minimumWidth: 75;
                property real minimumHeight: 20;
                property real clockWidth: island.isFocused ? longClock.implicitWidth
                          : shortClock.implicitWidth;

                anchors.centerIn: parent;
                color: "#101010"
                radius: 20;
                clip: true;


                implicitWidth: clockWidth + 45;
                implicitHeight: Math.max(shortClock.implicitHeight + 21, minimumHeight)

                Behavior on implicitWidth {
                    // Choose between Easing.OutCubic or Easing.OutBack
                    NumberAnimation { duration: 300; easing.type: Easing.OutBack }
                }
                
                ClockWidget {
                    id: shortClock;
                    anchors.centerIn: parent;
                    detail: false;
                }

                ClockWidget {
                    id: longClock;
                    anchors.centerIn: parent;
                    detail: true;
                }

                state: island.isFocused ? "long" : "short"

                states: [
                    State {
                        name: "short"
                        PropertyChanges { shortClock.opacity: 1; longClock.opacity: 0 }
                    },
                    State {
                        name: "long"
                        PropertyChanges { shortClock.opacity: 0; longClock.opacity: 1 }
                    }
                ]

                transitions: [
                    Transition {
                        to: "long"
                        SequentialAnimation {
                        }
                            NumberAnimation { target: shortClock; property: "opacity"; duration: 100 }
                            NumberAnimation { target: longClock; property: "opacity"; duration: 200 }
                    },
                    Transition {
                        to: "short"
                        SequentialAnimation {
                            NumberAnimation { target: longClock; property: "opacity"; duration: 100 }
                            NumberAnimation { target: shortClock; property: "opacity"; duration: 200 }
                        }
                    }
                ]
            }
        }
    }
}
