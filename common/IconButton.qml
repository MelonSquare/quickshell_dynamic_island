import QtQuick

// Small icon button. With `confirm`, the first click arms it, the second runs.
Rectangle {
    id: button

    property string icon
    property color iconColor: Theme.text
    property int iconSize: 14
    property bool confirm: false
    property bool armed: false
    signal clicked

    implicitWidth: 30
    implicitHeight: 30
    radius: 8
    color: armed ? Theme.warning : area.containsMouse ? Theme.overlay : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.iconColor
        font.family: "Symbols Nerd Font"
        font.pixelSize: button.iconSize
        opacity: button.armed ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Text {
        anchors.centerIn: parent
        text: "\uf00c"   // nf-fa-check
        color: Theme.accentText
        font.family: "Symbols Nerd Font"
        font.pixelSize: button.iconSize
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
