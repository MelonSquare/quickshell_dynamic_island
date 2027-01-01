import QtQuick
import qs.common

Rectangle {
    id: card

    required property string icon
    required property string content
    required property string host

    property bool checkable: true
    property bool checked: false
    property var run: undefined   // function for the > button, unused for now
    signal toggled
    signal detailsRequested

    implicitHeight: info.implicitHeight + 20
    radius: 14
    color: Theme.surface

    Column {
        id: info
        anchors {
            left: parent.left; right: controls.left; top: parent.top
            leftMargin: 14; rightMargin: 8; topMargin: 10
        }
        spacing: 2

        Text {
            text: card.icon
            color: Theme.accent
            font.family: "Symbols Nerd Font"
            font.pixelSize: 20
        }
        Text {
            text: card.content
            color: Theme.text
            font.pixelSize: 13
        }
        Text {
            width: parent.width
            text: card.host
            textFormat: Text.PlainText   // SSIDs and device names are untrusted
            elide: Text.ElideRight
            color: Theme.subtext
            font.pixelSize: 11
        }
    }

    Column {
        id: controls
        anchors {
            right: parent.right; rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 10

        // Turns the radio on and off
        ToggleSwitch {
            anchors.horizontalCenter: parent.horizontalCenter
            opacity: card.checkable ? 1 : 0   // keeps the layout stable
            enabled: card.checkable
            checked: card.checked
            onToggled: card.toggled()
        }

        ChevronButton {
            // Lines up with the > on the sliders below
            anchors { right: parent.right; rightMargin: -2 }
            onClicked: card.detailsRequested()
        }
    }
}
