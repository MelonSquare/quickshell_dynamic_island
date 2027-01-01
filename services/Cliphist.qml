pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Wrapper around the cliphist CLI. It lives outside the page, so work
// started here still finishes after the page is unloaded.
Singleton {
    id: root

    property var entries: []   // newest first: { id, content, type, detail }
    readonly property int previewWidth: 300   // searchable characters per entry
    // Image thumbnails: tmpfs, private to the user, gone after logout
    readonly property string thumbDir: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-cliphist"

    function refresh(): void {
        lister.running = true
    }

    // Arguments are passed as $1, $2: clipboard data never becomes shell code
    function sh(script: string, args: var): void {
        Quickshell.execDetached(["sh", "-c", script, "sh"].concat(args))
    }

    function copy(id: string): void {
        sh('cliphist decode "$1" | wl-copy', [id])
        // The watcher stores the copy again under a new id, so re-read later
        relist.restart()
    }

    function remove(id: string): void {
        entries = entries.filter(e => e.id !== id)
        sh('printf "%s\\n" "$1" | cliphist delete; rm -f -- "$2"', [id, thumbDir + "/" + id])
    }

    function wipe(): void {
        entries = []
        sh('cliphist wipe; rm -rf -- "$1"', [thumbDir])
    }

    // Turns one "<id>\t<preview>" line into an entry
    function parse(line: string): var {
        const tab = line.indexOf("\t")
        const id = line.slice(0, tab)
        const content = line.slice(tab + 1)
        const entry = (type, detail, shown) => ({ id, type, detail, content: shown ?? content })

        const image = content.match(/^\[\[ binary data (\d+ \w+) (\w+) (\d+)x(\d+) \]\]$/)
        if (image)
            return entry("Image",
                         `${image[3]}×${image[4]} ${image[2].toUpperCase()}, ${image[1]}`, "Image")
        if (/^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(content))
            return entry("Color", "Hex")
        const link = content.match(/^https?:\/\/([^\/\s?#]+)\S*$/i)
        if (link)
            return entry("Link", link[1])
        if (/^(file:\/\/\/|~\/|\/[^\/\s]+\/)/.test(content))
            return entry("File", content.replace(/\/+$/, "").split("/").pop())

        const cut = content.endsWith("…") && Array.from(content).length > previewWidth
        const words = content.split(" ").length
        return entry("Text", `${words}${cut ? "+" : ""} ${words === 1 && !cut ? "word" : "words"}`)
    }

    Process {
        id: lister
        command: ["cliphist", "-preview-width", String(root.previewWidth), "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n")
                                                 .filter(line => line.includes("\t"))
                                                 .map(line => root.parse(line))
        }
    }

    Timer {
        id: relist
        interval: 1200   // after the "Copied" popup has been seen
        onTriggered: root.refresh()
    }
}
