import QtQuick

// Icon-only button: the first click arms it, the second confirms
Rectangle {
    id: button

    property string icon
    // Shared parent with an `armedButton` property, so only one is armed
    required property Item group
    readonly property bool armed: group.armedButton === button
    signal confirmed

    readonly property int duration: 150   // length of every cross-fade

    implicitWidth: 100
    implicitHeight: 100
    radius: 16
    // #101010 is IslandPill's background, which is what the board sits on
    color: armed ? "#f9e2af" : hover.hovered ? "#45475a" : "#101010"

    Behavior on color {
        ColorAnimation { duration: button.duration }
    }

    // Original icon fades out while the check icon fades in
    Text {
        anchors.centerIn: parent
        text: button.icon
        color: "#cdd6f4"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 36
        opacity: button.armed ? 0 : 1

        Behavior on opacity {
            NumberAnimation { duration: button.duration }
        }
    }
    Text {
        anchors.centerIn: parent
        text: "\uf00c"   // nf-fa-check
        color: "#1e1e2e"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 36
        opacity: button.armed ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: button.duration }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor

        // Disarm as soon as the cursor leaves this button
        onHoveredChanged: {
            if (!hovered && button.armed)
                button.group.armedButton = null
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (button.armed) {
                button.group.armedButton = null
                button.confirmed()
            } else {
                button.group.armedButton = button
            }
        }
    }
}
