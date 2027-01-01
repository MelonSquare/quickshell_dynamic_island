import QtQuick
import qs.common
import qs.services

// Looks like a password field; only draws what LockState holds
Item {
    id: field

    implicitWidth: 220
    implicitHeight: metrics.implicitHeight   // same height as the clock pill

    Text { id: metrics; visible: false; text: "0"; font.pointSize: 12 }

    // Placeholder
    Text {
        anchors.centerIn: parent
        visible: LockState.password === ""
        text: "\uea75"   // nf-cod-lock
        color: LockState.failed ? Theme.danger : Theme.subtext
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16
    }

    Row {
        anchors.centerIn: parent
        spacing: 6
        opacity: LockState.checking ? 0.4 : 1

        Repeater {
            model: Math.min(LockState.password.length, 15)

            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: Theme.textBright
            }
        }
    }

    // Shake on a wrong password
    transform: Translate { id: shift }
    SequentialAnimation {
        id: shake
        loops: 3
        NumberAnimation { target: shift; property: "x"; to: -8; duration: 40 }
        NumberAnimation { target: shift; property: "x"; to: 8; duration: 80 }
        NumberAnimation { target: shift; property: "x"; to: 0; duration: 40 }
    }
    Connections {
        target: LockState
        function onFailedChanged(): void { if (LockState.failed) shake.restart() }
    }
}
