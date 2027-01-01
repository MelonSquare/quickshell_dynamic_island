import Quickshell
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 16
    implicitWidth: buttons.implicitWidth

    // The parent is BoardPager's Loader, which is the PathView delegate
    readonly property bool current: parent ? parent.PathView.isCurrentItem : true

    // Never leave a button armed after leaving the page or the board
    onCurrentChanged: buttons.armedButton = null
    onVisibleChanged: buttons.armedButton = null

    function systemctl(verb: string): void {
        Quickshell.execDetached(["systemctl", verb])
    }

    Row {
        id: buttons
        property Item armedButton: null

        anchors.centerIn: parent
        spacing: 16

        PowerButton {
            group: buttons
            icon: "\uf023"   // nf-fa-lock
            onConfirmed: LockState.lock()
        }
        PowerButton {
            group: buttons
            icon: "\uf186"   // nf-fa-moon
            onConfirmed: page.systemctl("suspend")
        }
        PowerButton {
            group: buttons
            icon: "\uf01e"   // nf-fa-arrow_rotate_right
            onConfirmed: page.systemctl("reboot")
        }
        PowerButton {
            group: buttons
            icon: "\uf011"   // nf-fa-power_off
            onConfirmed: page.systemctl("poweroff")
        }
    }
}
