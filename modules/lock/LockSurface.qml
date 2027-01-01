import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.common
import qs.island
import qs.services

WlSessionLockSurface {
    id: surface

    readonly property bool main: screen?.name === LockState.mainOutput
    color: Theme.baseSolid

    // Set once the surface exists, which starts the fade-in
    property bool entered: false
    property bool waitedEnough: false
    Component.onCompleted: Qt.callLater(() => surface.entered = true)

    // Don't wait forever for a slow or broken background image
    Timer {
        interval: 500
        running: true
        onTriggered: surface.waitedEnough = true
    }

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

    // The desktop as it was before locking; covered while locked
    Image {
        anchors.fill: parent
        source: surface.screen
            ? Wallpapers.url(LockState.shotDir + "/" + surface.screen.name + ".ppm") : ""
        cache: false
    }

    // Everything above the snapshot fades in, then shrinks away on unlock
    ClippingRectangle {
        id: cover

        // 0 = whole screen, 1 = gone
        property real progress: LockState.leaving ? 1 : 0
        Behavior on progress {
            NumberAnimation { duration: LockState.exitDuration; easing.type: Easing.InOutCubic }
        }

        // A centred circle. At the screen's diagonal it still covers the corners.
        anchors.centerIn: parent
        anchors.alignWhenCentered: false   // no 1 px jitter
        width: Math.hypot(surface.width, surface.height) * (1 - progress)
        height: width
        radius: width / 2
        color: Theme.baseSolid   // opaque, so the snapshot stays hidden without an image
        opacity: surface.entered
                 && (picture.status !== Image.Loading || surface.waitedEnough) ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

        // Stays screen-sized while the circle closes over it
        Item {
            anchors.centerIn: parent
            anchors.alignWhenCentered: false   // no 1 px jitter
            width: surface.width
            height: surface.height

            Image {
                id: picture
                anchors.fill: parent
                source: LockState.background === "" ? "" : Wallpapers.url(LockState.background)
                sourceSize: Qt.size(surface.width, surface.height)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                // Still fades if it arrives after the cover did
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250 } }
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

                // Master key for testing. Set "panicButton": false in settings.json after.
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
    }
}
