pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Launch counts per desktop entry ID, kept across restarts
Singleton {
    id: root

    property var counts: ({})
    property bool writable: false   // never overwrite a file we couldn't read

    function count(id: string): int {
        return counts[id] ?? 0
    }

    function record(id: string): void {
        // A new object, so bindings that read `counts` update
        const next = Object.assign({}, counts)
        next[id] = count(id) + 1
        counts = next
        if (writable)
            file.setText(JSON.stringify(next, null, 4))
    }

    FileView {
        id: file
        path: Quickshell.statePath("app-usage.json")
        printErrors: false   // a missing file is normal on first run

        onLoaded: {
            try {
                root.counts = JSON.parse(text())
                root.writable = true
            } catch (error) {
                console.warn("app-usage.json:", error)
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                root.writable = true
            else
                console.warn("app-usage.json:", FileViewError.toString(error))
        }
        onSaveFailed: error => console.warn("app-usage.json:", FileViewError.toString(error))
    }
}
