pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import QtQuick

// Tray entries and their side of the pill, shared by every screen
Singleton {
    id: root

    property var left: []    // index 0 is closest to the pill
    property var right: []

    // From tray.json
    property var hidden: []
    property var icons: ({})
    property bool configured: false

    // Lower-cased names an item can be matched by
    function keys(id: string, title: string): var {
        return [id, title].map(s => s.toLowerCase()).filter(s => s !== "")
    }

    function glyphFor(table: var, id: string, title: string): string {
        const key = keys(id, title).find(k => table[k] !== undefined)
        return key === undefined ? "" : table[key]
    }

    function sync(): void {
        if (!configured)
            return
        const wanted = SystemTray.items.values.filter(
            item => !keys(item.id, item.title).some(k => hidden.includes(k)))
        const alerts = StatusAlerts.list.filter(a => !hidden.includes(a.key))
        const l = root.left.slice()
        const r = root.right.slice()

        // Gone or newly hidden entries stay until their animation ends
        for (const entry of l.concat(r))
            if (!entry.leaving && !(entry.statusKey !== ""
                    ? alerts.some(a => a.key === entry.statusKey)
                    : wanted.includes(entry.item)))
                entry.leaving = true

        const staying = side => side.filter(e => !e.leaving).length

        for (const item of wanted) {
            if (l.concat(r).some(e => !e.leaving && e.item === item))
                continue
            console.info(`tray: id="${item.id}" title="${item.title}"`)
            const entry = entryComponent.createObject(root, {
                item: item, appId: item.id, appTitle: item.title
            })
            if (staying(l) < staying(r))
                l.push(entry)
            else
                r.push(entry)
        }

        for (const alert of alerts) {
            if (l.concat(r).some(e => !e.leaving && e.statusKey === alert.key))
                continue
            const entry = entryComponent.createObject(root, {
                statusKey: alert.key, statusGlyph: alert.glyph
            })
            if (staying(l) < staying(r))
                l.push(entry)
            else
                r.push(entry)
        }

        root.left = l
        root.right = r
    }

    function drop(entry: var): void {
        if (!left.includes(entry) && !right.includes(entry))
            return   // another screen already removed it
        left = left.filter(e => e !== entry)
        right = right.filter(e => e !== entry)
        entry.destroy()
    }

    function load(content: string): void {
        try {
            const config = JSON.parse(content)
            const table = {}
            for (const [key, value] of Object.entries(config.icons ?? {}))
                table[key.toLowerCase()] = value
            icons = table
            hidden = (config.hidden ?? []).map(name => name.toLowerCase())
        } catch (error) {
            // Keep the last good settings while the file is broken
            console.warn("tray.json:", error)
        }
        configured = true
        sync()
    }

    Component {
        id: entryComponent

        QtObject {
            property var item
            property string appId
            property string appTitle
            property bool leaving: false
            // Set for status circles, which have no tray item
            property string statusKey
            property string statusGlyph
            readonly property string glyph: statusKey !== ""
                ? statusGlyph : root.glyphFor(root.icons, appId, appTitle)

            // Remember the last image, so it survives while shrinking
            property string image
            readonly property string liveImage: item?.icon ?? ""
            onLiveImageChanged: if (liveImage !== "") image = liveImage
            Component.onCompleted: image = liveImage
        }
    }

    FileView {
        path: Quickshell.shellPath("config/tray.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.load(text())
        onLoadFailed: {
            root.configured = true
            root.sync()
        }
    }

    Connections {
        target: StatusAlerts
        function onListChanged(): void { root.sync() }
    }

    Connections {
        target: SystemTray.items
        function onValuesChanged(): void { root.sync() }
    }
}
