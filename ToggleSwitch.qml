import QtQuick

// On/off switch. It only reports clicks: `checked` follows the real state.
Rectangle {
    id: toggle

    property bool checked: false
    signal toggled

    implicitWidth: 38
    implicitHeight: 22
    radius: height / 2
    color: checked ? "#89b4fa" : "#45475a"

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: toggle.checked ? toggle.width - width - 3 : 3
        width: toggle.height - 6
        height: width
        radius: width / 2
        color: toggle.checked ? "#1e1e2e" : "#cdd6f4"

        Behavior on x {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
        Behavior on color {
            ColorAnimation { duration: 150 }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.toggled()
    }
}
