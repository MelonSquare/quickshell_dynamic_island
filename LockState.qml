pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import QtQuick

// Lock state, password and PAM, shared by every screen. Settings: lock.json
Singleton {
    id: root

    readonly property alias locked: persist.locked
    property string password: ""
    property bool failed: false
    readonly property bool checking: pam.active

    // From lock.json
    property string background: ""
    property var outputs: []          // preferred main outputs, in order
    property bool panicButton: true   // unlocks WITHOUT a password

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

    function lock(): void {
        if (persist.locked)
            return
        password = ""
        failed = false
        persist.locked = true
    }

    function unlock(): void {
        if (pam.active)
            pam.abort()
        password = ""
        failed = false
        persist.locked = false
    }

    function type(text: string): void {
        if (checking)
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
        if (checking || password === "")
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
                root.unlock()
            } else {
                root.password = ""
                root.failed = true
            }
        }
        onError: error => console.warn("lock: pam error", error)
    }

    FileView {
        path: Qt.resolvedUrl("./lock.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const config = JSON.parse(text())
                root.background = config.background
                    ? Wallpapers.expand(config.background) : ""
                root.outputs = config.outputs ?? []
                root.panicButton = config.panicButton ?? true
            } catch (error) {
                console.warn("lock.json:", error)
            }
        }
    }
}
