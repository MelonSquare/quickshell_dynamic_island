import Quickshell
import Quickshell.Wayland
import QtQuick

WlSessionLockSurface {
    id: surface

    readonly property bool main: screen?.name === LockState.mainOutput
    color: Theme.base

    // Keyboard input. On every screen, as any of them may have the focus.
    Item {
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()

        // No TextInput, so the input method (fcitx5) is never involved
        Keys.onPressed: event => {
            event.accepted = true
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                LockState.submit()
            else if (event.key === Qt.Key_Escape)
                LockState.erase(true)
            else if (event.key === Qt.Key_Backspace)
                LockState.erase(event.modifiers & Qt.ControlModifier)
            else if (event.text !== "" && event.text.charCodeAt(0) >= 32
                     && event.text.charCodeAt(0) !== 127)
                LockState.type(event.text)
        }
    }

    Image {
        anchors.fill: parent
        source: LockState.background === "" ? "" : Wallpapers.url(LockState.background)
        sourceSize: Qt.size(surface.width, surface.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    // Tint, so the clock and icons stay readable on any image
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.base, 0.3)
    }

    Item {
        anchors.fill: parent
        visible: surface.main

        // The island as the password form, where the real one sits
        IslandPill {
            id: pill
            anchors { top: parent.top; topMargin: 5; horizontalCenter: parent.horizontalCenter }
            current: passwordView

            IslandView {
                id: passwordView
                PasswordDots {}
            }
        }

        Text {
            id: bigClock
            anchors.centerIn: parent
            text: Time.time
            color: Qt.alpha(Theme.textBright, 0.7)
            font.pixelSize: 160
            font.bold: true
            font.features: { "tnum": 1 }
        }

        Row {
            id: buttons
            property Item armedButton: null

            anchors { top: bigClock.bottom; topMargin: 24; horizontalCenter: parent.horizontalCenter }
            spacing: 16

            PowerButton {
                flat: true
                group: buttons
                icon: "\uf08b"   // nf-fa-sign_out (logout)
                onConfirmed: Quickshell.execDetached(
                    ["niri", "msg", "action", "quit", "--skip-confirmation"])
            }
            PowerButton {
                flat: true
                group: buttons
                icon: "\uf186"   // nf-fa-moon
                onConfirmed: Quickshell.execDetached(["systemctl", "suspend"])
            }
            PowerButton {
                flat: true
                group: buttons
                icon: "\uf01e"   // nf-fa-arrow_rotate_right
                onConfirmed: Quickshell.execDetached(["systemctl", "reboot"])
            }
            PowerButton {
                flat: true
                group: buttons
                icon: "\uf011"   // nf-fa-power_off
                onConfirmed: Quickshell.execDetached(["systemctl", "poweroff"])
            }
        }

        // Master key for testing. Set "panicButton": false in lock.json after.
        Rectangle {
            visible: LockState.panicButton
            anchors { top: parent.top; left: parent.left; margins: 16 }
            width: label.implicitWidth + 24
            height: 32
            radius: 10
            color: panic.containsMouse ? Theme.overlay : Theme.surface

            Text {
                id: label
                anchors.centerIn: parent
                text: "Help! I'm stuck!"
                color: Theme.text
                font.pixelSize: 12
            }
            MouseArea {
                id: panic
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: LockState.unlock()
            }
        }
    }
}
