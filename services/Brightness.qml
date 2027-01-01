pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Quickshell has no backlight service, so this wraps brightnessctl
Singleton {
    id: root

    property bool available: false
    property real value: 0      // 0..1
    property int pending: -1    // percent waiting to be written

    function refresh(): void {
        if (!reader.running && !writer.running)
            reader.running = true
    }

    function set(v: real): void {
        if (!available)
            return
        value = Math.max(0.01, Math.min(1, v))   // never fully black
        pending = Math.round(value * 100)
        flush()
    }

    // One write at a time; only the newest value is kept while dragging
    function flush(): void {
        if (writer.running || pending < 0)
            return
        writer.command = ["brightnessctl", "-q", "-c", "backlight", "set", pending + "%"]
        pending = -1
        writer.running = true
    }

    Process {
        id: reader
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                // name,class,current,percent%,max
                const fields = text.trim().split("\n")[0].split(",")
                root.available = fields.length >= 5
                if (root.available && !writer.running)
                    root.value = parseInt(fields[3]) / 100
            }
        }
    }

    Process {
        id: writer
        onExited: root.flush()
    }
}
