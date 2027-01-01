pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import QtQml.Models
import qs.common

// Every palette in themes/, converted to shell roles for previewing
Singleton {
    id: root

    property var files: []    // full paths
    property var themes: []   // { name, colors }, sorted by name

    function scan(): void {
        if (!finder.running)
            finder.running = true
    }

    function rebuild(): void {
        const list = []
        for (let i = 0; i < loaders.count; ++i) {
            const o = loaders.objectAt(i)
            if (o?.roles)   // skips broken or still loading files
                list.push({ name: o.themeName, colors: o.roles })
        }
        themes = list.sort((a, b) => a.name.localeCompare(b.name))
    }

    Process {
        id: finder
        command: ["find", "-L", Quickshell.shellPath("themes"),
                  "-maxdepth", "1", "-type", "f", "-name", "*.theme"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = text.split("\n").filter(line => line !== "").sort()
                // Reassigning would recreate every loader, so compare first
                if (found.join("\n") !== root.files.join("\n"))
                    root.files = found
            }
        }
    }

    Instantiator {
        id: loaders
        model: root.files

        delegate: FileView {
            required property string modelData
            readonly property string themeName:
                modelData.split("/").pop().replace(/\.theme$/, "")
            property var roles: null

            path: modelData
            watchChanges: true
            onFileChanged: reload()
            onLoaded: {
                roles = Theme.convert(text(), themeName)
                root.rebuild()
            }
        }

        onObjectRemoved: root.rebuild()
    }
}
