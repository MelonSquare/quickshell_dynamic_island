import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import qs.common
import qs.services

Rectangle {
    id: root

    required property string entryId
    required property string content
    property string type
    property string detail
    property bool isFocused: false

    signal selected
    signal copyRequested
    signal removeRequested

    readonly property string icon: type === "Link" ? "\uf0c1"    // nf-fa-link
                                 : type === "File" ? "\uf15b"    // nf-fa-file
                                 : type === "Image" ? "\uf03e"   // nf-fa-image
                                 : "\uf031"                      // nf-fa-font

    // CSS writes alpha last (#RRGGBBAA), QML reads it first (#AARRGGBB)
    function qmlColor(hex: string): string {
        return hex.length === 9 ? "#" + hex.slice(7) + hex.slice(1, 7) : hex
    }

    implicitHeight: 56
    radius: 10
    color: isFocused ? Theme.surfaceAlt : Theme.surface
    Behavior on color { ColorAnimation { duration: 100 } }

    MouseArea {
        anchors.fill: parent
        onClicked: root.selected()
    }

    // Accent bar on the focused row
    Rectangle {
        anchors { left: parent.left; leftMargin: 3; verticalCenter: parent.verticalCenter }
        width: 3
        height: 24
        radius: 1.5
        color: Theme.accent
        visible: root.isFocused
    }

    // Clips the thumbnail to the rounded corners
    ClippingRectangle {
        id: swatch
        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
        width: 36
        height: 36
        radius: 6
        color: root.type === "Color" ? root.qmlColor(root.content)
             : root.isFocused ? Theme.overlay : Theme.surfaceAlt

        Text {
            anchors.centerIn: parent
            visible: root.type !== "Color" && thumb.status !== Image.Ready
            text: root.icon
            color: Theme.accent
            font.family: "Symbols Nerd Font"
            font.pixelSize: 16
        }
        Image {
            id: thumb
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(72, 72)
            asynchronous: true
            cache: false
        }
    }

    // cliphist only hands out bytes, so write the image to a file first
    Process {
        command: ["sh", "-c", 'umask 077; mkdir -p "$1" && cliphist decode "$2" > "$1/$2"',
                  "sh", Cliphist.thumbDir, root.entryId]
        running: root.type === "Image"
        onExited: exitCode => {
            if (exitCode === 0)
                thumb.source = "file://" + Cliphist.thumbDir + "/" + root.entryId
        }
    }

    Column {
        anchors {
            left: swatch.right; leftMargin: 10
            right: buttons.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        Text {
            width: parent.width
            text: root.content
            textFormat: Text.PlainText   // clipboard data is untrusted
            elide: Text.ElideRight
            color: Theme.text
            font.pixelSize: 13
        }
        Text {
            width: parent.width
            text: root.type + ": " + root.detail
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.subtext
            font.pixelSize: 11
        }
    }

    // "Copied" popup, next to the copy button
    Rectangle {
        anchors { right: buttons.left; rightMargin: 4; verticalCenter: parent.verticalCenter }
        width: 64
        height: 26
        radius: 8
        color: Theme.overlay
        opacity: toast.running ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }

        Text {
            anchors.centerIn: parent
            text: "Copied"
            color: Theme.text
            font.pixelSize: 12
        }
    }
    Timer {
        id: toast
        interval: 900
    }

    Row {
        id: buttons
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 4

        IconButton {
            icon: "\uf0c5"   // nf-fa-copy
            onClicked: {
                toast.restart()
                root.copyRequested()
            }
        }
        IconButton {
            icon: "\uf467"   // nf-oct-x
            onClicked: root.removeRequested()
        }
    }
}
