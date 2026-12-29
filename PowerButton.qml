import QtQuick

// Icon-only button
Rectangle {
    id: button

    property alias icon: glyph.text
    signal clicked

    implicitWidth: 100
    implicitHeight: 100
    radius: 16
    // #101010 is IslandPill's background, which is what the board sits on
    color: hover.hovered && enabled ? "#45475a" : "#101010"

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    Text {
        id: glyph
        anchors.centerIn: parent
        color: "#cdd6f4"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 36
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    MouseArea {
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
