import Quickshell
import QtQuick

// Speech bubble in its own surface, hanging below anchor.item
PopupWindow {
    id: popup

    property string message
    property string confirmText
    readonly property bool hovered: visible && hover.hovered
    signal accepted
    signal rejected

    // Popup's top-centre sits on the item's bottom-centre
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: 260
    implicitHeight: 96
    color: "transparent"

    component Choice: Rectangle {
        id: choice

        property alias label: caption.text
        signal clicked

        width: 110
        height: 34
        radius: 10
        color: area.containsMouse ? "#585b70" : "#45475a"

        Text {
            id: caption
            anchors.centerIn: parent
            color: "#cdd6f4"
            font.pixelSize: 13
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.clicked()
        }
    }

    Item {
        anchors.fill: parent

        HoverHandler { id: hover }

        // The tip: a square turned 45 degrees, half hidden behind the card
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: card.y - height / 2
            width: 14
            height: 14
            rotation: 45
            color: card.color
        }

        Rectangle {
            id: card
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 84
            radius: 14
            color: "#313244"

            Column {
                anchors.centerIn: parent
                spacing: 12

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: popup.message
                    color: "#cdd6f4"
                    font.pixelSize: 14
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12

                    Choice {
                        label: "Cancel"
                        onClicked: popup.rejected()
                    }
                    Choice {
                        label: popup.confirmText
                        onClicked: popup.accepted()
                    }
                }
            }
        }
    }
}
