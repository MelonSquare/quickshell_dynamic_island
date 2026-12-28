import QtQuick;

Item {
    id: root;
    property var detail: false;

    implicitWidth: time.implicitWidth;
    implicitHeight: time.font.pointSize;

    Text {
        id: time;
        anchors.centerIn: parent;
        text: detail ? Time.dateTime : Time.time;
        color: "#FFFFFF";
        font.features: { "tnum": 1 }
        font.pointSize: 12;
    }
}

