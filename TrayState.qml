pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

// Which side of the pill each tray item sits on, shared by every screen
Singleton {
    id: root

    property var left: []    // index 0 is closest to the pill
    property var right: []

    // Items never change sides. A new one joins the side with fewer
    // items; on a tie it goes to the right.
    function sync(): void {
        const items = SystemTray.items.values
        const l = root.left.filter(item => items.includes(item))
        const r = root.right.filter(item => items.includes(item))

        for (const item of items) {
            if (l.includes(item) || r.includes(item))
                continue
            if (l.length < r.length)
                l.push(item)
            else
                r.push(item)
        }

        root.left = l
        root.right = r
    }

    Connections {
        target: SystemTray.items
        function onValuesChanged(): void { root.sync() }
    }

    Component.onCompleted: sync()
}
