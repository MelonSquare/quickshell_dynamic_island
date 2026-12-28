import QtQuick

Item {
    // IslandView sizes itself from these; the pill adds its own padding
    implicitWidth: 515
    implicitHeight: 307

    Text {
        anchors.centerIn: parent
        text: "Hello, World!"
        color: "#cdd6f4"
        font.pixelSize: 24
    }
}
