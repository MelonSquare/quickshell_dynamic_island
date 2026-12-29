import QtQuick

// Dims the page and asks before a destructive action
Rectangle {
    id: popup

    property string message
    property string confirmText
    signal accepted
    signal rejected

    color: "#cc101010"

    // Swallow clicks and drags so nothing underneath reacts.
    // preventStealing stops the PathView from turning a drag into a page swipe.
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        onClicked: popup.rejected()
    }

    component Choice: Rectangle {
        id: choice

        property alias label: caption.text
        signal clicked

        width: 110
        height: 34
        radius: 10
        color: area.containsMouse ? "#585b70" : "#313244"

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

    Rectangle {
        anchors.centerIn: parent
        width: 300
        height: 120
        radius: 14
        color: "#1e1e2e"

        // Clicks on the card itself must not dismiss the popup
        MouseArea {
            anchors.fill: parent
            preventStealing: true
        }

        Column {
            anchors.centerIn: parent
            spacing: 18

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: popup.message
                color: "#cdd6f4"
                font.pixelSize: 15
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
