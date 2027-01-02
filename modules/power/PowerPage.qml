import Quickshell
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 16
    implicitWidth: buttons.implicitWidth

    signal closeRequested

    function reset(): void {
        buttons.armedButton = null
        buttons.forceActiveFocus()
    }

    function systemctl(verb: string): void {
        closeRequested()
        Quickshell.execDetached(["systemctl", verb])
    }

    Component.onCompleted: Qt.callLater(page.reset)
    onEnabledChanged: if (enabled) Qt.callLater(page.reset)

    Row {
        id: buttons
        property Item armedButton: null

        anchors.centerIn: parent
        spacing: 16

        Keys.onEscapePressed: page.closeRequested()
        Keys.onPressed: event => {
            const target = event.key === Qt.Key_L ? lockButton
                         : event.key === Qt.Key_S ? suspendButton
                         : event.key === Qt.Key_R ? rebootButton
                         : event.key === Qt.Key_P ? offButton : null
            if (!target)
                return
            event.accepted = true
            // Holding a key must not arm and confirm at once
            if (!event.isAutoRepeat)
                target.press()
        }

        PowerButton {
            id: lockButton
            group: buttons
            icon: "\uf023"   // nf-fa-lock
            onConfirmed: {
                page.closeRequested()
                LockState.lock()
            }
        }
        PowerButton {
            id: suspendButton
            group: buttons
            icon: "\uf186"   // nf-fa-moon
            onConfirmed: page.systemctl("suspend")
        }
        PowerButton {
            id: rebootButton
            group: buttons
            icon: "\uf01e"   // nf-fa-arrow_rotate_right
            onConfirmed: page.systemctl("reboot")
        }
        PowerButton {
            id: offButton
            group: buttons
            icon: "\uf011"   // nf-fa-power_off
            onConfirmed: page.systemctl("poweroff")
        }
    }
}
