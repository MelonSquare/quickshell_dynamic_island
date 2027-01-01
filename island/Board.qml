import QtQuick

// Common frame for every page
Item {
    id: board

    default property alias content: body.data

    readonly property real contentHeight: body.children.length > 0
                                        ? body.children[0].implicitHeight : 0
    // 6.5 px of pill padding adds to these, so 16 matches the 22.5 px sides
    property real topPadding: 16      // a page with a text header can tighten this
    property real bottomPadding: 16
    implicitWidth: 483
    implicitHeight: contentHeight + topPadding + bottomPadding

    // No side margins: IslandPill's own padding already gives 22.5 px per side
    Item {
        id: body
        height: board.contentHeight
        anchors {
            top: parent.top
            left: parent.left; right: parent.right
            topMargin: board.topPadding
        }
    }
}
