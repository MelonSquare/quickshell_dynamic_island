import Quickshell
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 10   // same as ControlCenterPage

    signal closeRequested

    readonly property var results: {
        const query = input.text.toLowerCase()
        return Cliphist.entries.filter(
            e => `${e.content} ${e.type} ${e.detail}`.toLowerCase().includes(query))
    }

    // Runs every time the page is opened
    function reset(): void {
        input.clear()
        list.currentIndex = 0
        list.positionViewAtBeginning()
        Cliphist.refresh()
        input.forceActiveFocus()
    }

    function move(step: int): void {
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    function copyCurrent(): void {
        const entry = results[list.currentIndex]
        if (!entry)
            return
        Cliphist.copy(entry.id)
        closeRequested()
    }

    Component.onCompleted: Qt.callLater(page.reset)
    onEnabledChanged: if (enabled) Qt.callLater(page.reset)

    Column {
        width: parent.width
        spacing: 12

        // Header
        Item {
            width: parent.width
            implicitHeight: 30

            Text {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: "Clipboard"
                color: Theme.textBright
                font.pixelSize: 15
            }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${Cliphist.entries.length} ${Cliphist.entries.length === 1 ? "item" : "items"}`
                    color: Theme.subtext
                    font.pixelSize: 12
                }
                IconButton {
                    icon: "\uf1f8"   // nf-fa-trash
                    confirm: true    // wiping can't be undone
                    onClicked: Cliphist.wipe()
                }
            }
        }

        // Search field
        Rectangle {
            width: parent.width
            height: 36
            radius: 12
            color: Theme.surface

            Text {
                id: searchIcon
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                text: "\uf002"   // nf-fa-search
                color: Theme.accent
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
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.surfaceSolid
                font.pixelSize: 13
                clip: true

                onTextChanged: {
                    list.currentIndex = 0
                    list.positionViewAtBeginning()
                }

                Keys.onUpPressed: page.move(-1)
                Keys.onDownPressed: page.move(1)
                Keys.onReturnPressed: page.copyCurrent()
                Keys.onEnterPressed: page.copyCurrent()
                Keys.onEscapePressed: page.closeRequested()
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier)) {
                        const entry = page.results[list.currentIndex]
                        if (entry)
                            Cliphist.remove(entry.id)
                        event.accepted = true
                    }
                }

                // preeditText: hide while an IME (e.g. Hangul) is composing
                Text {
                    visible: input.text === "" && input.preeditText === ""
                    text: "Search history..."
                    color: Theme.subtext
                    font: input.font
                }
            }
        }

        // ListView, not Repeater: only rows on screen are created
        ListView {
            id: list
            width: parent.width
            // Fits the results (56 px rows, 8 px gaps), at most 5 whole rows
            height: Math.max(60, Math.min(312, page.results.length * 64 - 8))
            spacing: 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            onCountChanged: if (currentIndex < 0 && count > 0) currentIndex = 0

            model: ScriptModel {
                values: page.results
                objectProp: "id"
            }

            delegate: ClipboardItem {
                required property var modelData
                required property int index

                width: ListView.view.width
                entryId: modelData.id
                content: modelData.content
                type: modelData.type
                detail: modelData.detail
                isFocused: ListView.isCurrentItem

                onSelected: list.currentIndex = index
                onCopyRequested: Cliphist.copy(entryId)
                onRemoveRequested: Cliphist.remove(entryId)
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: input.text === "" ? "Copy something and it shows up here" : "No matches"
                color: Theme.subtext
                font.pixelSize: 13
            }
        }
    }
}
