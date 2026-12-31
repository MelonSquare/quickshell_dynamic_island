import QtQuick

// Placeholder block; no behaviour yet
Rectangle {
    property alias label: text.text

    radius: 12
    color: Theme.surfaceAlt

    Text {
        id: text
        anchors.centerIn: parent
        color: Theme.text
        font.pixelSize: 13
    }
}
