import QtQuick

Board {
    title: "Power"

    Row {
        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: ["Lock", "Logout", "Suspend", "Reboot", "Shutdown"]

            Tile {
                required property string modelData
                width: 85
                height: 85
                label: modelData
            }
        }
    }
}
