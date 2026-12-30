import QtQuick

// Common frame for every page
Item {
    id: board

    default property alias content: body.data

    readonly property real contentHeight: body.children.length > 0
                                        ? body.children[0].implicitHeight : 0
    readonly property real verticalPadding: 28   // below: room for the page dots
    property real topPadding: verticalPadding    // a page can tighten this
    property real bottomPadding: verticalPadding // and this, if it has no dots
    implicitWidth: 483
    implicitHeight: contentHeight + topPadding + verticalPadding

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
