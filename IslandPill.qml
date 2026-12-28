import QtQuick

// The background shape. It resizes itself to fit whichever view is current.
Rectangle {
    id: pill

    property Item current
    readonly property alias hovered: hover.hovered

    color: "#101010"
    radius: 20
    clip: true

    implicitWidth: current ? Math.max(current.implicitWidth + 45, 75) : 75
    implicitHeight: current ? Math.max(current.implicitHeight + 13, 20) : 20

    Behavior on implicitWidth {
        NumberAnimation { duration: 300; easing.type: Easing.OutBack }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }

    // Stays hovered while the pointer is over buttons inside a view
    HoverHandler { id: hover }
}
