import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.services

Scope {
    IpcHandler {
        target: "lock"
        function lock(): void { LockState.lock() }
    }

    WlSessionLock {
        locked: LockState.locked

        onSecureChanged: Quickshell.execDetached([
            "busctl", "call", "org.freedesktop.login1",
            "/org/freedesktop/login1/session/auto",
            "org.freedesktop.login1.Session", "SetLockedHint",
            "b", secure ? "true" : "false"
        ])

        // One surface per screen
        LockSurface {}
    }
}
