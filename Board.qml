import QtQuick

// Common frame for every page: a title and a content area
Item {
    id: board

    property string title
    default property alias content: body.data

    Text {
        id: label
        anchors { top: parent.top; left: parent.left; margins: 16 }
        text: board.title
        color: "#cdd6f4"
        font.pixelSize: 18
    }

    Item {
        id: body
        anchors {
            top: label.bottom; bottom: parent.bottom
            left: parent.left; right: parent.right
            margins: 16
            bottomMargin: 24   // room for the page dots
        }
    }
}
