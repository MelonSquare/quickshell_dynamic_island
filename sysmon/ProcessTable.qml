import Quickshell
import Quickshell.Io
import QtQuick

Rectangle {
    id: table

    property var processes: []
    property string sortBy: "cpu"
    property bool descending: true
    property int selectedIndex: -1  // a row position: it stays put while processes move
    readonly property string selected: keys[selectedIndex] ?? ""
    property string armed: ""       // a process key: confirmation belongs to one process
    property var keys: []           // displayed order, frozen while armed
    property string message: ""
    signal closeRequested
    signal moveRequested(bool right)

    readonly property var columns: [
        { title: "Name",  role: "name",  width: 170, right: false },
        { title: "CPU%",  role: "cpu",   width: 58,  right: true },
        { title: "Mem",   role: "mem",   width: 82,  right: true },
        { title: "State", role: "state", width: 50,  right: true },
        { title: "PID",   role: "pid",   width: 70,  right: true },
        { title: "User",  role: "user",  width: 90,  right: true }
    ]

    // Rows look their process up here by key
    readonly property var byKey: {
        const map = {}
        for (const p of processes) map[p.key] = p
        return map
    }
    readonly property var sortedKeys: {
        const role = sortBy, sign = descending ? -1 : 1
        const compare = (a, b) => role === "name" || role === "user" || role === "state"
            ? a[role].localeCompare(b[role]) : Number(a[role]) - Number(b[role])
        return [...processes]
            .sort((a, b) => sign * compare(a, b) || Number(a.pid) - Number(b.pid))
            .map(p => p.key)
    }

    onSortedKeysChanged: refresh()
    onArmedChanged: if (armed === "") refresh()

    function refresh(): void {
        if (armed !== "" && !sortedKeys.includes(armed)) {
            message = "That process has already exited"
            armed = ""      // calls refresh() again
            return
        }
        if (armed === "") {
            keys = sortedKeys
        } else {
            // Keep the order; only drop processes that have exited
            keys = keys.filter(k => sortedKeys.includes(k))
            selectedIndex = keys.indexOf(armed)
        }
        selectedIndex = Math.min(selectedIndex, keys.length - 1)
    }

    // Same column again reverses the order
    function sort(role: string): void {
        descending = sortBy === role ? !descending : true
        sortBy = role
        armed = ""
        message = ""
    }

    function select(index: int): void {
        selectedIndex = index
        armed = ""
        message = ""
    }

    function move(step: int): void {
        if (keys.length === 0) return
        const i = Math.max(0, Math.min(keys.length - 1, selectedIndex + step))
        select(i)
        list.positionViewAtIndex(i, ListView.Contain)
    }

    // First press arms, second press sends SIGTERM
    function terminate(): void {
        const p = byKey[selected]
        if (!p || killer.running) return
        list.positionViewAtIndex(selectedIndex, ListView.Contain)
        if (armed !== selected) {
            armed = selected
            message = `Press Del again to end ${p.name} (PID ${p.pid})`
            return
        }
        armed = ""
        message = `Sent SIGTERM to ${p.name}`
        killer.command = ["kill", "-TERM", p.pid]
        killer.running = true
    }

    function formatMem(bytes: real): string {
        return bytes >= 1073741824 ? (bytes / 1073741824).toFixed(1) + " GiB"
                                   : Math.round(bytes / 1048576) + " MiB"
    }

    radius: 20
    color: "#1e1e2e"
    focus: true

    // The first letter of each column title sorts by it
    Keys.onPressed: event => {
        if (event.isAutoRepeat
                || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return
        const column = columns.find(
            c => event.key === c.title[0].toUpperCase().charCodeAt(0))
        if (!column)
            return
        sort(column.role)
        event.accepted = true
    }
    Keys.onUpPressed: move(-1)
    Keys.onDownPressed: move(1)
    Keys.onLeftPressed: event => {
        if (event.modifiers & Qt.ControlModifier) moveRequested(false)
    }
    Keys.onRightPressed: event => {
        if (event.modifiers & Qt.ControlModifier) moveRequested(true)
    }
    Keys.onEscapePressed: armed !== "" ? select(selectedIndex) : closeRequested()
    Keys.onDeletePressed: event => { if (!event.isAutoRepeat) terminate() }

    Process {
        id: killer
        stderr: StdioCollector { id: errors }
        onExited: exitCode => {
            if (exitCode !== 0)
                table.message = "Could not end it: " + errors.text.trim()
        }
    }

    component Cell: Text {
        required property var column
        width: column.width
        horizontalAlignment: column.right ? Text.AlignRight : Text.AlignLeft
        textFormat: Text.PlainText      // process names are untrusted
        elide: Text.ElideRight
        font.pixelSize: 12
        font.features: { "tnum": 1 }
    }

    Row {
        id: header
        anchors { top: parent.top; left: parent.left; margins: 14 }
        spacing: 2

        Repeater {
            model: table.columns
            Cell {
                required property var modelData
                column: modelData
                text: modelData.title + (table.sortBy !== modelData.role ? ""
                      : table.descending ? " ▾" : " ▴")
                color: table.sortBy === modelData.role ? "#89b4fa" : "#a6adc8"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: table.sort(parent.column.role)
                }
            }
        }
    }

    ListView {
        id: list
        anchors {
            top: header.bottom; bottom: footer.top
            left: parent.left; right: parent.right
            margins: 8
        }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // The model is the positions 0..n-1, so rows never move and the scroll stays put
        model: ScriptModel { values: table.keys.map((key, i) => i) }

        delegate: Rectangle {
            id: row
            required property int modelData    // row position
            readonly property string key: table.keys[modelData] ?? ""
            readonly property var p: table.byKey[key] ?? null
            readonly property bool isArmed: key !== "" && table.armed === key

            width: ListView.view.width
            height: 28
            radius: 8
            color: isArmed ? "#f9e2af" : table.selectedIndex === modelData ? "#313244" : "transparent"

            Row {
                anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                spacing: 2

                Repeater {
                    model: table.columns
                    Cell {
                        required property var modelData
                        column: modelData
                        color: row.isArmed ? "#1e1e2e" : "#cdd6f4"
                        text: !row.p ? ""
                            : modelData.role === "cpu" ? row.p.cpu.toFixed(1) + "%"
                            : modelData.role === "mem" ? table.formatMem(row.p.mem)
                            : row.p[modelData.role]
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: { table.select(row.modelData); table.forceActiveFocus() }
            }
        }
    }

    Text {
        id: footer
        anchors { bottom: parent.bottom; left: parent.left; right: parent.right; margins: 12 }
        text: table.message || "↑↓ select   Del end process   Ctrl+←→ move   n c m s p u sort   Esc close"
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: table.armed !== "" ? "#f9e2af" : "#a6adc8"
        font.pixelSize: 12
    }
}
