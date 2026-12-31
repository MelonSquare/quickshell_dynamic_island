import QtQuick

// Small icon button. With `confirm`, the first click arms it, the second runs.
Rectangle {
    id: button

    property string icon
    property color iconColor: "#cdd6f4"
    property bool confirm: false
    property bool armed: false
    signal clicked

    implicitWidth: 30
    implicitHeight: 30
    radius: 8
    color: armed ? "#f9e2af" : area.containsMouse ? "#45475a" : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.iconColor
        font.family: "Symbols Nerd Font"
        font.pixelSize: 14
        opacity: button.armed ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Text {
        anchors.centerIn: parent
        text: "\uf00c"   // nf-fa-check
        color: "#1e1e2e"
        font.family: "Symbols Nerd Font"
        font.pixelSize: 14
        opacity: button.armed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (!containsMouse) button.armed = false
        onClicked: {
            if (button.confirm && !button.armed) {
                button.armed = true
            } else {
                button.armed = false
                button.clicked()
            }
        }
    }
}
