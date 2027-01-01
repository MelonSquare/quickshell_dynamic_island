import Quickshell
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 10

    Column {
        width: parent.width
        spacing: 12

        // Header
        Item {
            width: parent.width
            implicitHeight: 30

            Text {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: "Notifications"
                color: Theme.textBright
                font.pixelSize: 19
            }

            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6

                IconButton {
                    icon: "\uf1f8"   // nf-fa-trash
                    iconColor: Theme.muted
                    confirm: true    // clearing can't be undone
                    onClicked: NotificationState.clear()
                }
                IconButton {
                    // nf-fa-bell_slash / nf-fa-bell
                    icon: NotificationState.dnd ? "\uf1f6" : "\uf0f3"
                    iconColor: NotificationState.dnd ? Theme.faint : Theme.text
                    onClicked: NotificationState.toggleDnd()
                }
            }
        }

        // ListView rather than Repeater, so it scrolls
        ListView {
            id: list
            width: parent.width
            // At most 4 whole rows: 68 px each with 8 px gaps
            height: count === 0 ? 60 : Math.min(count, 4) * 76 - 8
            snapMode: ListView.SnapToItem   // never rest on half a row
            spacing: 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            model: ScriptModel { values: NotificationState.list }

            delegate: NotificationBubble {
                required property var modelData

                width: ListView.view.width
                notif: modelData
                compact: true
                showActions: false
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: "No notifications"
                color: Theme.subtext
                font.pixelSize: 13
            }
        }
    }
}
