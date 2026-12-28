import QtQuick

// Placeholder block; no behaviour yet
Rectangle {
    property alias label: text.text

    radius: 12
    color: "#313244"

    Text {
        id: text
        anchors.centerIn: parent
        color: "#cdd6f4"
        font.pixelSize: 13
    }
}
