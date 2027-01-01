import QtQuick

// Icon-only button: the first click arms it, the second confirms
Rectangle {
    id: button

    property string icon
    property bool flat: false   // no background (lock screen)
    // Shared parent with an `armedButton` property, so only one is armed
    required property Item group
    readonly property bool armed: group.armedButton === button
    signal confirmed

    readonly property int duration: 150   // length of every cross-fade

    implicitWidth: 80
    implicitHeight: 80
    radius: 16
    // #101010 is IslandPill's background, which is what the board sits on
    color: flat ? "transparent"
         : armed ? Theme.warning : hover.hovered ? Theme.overlay : "transparent"

    Behavior on color {
        ColorAnimation { duration: button.duration }
    }

    // Original icon fades out while the check icon fades in
    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.flat && hover.hovered ? Theme.textBright : Theme.text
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
        color: button.flat ? Theme.warning : Theme.accentText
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
