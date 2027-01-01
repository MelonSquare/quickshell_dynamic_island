import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
    IpcHandler {
        target: "lock"
        function lock(): void { LockState.lock() }
    }

    WlSessionLock {
        locked: LockState.locked

        // One surface per screen
        LockSurface {}
    }
}
