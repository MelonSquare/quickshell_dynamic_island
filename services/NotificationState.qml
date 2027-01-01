pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQml.Models

// The notification daemon, shared by every screen
Singleton {
    id: root

    property bool dnd: false
    property Notification popup: null   // the one shown in the pill
    property string popupScreen: ""
    property bool held: false           // pointer is over the popup
    readonly property int defaultTimeout: 5000

    // Newest first. The server's model appends at the end.
    readonly property var list: [...server.trackedNotifications.values].reverse()

    function show(n: Notification): void {
        if (dnd && n.urgency !== NotificationUrgency.Critical)
            return
        const old = popup
        popup = n
        popupScreen = NiriState.workspaces.find(w => w.focused)?.output
                   ?? Quickshell.screens[0].name
        // Transient ones must not stay in the history
        if (old && old !== n && old.transient)
            old.expire()
        restartTimer()
    }

    // Takes the popup off the pill; the notification stays in the history
    function hidePopup(): void {
        const n = popup
        popup = null
        timer.stop()
        if (n?.transient)
            n.expire()
    }

    function hold(value: bool): void {
        held = value
        restartTimer()
    }

    function restartTimer(): void {
        timer.stop()
        // Critical popups stay until closed
        if (!popup || held || popup.urgency === NotificationUrgency.Critical)
            return
        // Milliseconds; -1 or 0 means the sender gave no usable value
        timer.interval = popup.expireTimeout > 0 ? popup.expireTimeout : defaultTimeout
        timer.start()
    }

    function toggleDnd(): void {
        dnd = !dnd
        if (dnd && popup && popup.urgency !== NotificationUrgency.Critical)
            hidePopup()
    }

    function clear(): void {
        for (const n of [...server.trackedNotifications.values])
            n.dismiss()
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            // Untracked notifications are discarded
            if (root.dnd && n.transient && n.urgency !== NotificationUrgency.Critical)
                return
            n.tracked = true
            if (!n.lastGeneration)   // don't pop up again after a reload
                root.show(n)
        }
    }

    // An app updating a notification (replaces_id) does not emit
    // `notification` again, so watch the text of each one
    Instantiator {
        model: server.trackedNotifications

        delegate: Connections {
            required property var modelData
            target: modelData
            function onSummaryChanged() { root.show(modelData) }
            function onBodyChanged() { root.show(modelData) }
        }
    }

    // Closed by the app, an action or the user
    Connections {
        target: root.popup
        function onClosed() {
            root.popup = null
            timer.stop()
        }
    }

    Timer {
        id: timer
        onTriggered: root.hidePopup()
    }
}
