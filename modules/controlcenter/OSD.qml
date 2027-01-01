import QtQuick
import qs.common

// Titled slider: the filled bar carries the icon at its left end
Rectangle {
    id: osd

    required property string content
    required property string icon

    property real value: 0        // 0..1
    property var run: undefined   // function for the > button, unused for now
    readonly property alias dragging: area.pressed
    signal moved(real value)
    signal detailsRequested

    implicitHeight: 70
    radius: 14
    color: Theme.surface

    Text {
        anchors { top: parent.top; left: parent.left; topMargin: 9; leftMargin: 14 }
        text: osd.content
        color: Theme.text
        font.pixelSize: 13
    }

    ChevronButton {
        anchors { top: parent.top; right: parent.right; topMargin: 4; rightMargin: 8 }
        onClicked: osd.detailsRequested()
    }

    Rectangle {
        id: track
        anchors {
            left: parent.left; right: parent.right; bottom: parent.bottom
            margins: 10
        }
        height: 26
        radius: height / 2
        color: Theme.surfaceAlt

        Rectangle {
            height: parent.height
            radius: parent.radius
            // Never narrower than a circle, so the icon stays on the fill
            width: height + (track.width - height) * Math.max(0, Math.min(1, osd.value))
            color: Theme.text
        }

        Text {
            width: track.height
            height: track.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: osd.icon
            color: Theme.surfaceSolid
            font.family: "Symbols Nerd Font"
            font.pixelSize: 14
        }

        MouseArea {
            id: area
            anchors.fill: parent
            preventStealing: true   // otherwise PathView turns the drag into a page swipe
            cursorShape: Qt.PointingHandCursor

            function seek(x: real): void {
                const ratio = (x - height / 2) / (width - height)
                osd.moved(Math.max(0, Math.min(1, ratio)))
            }

            onPressed: mouse => seek(mouse.x)
            onPositionChanged: mouse => seek(mouse.x)
        }
    }
}
