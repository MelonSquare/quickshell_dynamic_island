import Quickshell
import QtQuick
import Niri

Scope {
    Niri {
        id: niri
        Component.onCompleted: connect()
        onErrorOccurred: error => console.error("niri:", error)
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 30
            color: Theme.base

            Row {
                spacing: 10
                anchors {
                    left: parent.left
                    leftMargin: 5
                    verticalCenter: parent.verticalCenter
                }

                Row {
                    spacing: 2
                    Repeater {
                        model: niri.workspaces
                        Rectangle {
                            visible: model.output === bar.screen.name
                            width: 30
                            height: 20
                            radius: 3
                            color: model.isFocused ? Theme.accent
                                 : model.isActive ? Theme.overlayHover : Theme.surface

                            Text {
                                anchors.centerIn: parent
                                text: model.name || model.index
                                color: Theme.textBright
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: niri.focusWorkspaceById(model.id)
                            }
                        }
                    }
                }

                Text {
                    text: niri.focusedWindow?.title ?? ""
                    color: Theme.subtext
                }
            }
        }
    }
}
