import QtQuick

Text {
    property bool detail: false

    text: detail ? Time.dateTime : Time.time
    color: "#FFFFFF"
    font.pointSize: 12
    font.features: { "tnum": 1 }
}
