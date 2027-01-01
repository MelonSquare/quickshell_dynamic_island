pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import QtQuick
import qs.common

// Lock state, password and PAM, shared by every screen. Settings: settings.json ("lock")
Singleton {
    id: root

    readonly property alias locked: persist.locked
    property string password: ""
    property bool failed: false
    readonly property bool checking: pam.active
    property bool leaving: false      // unlocked, exit animation running
    readonly property int exitDuration: 450

    // Desktop snapshots for the transitions: tmpfs, private, removed on unlock
    readonly property string shotDir: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-lock"

    // From settings.json
    readonly property var prefs: Settings.values.lock ?? {}
    readonly property string background: prefs.background
        ? Wallpapers.expand(prefs.background) : ""
    readonly property var outputs: prefs.outputs ?? []   // preferred main outputs, in order
    readonly property bool panicButton: prefs.panicButton ?? true   // unlocks WITHOUT a password

    // The first listed output that is plugged in, else the first screen
    readonly property string mainOutput: {
        const names = Quickshell.screens.map(s => s.name)
        return outputs.find(n => names.includes(n)) ?? names[0] ?? ""
    }

    // Keeps the lock across a config reload
    PersistentProperties {
        id: persist
        reloadableId: "lockState"
        property bool locked: false
    }

    // Take the snapshots first: once locked, only the lock screen can be captured
    function lock(): void {
        if (persist.locked || snapshot.running)
            return
        password = ""
        failed = false
        leaving = false
        snapshot.command = ["sh", "-c",
            'umask 077; d=$1; shift; mkdir -p "$d" && for o; do timeout 1 grim -t ppm -o "$o" "$d/$o.ppm"; done',
            "sh", shotDir].concat(Quickshell.screens.map(s => s.name))
        snapshot.running = true
    }

    // Lock even if the snapshot failed
    Process {
        id: snapshot
        onExited: persist.locked = true
    }

    Timer {
        id: exit
        interval: root.exitDuration
        onTriggered: root.unlock()
    }

    function unlock(): void {
        if (pam.active)
            pam.abort()
        exit.stop()
        password = ""
        failed = false
        persist.locked = false
        leaving = false
        Quickshell.execDetached(["rm", "-rf", "--", shotDir])
    }

    function type(text: string): void {
        if (checking || leaving)
            return
        failed = false
        password += text
    }

    function erase(all: bool): void {
        if (checking)
            return
        failed = false
        password = all ? "" : password.slice(0, -1)
    }

    function submit(): void {
        if (checking || leaving || password === "")
            return
        failed = false
        if (!pam.start())
            failed = true
    }

    PamContext {
        id: pam
        config: "login"   // /etc/pam.d/login

        onPamMessage: if (responseRequired) respond(root.password)
        onCompleted: result => {
            if (result === PamResult.Success) {
                root.password = ""
                root.leaving = true
                exit.start()
            } else {
                root.password = ""
                root.failed = true
            }
        }
        onError: error => console.warn("lock: pam error", error)
    }
}
