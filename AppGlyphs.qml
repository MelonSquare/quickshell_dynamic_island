pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// App ID -> Nerd Font glyph, read from icons.json next to this file
Singleton {
    id: root

    property var table: ({})

    // App IDs are matched without regard to case
    function glyph(appId: string): string {
        return table[appId.toLowerCase()] ?? table["default"] ?? "\uf2d0"
    }

    function load(content: string): void {
        try {
            const map = {}
            for (const [key, value] of Object.entries(JSON.parse(content)))
                map[key.toLowerCase()] = value
            table = map
        } catch (error) {
            // Keep the last good table while the file is broken
            console.warn("icons.json:", error)
        }
    }

    FileView {
        path: Qt.resolvedUrl("./icons.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.load(text())
    }
}
