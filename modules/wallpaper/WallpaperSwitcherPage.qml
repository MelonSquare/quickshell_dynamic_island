import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 10
    implicitWidth: 800   // wider than the 483 px board pages

    signal closeRequested

    readonly property var results: {
        const query = input.text.toLowerCase()
        return Wallpapers.files.filter(
            path => Wallpapers.fileName(path).toLowerCase().includes(query))
    }
    readonly property string selected: results[list.currentIndex] ?? ""

    // Runs every time the page is opened
    function reset(): void {
        input.clear()
        Wallpapers.scan()   // pick up newly added files
        input.forceActiveFocus()
    }

    function move(step: int): void {
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
    }

    function applyCurrent(): void {
        if (selected !== "")
            Wallpapers.apply(selected)
    }

    // Same pattern as AppLauncherPage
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

                onTextChanged: list.currentIndex = 0

                Keys.onLeftPressed: page.move(-1)
                Keys.onRightPressed: page.move(1)
                Keys.onReturnPressed: page.applyCurrent()
                Keys.onEnterPressed: page.applyCurrent()
                Keys.onEscapePressed: page.closeRequested()

                // preeditText: hide while an IME (e.g. Hangul) is composing
                Text {
                    visible: input.text === "" && input.preeditText === ""
                    text: "Search wallpapers..."
                    color: Theme.subtext
                    font: input.font
                }
            }
        }

        // Carousel
        Item {
            width: parent.width
            height: 252

            ListView {
                id: list

                readonly property int itemWidth: 448   // 16:9
                readonly property int itemHeight: 252

                anchors.fill: parent
                orientation: ListView.Horizontal
                clip: true
                // Move with arrows, wheel or click; no dragging
                interactive: false

                // Keeps the current item in the middle and slides to it
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (width - itemWidth) / 2
                preferredHighlightEnd: preferredHighlightBegin + itemWidth
                highlightMoveDuration: 250
                highlightMoveVelocity: -1

                onCountChanged: if (currentIndex < 0 && count > 0) currentIndex = 0

                model: ScriptModel { values: page.results }

                delegate: Item {
                    id: entry

                    required property string modelData
                    required property int index
                    readonly property bool focused: ListView.isCurrentItem

                    width: list.itemWidth
                    height: list.itemHeight

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: 12
                        color: Theme.surfaceAlt   // shown while the image loads
                        scale: entry.focused ? 1 : 0.75
                        opacity: entry.focused ? 1 : 0.4

                        Behavior on scale {
                            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                        }
                        Behavior on opacity { NumberAnimation { duration: 250 } }

                        Image {
                            anchors.fill: parent
                            source: Wallpapers.url(entry.modelData)
                            sourceSize: Qt.size(896, 504)   // thumbnail, not full size
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        // A side image moves to the middle; the middle one is applied
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (entry.focused)
                                    page.applyCurrent()
                                else
                                    list.currentIndex = entry.index
                            }
                        }
                    }
                }
            }

            WheelHandler {
                property real travelled: 0
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                // One step per wheel notch (120); touchpads send smaller pieces
                onWheel: event => {
                    travelled += event.angleDelta.y || event.angleDelta.x
                    if (Math.abs(travelled) >= 120) {
                        page.move(travelled > 0 ? -1 : 1)
                        travelled = 0
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: list.count === 0
                text: Wallpapers.files.length === 0
                    ? "No images in " + Wallpapers.directory : "No matches"
                textFormat: Text.PlainText
                color: Theme.subtext
                font.pixelSize: 13
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: page.selected === "" ? " " : Wallpapers.fileName(page.selected)
            textFormat: Text.PlainText
            elide: Text.ElideMiddle
            color: Theme.text
            font.pixelSize: 13
        }
    }
}
