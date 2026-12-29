import Quickshell
import QtQuick

Board {
    id: page

    title: "Power"

    // "" = no popup, otherwise "reboot" or "poweroff"
    property string pending: ""

    // The parent is BoardPager's Loader, which is the PathView delegate
    readonly property bool current: parent ? parent.PathView.isCurrentItem : true

    // Never leave a confirmation waiting after leaving the page or the board
    onCurrentChanged: pending = ""
    onVisibleChanged: pending = ""

    function systemctl(verb: string): void {
        pending = ""
        Quickshell.execDetached(["systemctl", verb])
    }

    Row {
        anchors.centerIn: parent
        spacing: 16
        enabled: page.pending === ""

        PowerButton {
            icon: "\uf023"   // nf-fa-lock (no action yet)
        }
        PowerButton {
            icon: "\uf186"   // nf-fa-moon
            onClicked: page.systemctl("suspend")
        }
        PowerButton {
            icon: "\uf01e"   // nf-fa-arrow_rotate_right
            onClicked: page.pending = "reboot"
        }
        PowerButton {
            icon: "\uf011"   // nf-fa-power_off
            onClicked: page.pending = "poweroff"
        }
    }

    ConfirmPopup {
        anchors.fill: parent
        visible: page.pending !== ""
        message: page.pending === "reboot" ? "Reboot this computer?"
                                           : "Power off this computer?"
        confirmText: page.pending === "reboot" ? "Reboot" : "Power off"
        onAccepted: page.systemctl(page.pending)
        onRejected: page.pending = ""
    }
}
