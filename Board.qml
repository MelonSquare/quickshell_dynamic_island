import QtQuick

Item {
    property alias title: label.text

    Text {
        id: label
        anchors.centerIn: parent
        color: "#cdd6f4"
        font.pixelSize: 24
    }
}
