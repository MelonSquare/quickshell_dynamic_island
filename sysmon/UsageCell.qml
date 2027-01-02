import Quickshell.Widgets
import QtQuick

// A cup that fills with "water" up to the usage level
ClippingRectangle {
    id: cell

    required property string target
    required property string icon
    required property int percentage      // -1 = not measured yet
    required property color fillColor
    property string detail

    implicitHeight: 190
    radius: 20
    color: "#1e1e2e"

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * Math.max(0, Math.min(100, cell.percentage)) / 100
        color: Qt.alpha(cell.fillColor, 0.4)    // translucent keeps the text readable
        Behavior on height { NumberAnimation { duration: 600; easing.type: Easing.InOutCubic } }

        Rectangle {                             // water surface
            width: parent.width
            height: Math.min(3, parent.height)
            color: cell.fillColor
        }
    }

    Column {
        anchors { left: parent.left; top: parent.top; margins: 16 }
        spacing: 2
        Text { text: cell.target; color: "#ffffff"; font.pixelSize: 20; font.bold: true }
        Text { text: cell.detail; color: "#cdd6f4"; font.pixelSize: 13 }
    }

    Rectangle {
        anchors { right: parent.right; top: parent.top; margins: 14 }
        width: 40
        height: 40
        radius: 20
        color: "#313244"
        Text {
            anchors.centerIn: parent
            text: cell.icon
            color: cell.fillColor
            font.family: "Symbols Nerd Font"
            font.pixelSize: 20
        }
    }

    Text {
        anchors { right: parent.right; bottom: parent.bottom; margins: 16 }
        text: cell.percentage < 0 ? "–" : cell.percentage + "%"
        color: "#ffffff"
        font.pixelSize: 32
        font.features: { "tnum": 1 }
    }
}
