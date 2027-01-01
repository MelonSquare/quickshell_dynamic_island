import Quickshell
import QtQuick
import qs.common

Rectangle {
    id: root

    required property string appName
    property string detail
    property string icon          // theme icon name or absolute path
    property bool isFocused: false

    signal launchRequested

    readonly property string iconSource: icon === "" ? ""
                                       : icon.startsWith("/") ? "file://" + icon
                                       : Quickshell.iconPath(icon, true)

    implicitHeight: 52
    radius: 10
    color: isFocused ? Theme.surfaceAlt : area.containsMouse ? Theme.surfaceHover : Theme.surface
    Behavior on color { ColorAnimation { duration: 100 } }

    // Left-aligned, so icons and names line up from row to row
    Row {
        anchors {
            left: parent.left; leftMargin: 10
            right: parent.right; rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 10

        Rectangle {
            id: tile
            width: 36
            height: 36
            radius: 8
            color: root.isFocused ? Theme.overlay : Theme.surfaceAlt

            Image {
                id: picture
                anchors.centerIn: parent
                width: 28
                height: 28
                source: root.iconSource
                sourceSize: Qt.size(56, 56)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }

            // Shown when the app has no usable icon
            Text {
                anchors.centerIn: parent
                visible: root.iconSource === "" || picture.status === Image.Error
                text: "\uf2d0"   // nf-fa-window_maximize
                color: Theme.accent
                font.family: "Symbols Nerd Font"
                font.pixelSize: 18
            }
        }

        Column {
            width: parent.width - tile.width - parent.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: root.appName
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.pixelSize: 13
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: root.detail
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.subtext
                font.pixelSize: 11
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.launchRequested()
    }
}
