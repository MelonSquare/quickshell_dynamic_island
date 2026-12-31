import Quickshell
import QtQuick

Board {
    id: page
    topPadding: 10

    signal closeRequested

    readonly property var results: {
        const query = input.text.trim().toLowerCase()
        return Themes.themes.filter(t => t.name.toLowerCase().includes(query))
    }
    // Colors of the focused theme, for the preview below the list
    readonly property var preview: results[list.currentIndex]?.colors ?? Theme.p

    function selectActive(): void {
        const i = results.findIndex(t => t.name === Theme.name)
        list.currentIndex = Math.max(0, i)
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    // Runs every time the page is opened
    function reset(): void {
        input.clear()
        Themes.scan()   // pick up newly added files
        selectActive()
        input.forceActiveFocus()
    }

    function move(step: int): void {
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    function applyCurrent(): void {
        const theme = results[list.currentIndex]
        if (theme)
            Theme.select(theme.name)
    }

    // The parent is BoardPager's Loader, which is the PathView delegate
    readonly property bool current: parent ? parent.PathView.isCurrentItem : false
    // Asks Island for the keyboard while this page is shown
    readonly property bool wantsKeyboard: true

    // Reset only when swiped to: the pager also creates off-screen pages
    onCurrentChanged: if (current) Qt.callLater(page.reset)
    // Themes load one by one; start on the one in use
    onResultsChanged: if (input.text === "") Qt.callLater(page.selectActive)

    Column {
        width: parent.width
        spacing: 12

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
                selectedTextColor: Theme.surface
                font.pixelSize: 13
                clip: true

                onTextChanged: list.currentIndex = 0

                Keys.onUpPressed: page.move(-1)
                Keys.onDownPressed: page.move(1)
                Keys.onReturnPressed: page.applyCurrent()
                Keys.onEnterPressed: page.applyCurrent()
                Keys.onEscapePressed: page.closeRequested()

                // preeditText: hide while an IME (e.g. Hangul) is composing
                Text {
                    visible: input.text === "" && input.preeditText === ""
                    text: "Search themes..."
                    color: Theme.subtext
                    font: input.font
                }
            }
        }

        ListView {
            id: list
            width: parent.width
            // At most 4 whole rows: 52 px each with 6 px gaps
            height: count === 0 ? 60 : Math.min(count, 4) * 58 - 6
            spacing: 6
            clip: true
            snapMode: ListView.SnapToItem
            boundsBehavior: Flickable.StopAtBounds
            onCountChanged: if (currentIndex < 0 && count > 0) currentIndex = 0

            model: ScriptModel {
                values: page.results
                objectProp: "name"
            }

            delegate: ThemeItem {
                required property var modelData
                required property int index

                width: ListView.view.width
                themeName: modelData.name
                colors: modelData.colors
                isFocused: ListView.isCurrentItem
                isActive: modelData.name === Theme.name

                onApplyRequested: {
                    list.currentIndex = index
                    page.applyCurrent()
                }
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: "No matching themes"
                color: Theme.subtext
                font.pixelSize: 13
            }
        }

        // Preview of the focused theme: a card (surface) on the pill (base)
        Rectangle {
            width: parent.width
            height: card.height + 12
            radius: 14
            color: page.preview.base

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: parent.width - 12
                height: legend.implicitHeight + 20
                radius: 10
                color: page.preview.surface

                Grid {
                    id: legend
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    columns: 3
                    rowSpacing: 8

                    Repeater {
                        model: [
                            { role: "text", use: "Text, slider fill" },
                            { role: "accent", use: "Icons, toggle on" },
                            { role: "surfaceAlt", use: "Focused row, track" },
                            { role: "overlay", use: "Hover, toggle off" },
                            { role: "warning", use: "Confirm button" },
                            { role: "danger", use: "Alerts, low battery" },
                            { role: "success", use: "Battery icon" }
                        ]

                        Row {
                            required property var modelData
                            width: (card.width - 20) / 3
                            spacing: 6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12
                                height: 12
                                radius: 6
                                color: page.preview[parent.modelData.role]
                            }
                            Text {
                                text: parent.modelData.use
                                color: page.preview.text
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
