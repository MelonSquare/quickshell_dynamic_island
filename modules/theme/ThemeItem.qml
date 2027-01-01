import QtQuick
import qs.common

// One theme. The row uses the current theme; the swatches use the listed one.
Rectangle {
    id: root

    required property string themeName
    required property var colors
    property bool isFocused: false
    property bool isActive: false

    signal applyRequested

    implicitHeight: 52
    radius: 10
    color: isFocused ? Theme.surfaceAlt : area.containsMouse ? Theme.surfaceHover : Theme.surface
    Behavior on color { ColorAnimation { duration: 100 } }

    // Main colors: pill (base), card (surface) and text
    Rectangle {
        id: tile
        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
        width: 36
        height: 36
        radius: 8
        color: root.colors.base

        Rectangle {
            anchors { fill: parent; margins: 4 }
            radius: 6
            color: root.colors.surface

            Text {
                anchors.centerIn: parent
                text: "Aa"
                color: root.colors.text
                font.pixelSize: 13
                font.bold: true
            }
        }
    }

    Column {
        anchors {
            left: tile.right; leftMargin: 10
            right: strip.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        Text {
            width: parent.width
            text: root.themeName
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.pixelSize: 13
        }
        Text {
            visible: root.isActive
            text: "In use"
            color: Theme.accent
            font.pixelSize: 11
        }
    }

    // Other key colors, shown on that theme's own card color
    Rectangle {
        id: strip
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        width: dots.width + 16
        height: 30
        radius: height / 2
        color: root.colors.surface

        Row {
            id: dots
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: ["surfaceAlt", "overlay", "accent", "warning", "danger", "success"]

                Rectangle {
                    required property string modelData
                    width: 14
                    height: 14
                    radius: 7
                    color: root.colors[modelData]
                }
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.applyRequested()
    }
}
