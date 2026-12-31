import Quickshell
import QtQuick

// The circles on one side of the pill. Must be a sibling of the pill.
Item {
    id: side

    required property var items
    required property Item pill
    required property bool leftOfPill
    required property real size      // circle diameter
    property real gap: 6
    readonly property alias hovered: hover.hovered

    // Starts at the pill's edge, so the first gap counts as hovered too
    width: items.length * (size + gap)
    height: size
    // Follows the pill frame by frame, so it shares the pill's animation
    x: Math.round(leftOfPill ? pill.x - width : pill.x + pill.width)
    y: pill.y

    HoverHandler { id: hover }

    Repeater {
        // Keeps existing delegates when the list changes
        model: ScriptModel { values: side.items }

        delegate: TrayIcon {
            required property var modelData
            required property int index

            // Distance from the pill's edge; animates when a neighbour leaves
            property real offset: side.gap + index * (side.size + side.gap)
            Behavior on offset {
                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
            }

            item: modelData
            width: side.size
            height: side.size
            x: side.leftOfPill ? side.width - offset - width : offset
        }
    }
}
