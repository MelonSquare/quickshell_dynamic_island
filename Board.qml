import QtQuick

// Common frame for every page: a title and a content area
Item {
    id: board

    default property alias content: body.data

    readonly property real contentHeight: body.children.length > 0
                                        ? body.children[0].implicitHeight : 0
    readonly property real verticalPadding: 28
    implicitHeight: contentHeight + 2 * vertivalPadding

    Item {
        id: body
        height: board.contentHeight
        anchors {
            top: parent.top;
            left: parent.left; right: parent.right
            topMargin: board.verticalPadding
            leftMargin: 16
            rightMargin: 16
        }
    }
}
