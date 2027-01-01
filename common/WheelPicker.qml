import QtQuick
import QtQuick.Controls
import qs.common

// One wheel column: drag, flick, scroll, or click a neighbour
Item {
    id: picker

    property alias value: tumbler.currentIndex
    property int rowHeight: 34
    readonly property bool moving: tumbler.moving
    property int count: 60   // rows 0 .. count-1

    implicitWidth: 64
    implicitHeight: rowHeight * 5

    function step(by: int): void {
        tumbler.currentIndex = (tumbler.currentIndex + by + tumbler.count) % tumbler.count
    }

    // Selection band behind the centre row
    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: picker.rowHeight
        radius: 10
        color: Theme.surfaceAlt
    }

    Tumbler {
        id: tumbler
        anchors.fill: parent
        model: picker.count
        visibleItemCount: 5
        wrap: true
        background: null
        flickDeceleration: 500    // default 100; higher stops sooner

        // Own view, to shorten the animation to the chosen number
        contentItem: PathView {
            id: view
            model: tumbler.model
            delegate: tumbler.delegate
            clip: true
            pathItemCount: tumbler.visibleItemCount + 1
            flickDeceleration: tumbler.flickDeceleration
            highlightMoveDuration: 150
            highlightRangeMode: PathView.StrictlyEnforceRange
            preferredHighlightBegin: 0.5
            preferredHighlightEnd: 0.5
            dragMargin: width / 2

            path: Path {
                startX: view.width / 2
                startY: -picker.rowHeight / 2

                PathLine {
                    x: view.width / 2
                    y: view.height + picker.rowHeight / 2
                }
            }
        }

        delegate: Text {
            required property int index
            readonly property real distance: Math.abs(Tumbler.displacement)

            text: String(index).padStart(2, "0")
            color: distance < 0.5 ? Theme.textBright : Theme.subtext
            opacity: Math.max(0, 1 - distance / 3)
            scale: Math.max(0.7, 1 - distance * 0.12)
            font.pixelSize: 22
            font.features: { "tnum": 1 }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            TapHandler {
                onTapped: picker.step(Math.round(-parent.Tumbler.displacement))
            }
        }
    }

    // Mouse wheel and touchpad; clicks and drags pass through
    MouseArea {
        property real travelled: 0

        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            travelled += wheel.angleDelta.y
            const steps = Math.trunc(travelled / 120)   // one notch is 120
            if (steps !== 0) {
                travelled -= steps * 120
                picker.step(-steps)
            }
        }
    }
}
