pragma Singleton

import Quickshell
import QtQuick
import qs.common

// Lives outside the page, so it keeps running with the board closed
Singleton {
    id: root

    property bool active: false     // started, maybe paused
    property bool paused: false
    property int remaining: 0       // seconds
    property real endTime: 0        // epoch ms
    property int total: 0           // seconds
    property real progress: 0       // 1 = full, 0 = done

    readonly property string sound: {
        const path = Settings.values.timer?.sound ?? "sounds/06_airhorne.wav"
        if (path === "")
            return ""
        const full = Wallpapers.expand(path)
        return full.startsWith("/") ? full : Quickshell.shellPath(full)
    }

    function start(seconds: int): void {
        if (seconds <= 0)
            return
        remaining = seconds
        endTime = Date.now() + seconds * 1000
        total = seconds
        progress = 1
        paused = false
        active = true
    }

    function togglePause(): void {
        if (paused)
            endTime = Date.now() + remaining * 1000
        paused = !paused
    }

    function cancel(): void {
        active = false
        paused = false
        remaining = 0
        progress = 0
    }

    Timer {
        interval: 200
        repeat: true
        running: root.active && !root.paused
        onTriggered: {
            root.progress = Math.max(0, (root.endTime - Date.now())) / (root.total * 1000)
            root.remaining = Math.max(0, Math.ceil((root.endTime - Date.now()) / 1000))
            if (root.remaining === 0) {
                root.cancel()
                // Goes to NotificationState; critical ignores DND and stays up
                Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Timer", "Time's up"])
                Quickshell.execDetached(["pw-play", root.sound])
            }
        }
    }
}
