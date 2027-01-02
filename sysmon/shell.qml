import Quickshell
import Quickshell.Io

// Only this IPC handler stays resident. The window exists while it is on screen.
ShellRoot {
    LazyLoader {
        id: loader

        SystemMonitor {
            onDismissed: loader.active = false
        }
    }

    IpcHandler {
        target: "sysmon"

        function toggle(): void {
            if (!loader.active)
                loader.active = true
            else if (loader.item.open)
                loader.item.close()
            else
                loader.item.reopen()    // toggled again while sliding out
        }
    }
}
