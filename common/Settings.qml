pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Hand-edited settings, from settings.json next to shell.qml. Never written.
Singleton {
    id: root

    property var values: ({})
    property bool ready: false      // the first read has finished

    FileView {
        path: Quickshell.shellPath("settings.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.values = JSON.parse(text()) ?? {}
            } catch (error) {
                // Keep the last good settings while the file is broken
                console.warn("settings.json:", error)
            }
            root.ready = true
        }
        onLoadFailed: error => {
            console.warn("settings.json:", FileViewError.toString(error))
            root.ready = true
        }
    }
}
