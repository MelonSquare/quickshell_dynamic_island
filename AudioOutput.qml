pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

// Quickshell doesn't expose ports (speaker jack vs. headphone jack),
// so read them from pipewire-pulse through pactl
Singleton {
    id: root

    property var sinks: []
    readonly property string sinkName: Pipewire.defaultAudioSink?.name ?? ""
    readonly property string label: describe(sinks.find(s => s.name === sinkName))

    // Edit the titles here
    function describe(sink: var): string {
        const port = sink?.ports?.find(p => p.name === sink.active_port)
        if (!port)
            return sink?.description ?? "Sound"

        const kind = (port.type + " " + port.name).toLowerCase()
        if (/headphone|headset/.test(kind))
            return "Headphones (plugged in)"
        if (/speaker|lineout/.test(kind))
            return "Speakers"
        return port.description   // HDMI, S/PDIF, ...
    }

    Process {
        id: query
        command: ["pactl", "--format=json", "list", "sinks"]
        environment: ({ LC_ALL: "C.UTF-8" })   // untranslated, but still UTF-8
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.sinks = JSON.parse(text)
                } catch (e) {
                    console.warn("pactl:", e)
                }
            }
        }
    }

    // Re-read when a port, device or default output changes
    Process {
        command: ["pactl", "subscribe"]
        environment: ({ LC_ALL: "C.UTF-8" })
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (/ on (sink|card|server) #/.test(line))
                    debounce.restart()
            }
        }
    }

    // One query per burst of events (dragging the volume sends many)
    Timer {
        id: debounce
        interval: 100
        onTriggered: {
            if (query.running)
                restart()
            else
                query.running = true
        }
    }
}
