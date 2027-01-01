pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.common

// Wallpaper list and the awww call. The directory comes from settings.json.
Singleton {
    id: root

    readonly property string defaultDirectory: "~/Pictures/Wallpaper"
    // Empty until the settings are read
    readonly property string directory: Settings.ready
        ? expand(Settings.values.wallpaper?.directory || defaultDirectory) : ""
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
        if (directory === "" || finder.running)
            return
        finder.command = ["find", "-L", directory, "-maxdepth", "1", "-type", "f",
                        "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg",
                        "-o", "-iname", "*.png", "-o", "-iname", "*.webp",
                        "-o", "-iname", "*.gif", ")"]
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

    onDirectoryChanged: scan()
    Component.onCompleted: scan()

    Process {
        id: finder
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n")
                                               .filter(line => line !== "")
                                               .sort((a, b) => a.localeCompare(b))
        }
    }
}
