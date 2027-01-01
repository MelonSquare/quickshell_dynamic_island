import QtQuick
import qs.modules.calendar
import qs.modules.controlcenter
import qs.modules.power
import qs.modules.timer

// Circular pages, swapped by dragging with the left button
Item {
    readonly property real maxPageWidth: 483
    implicitWidth: pages.currentItem?.item?.implicitWidth ?? maxPageWidth
    readonly property real maxPageHeight: 460   // must fit the tallest page
    readonly property bool busy: pages.currentItem?.item?.busy ?? false
    implicitHeight: pages.currentItem?.item?.implicitHeight ?? maxPageHeight

    // Fires once the close fade has finished, so the jump is never seen
    onVisibleChanged: {
        if (!visible)
            pages.positionViewAtIndex(0, PathView.Center)
    }

    function step(direction: int): void {
        // Set the slide direction explicitly, so it matches the requested step
        pages.movementDirection = direction > 0 ? PathView.Negative
                                                : PathView.Positive
        if (direction > 0)
            pages.incrementCurrentIndex()
        else
            pages.decrementCurrentIndex()
    }

    function showTimer(): void {
        const i = pages.model.indexOf(timerPage)
        pages.currentIndex = i
        pages.positionViewAtIndex(i, PathView.Center)
    }

    PathView {
        id: pages
        anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
        width: parent.maxPageWidth
        height: parent.maxPageHeight
        clip: true

        snapMode: PathView.SnapOneItem                     // one page per drag
        highlightRangeMode: PathView.StrictlyEnforceRange  // keeps currentIndex in sync
        preferredHighlightBegin: 0.5                       // current page sits mid-path
        preferredHighlightEnd: 0.5
        highlightMoveDuration: 250

        // A straight line, one page width per item, centred on the view.
        // PathView wraps items from one end of the path to the other.
        path: Path {
            startX: pages.width / 2 - pages.count * pages.width / 2
            startY: pages.height / 2

            PathLine {
                x: pages.width / 2 + pages.count * pages.width / 2
                y: pages.height / 2
            }
        }

        // One component per page
        model: [controlCenterPage, calendarPage, timerPage, powerPage]
        delegate: Loader {
            required property Component modelData
            width: pages.width
            height: pages.height
            sourceComponent: modelData
        }
    }

    Component { id: controlCenterPage; ControlCenterPage {} }
    Component { id: calendarPage; CalendarPage {} }
    Component { id: timerPage; TimerPage{} }
    Component { id: powerPage; PowerPage {} }
}
