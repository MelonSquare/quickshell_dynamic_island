pragma Singleton

import Quickshell
import QtQuick
import QtQml.Models
// Qualified, because this directory also has a Niri.qml
import Niri as NiriIpc

// One niri connection, shared by every screen
Singleton {
    id: root

    property var workspaces: []
    property var windows: []

    // The user moved to another window or workspace
    signal focusMoved

    property var lastWorkspace: null
    property var lastWindow: null
    property bool settled: false

    // callLater merges a burst of model changes into one refresh
    function schedule(): void { Qt.callLater(root.refresh) }

    function refresh(): void {
        const ws = []
        for (let i = 0; i < niri.workspaces.count; ++i) {
            const w = niri.workspaces.get(i)
            ws.push({ id: w.id, index: w.index, output: w.output, focused: w.isFocused })
        }

        const wins = []
        for (let i = 0; i < windowObjects.count; ++i) {
            const o = windowObjects.objectAt(i)
            if (o) wins.push(o.info)
        }

        workspaces = ws
        windows = wins

        const workspace = ws.find(w => w.focused)?.id ?? null
        const window = wins.find(w => w.focused)?.id ?? null
        // A null window is ignored, so opening and closing a launcher
        // on the same window does not count as moving
        const moved = workspace !== lastWorkspace
                   || (window !== null && window !== lastWindow)

        lastWorkspace = workspace
        if (window !== null) lastWindow = window
        if (moved && settled) focusMoved()
    }

    NiriIpc.Niri {
        id: niri
        Component.onCompleted: connect()
        onErrorOccurred: error => console.error("niri:", error)
    }

    Connections {
        target: niri.workspaces
        function onDataChanged() { root.schedule() }
        function onModelReset() { root.schedule() }
        function onRowsInserted() { root.schedule() }
        function onRowsRemoved() { root.schedule() }
    }

    // WindowModel has no get(), so mirror each row into an object
    Instantiator {
        id: windowObjects
        model: niri.windows

        delegate: QtObject {
            required property var model
            readonly property var info: ({
                id: model.id,
                workspaceId: model.workspaceId,
                column: model.columnIndex,
                tile: model.tileIndex,
                floating: model.isFloating,
                focused: model.isFocused,
                appId: model.appId,
                icon: model.iconPath
            })
            onInfoChanged: root.schedule()
        }

        onObjectAdded: root.schedule()
        onObjectRemoved: root.schedule()
    }

    // Don't pop up for the initial state niri sends on connect
    Timer {
        interval: 500
        running: true
        onTriggered: root.settled = true
    }
}
