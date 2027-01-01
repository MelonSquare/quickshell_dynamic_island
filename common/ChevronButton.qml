import QtQuick

// Borderless round ">" button
Rectangle {
    id: button

    signal clicked

    implicitWidth: 26
    implicitHeight: 26
    radius: width / 2
    color: area.containsMouse ? Theme.overlay : "transparent"

    Text {
        anchors.centerIn: parent
        text: "\uf105"   // nf-fa-angle_right
        color: Theme.text
        font.family: "Symbols Nerd Font"
        font.pixelSize: 14
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
