import Quickshell
import Quickshell.Io

// Only this IPC handler stays resident. The window exists while it is on screen.
ShellRoot {
    id: root

    property bool onRight: false    // kept here, so it survives closing the panel

    LazyLoader {
        id: loader

        SystemMonitor {
            rightSide: root.onRight
            onSideRequested: right => root.onRight = right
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
