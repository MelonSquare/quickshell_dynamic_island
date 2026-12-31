import Quickshell
import QtQuick
import "Fuzzy.js" as Fuzzy

Board {
    id: page
    topPadding: 10

    signal closeRequested

    // Used for entries with Terminal=true, which Quickshell doesn't handle
    readonly property var terminal: ["ghostty", "+new-window", "-e"]

    readonly property var results: {
        const query = input.text.trim()
        const scored = []
        for (const app of DesktopEntries.applications.values) {
            let score = 0
            if (query !== "") {
                const fields = [
                    { text: app.name, weight: 1 },
                    { text: app.genericName, weight: 0.6 },
                    { text: app.id, weight: 0.5 }
                ]
                for (const keyword of app.keywords)
                    fields.push({ text: keyword, weight: 0.5 })
                score = Fuzzy.match(query, fields)
                if (score === null)
                    continue
                // Frequent apps win close matches, not clearly better ones
                score += Math.min(AppUsage.count(app.id), 20)
            }
            scored.push({ app, score, count: AppUsage.count(app.id) })
        }
        // Best match, then most launched, then alphabetical.
        // With an empty query every score is 0, so launch count decides.
        scored.sort((a, b) => b.score - a.score || b.count - a.count
                           || a.app.name.localeCompare(b.app.name))
        return scored.map(s => s.app)
    }

    // Runs every time the page is opened
    function reset(): void {
        input.clear()
        list.currentIndex = 0
        list.positionViewAtBeginning()
        input.forceActiveFocus()
    }

    function move(step: int): void {
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    function launch(app: var): void {
        if (!app)
            return
        const command = Array.from(app.command)
        Quickshell.execDetached({
            command: app.runInTerminal ? terminal.concat(command) : command,
            workingDirectory: app.workingDirectory
        })
        closeRequested()
        AppUsage.record(app.id)
    }

    Component.onCompleted: Qt.callLater(page.reset)
    onEnabledChanged: if (enabled) Qt.callLater(page.reset)

    Column {
        width: parent.width
        spacing: 12

        // Search field
        Rectangle {
            width: parent.width
            height: 36
            radius: 12
            color: "#1e1e2e"
            border { width: 1; color: input.activeFocus ? "#89b4fa" : "#313244" }

            Text {
                id: searchIcon
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                text: "\uf002"   // nf-fa-search
                color: "#89b4fa"
                font.family: "Symbols Nerd Font"
                font.pixelSize: 14
            }

            TextInput {
                id: input
                anchors {
                    left: searchIcon.right; leftMargin: 8
                    right: parent.right; rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                color: "#cdd6f4"
                selectionColor: "#89b4fa"
                selectedTextColor: "#1e1e2e"
                font.pixelSize: 13
                clip: true

                onTextChanged: {
                    list.currentIndex = 0
                    list.positionViewAtBeginning()
                }

                Keys.onUpPressed: page.move(-1)
                Keys.onDownPressed: page.move(1)
                Keys.onReturnPressed: page.launch(page.results[list.currentIndex])
                Keys.onEnterPressed: page.launch(page.results[list.currentIndex])
                Keys.onEscapePressed: page.closeRequested()

                // preeditText: hide while an IME (e.g. Hangul) is composing
                Text {
                    visible: input.text === "" && input.preeditText === ""
                    text: "Search..."
                    color: "#a6adc8"
                    font: input.font
                }
            }
        }

        ListView {
            id: list
            width: parent.width
            // At most 6 whole rows: 52 px each with 6 px gaps
            height: count === 0 ? 60 : Math.min(count, 6) * 58 - 6
            spacing: 6
            clip: true
            snapMode: ListView.SnapToItem
            boundsBehavior: Flickable.StopAtBounds
            onCountChanged: if (currentIndex < 0 && count > 0) currentIndex = 0

            model: ScriptModel { values: page.results }

            delegate: AppLauncherItem {
                required property var modelData

                width: ListView.view.width
                appName: modelData.name
                detail: modelData.genericName || modelData.comment
                icon: modelData.icon
                isFocused: ListView.isCurrentItem

                onLaunchRequested: page.launch(modelData)
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: "No matching apps"
                color: "#a6adc8"
                font.pixelSize: 13
            }
        }
    }
}
