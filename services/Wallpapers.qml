pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Wallpaper list and the awww call. The directory comes from wallpaper.json.
Singleton {
    id: root

    readonly property string defaultDirectory: "~/Pictures/Wallpaper"
    property string directory: ""   // empty until the settings are read
    property var files: []          // full paths, sorted by name

    // QML doesn't expand "~", so do it here
    function expand(path: string): string {
        return path.replace(/^~(?=\/|$)/, Quickshell.env("HOME"))
    }

    function fileName(path: string): string {
        return path.split("/").pop()
    }

    // Escapes characters such as # and ? that would break a file URL
    function url(path: string): string {
        return "file://" + path.split("/").map(encodeURIComponent).join("/")
    }

    function scan(): void {
        if (directory !== "" && !finder.running)
            finder.running = true
    }

    // Same output as `niri msg focused-output`, taken from the live niri state
    function apply(path: string): void {
        const output = NiriState.workspaces.find(w => w.focused)?.output
        if (!output) {
            console.warn("wallpaper: no focused output")
            return
        }
        // An argument list, not a shell, so odd filenames are safe
        Quickshell.execDetached(["awww", "img", "-o", output, path])
    }

    function load(content: string): void {
        let dir = defaultDirectory
        try {
            dir = JSON.parse(content).directory || defaultDirectory
        } catch (error) {
            console.warn("wallpaper.json:", error)
        }
        directory = expand(dir)
    }

    onDirectoryChanged: scan()

    FileView {
        path: Quickshell.shellPath("config/wallpaper.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.load(text())
        onLoadFailed: root.directory = root.expand(root.defaultDirectory)
    }

    Process {
        id: finder
        command: ["find", "-L", root.directory, "-maxdepth", "1", "-type", "f",
                  "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg",
                  "-o", "-iname", "*.png", "-o", "-iname", "*.webp",
                  "-o", "-iname", "*.gif", ")"]
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n")
                                               .filter(line => line !== "")
                                               .sort((a, b) => a.localeCompare(b))
        }
    }
}
