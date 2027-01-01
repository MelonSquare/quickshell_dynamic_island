import QtQuick
import qs.common

// The background shape. It resizes itself to fit whichever view is current.
Rectangle {
    id: pill

    property Item current
    readonly property alias hovered: hover.hovered

    color: Theme.base
    radius: 20
    clip: true

    implicitWidth: current ? Math.max(current.implicitWidth + 45, 75) : 75
    implicitHeight: current ? Math.max(current.implicitHeight + 13, 20) : 20

    // Size of the largest view, shown or not. Hovering does not change these.
    readonly property real maxWidth: largest("reservedWidth", 45, 75)
    readonly property real maxHeight: largest("reservedHeight", 13, 20)

    function largest(prop, padding, minimum) {
        let size = minimum
        for (const child of pill.children)
            if (child instanceof IslandView)
                size = Math.max(size, child[prop] + padding)
        return size
    }

    Behavior on implicitWidth {
        NumberAnimation { duration: 300; easing.type: Easing.OutBack }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }

    // Stays hovered while the pointer is over buttons inside a view
    HoverHandler { id: hover }
}
