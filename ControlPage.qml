import QtQuick

Board {
    title: "Control Center"

    Column {
        anchors.centerIn: parent
        spacing: 12

        Grid {
            columns: 2
            spacing: 10

            Repeater {
                model: ["Wi-Fi", "Bluetooth", "Do Not Disturb", "Night Light"]

                Tile {
                    required property string modelData
                    width: 200
                    height: 52
                    label: modelData
                }
            }
        }

        Tile { width: 410; height: 36; label: "Volume" }
        Tile { width: 410; height: 36; label: "Brightness" }
    }
}
