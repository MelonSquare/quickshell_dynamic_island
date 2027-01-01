import QtQuick
import qs.common
import qs.island
import qs.services

Board {
    id: page
    topPadding: 10
    implicitWidth: 280

    // Keeps the island open while a wheel is still spinning
    readonly property bool busy: hours.moving || minutes.moving || seconds.moving
    // BoardPager stops page swiping while this is true
    readonly property bool lockSwipe: wheelHover.hovered

    function format(total: int): string {
        return [Math.floor(total / 3600), Math.floor(total / 60) % 60, total % 60]
            .map(n => String(n).padStart(2, "0")).join(" : ")
    }

    component Colon: Text {
        height: hours.height
        verticalAlignment: Text.AlignVCenter
        text: ":"
        color: Theme.textBright
        font.pixelSize: 22
    }

    component Action: Rectangle {
        id: action
        property alias label: caption.text
        signal clicked

        width: 80
        height: 32
        radius: 10
        color: area.containsMouse ? Theme.overlay : Theme.surface

        Text {
            id: caption
            anchors.centerIn: parent
            color: Theme.text
            font.pixelSize: 13
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.clicked()
        }
    }

    Column {
        width: page.implicitWidth
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        // Wheels and countdown share one slot, so the height never jumps
        Item {
            width: parent.width
            implicitHeight: hours.implicitHeight

            Row {
                anchors.centerIn: parent
                spacing: 8
                visible: !CountdownState.active

                HoverHandler { id: wheelHover }

                WheelPicker { id: hours; count: 24 }
                Colon {}
                WheelPicker { id: minutes; count: 60; value: 5 }
                Colon {}
                WheelPicker { id: seconds; count: 60 }
            }

            Text {
                anchors.centerIn: parent
                visible: CountdownState.active
                text: page.format(CountdownState.remaining)
                color: Theme.textBright
                font.pixelSize: 40
                font.features: { "tnum": 1 }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20

            Action {
                visible: !CountdownState.active
                label: "Reset"
                onClicked: hours.value = minutes.value = seconds.value = 0
            }
            Action {
                visible: CountdownState.active
                label: "Cancel"
                onClicked: CountdownState.cancel()
            }
            Action {
                label: !CountdownState.active ? "Start"
                     : CountdownState.paused ? "Resume" : "Pause"
                onClicked: CountdownState.active
                    ? CountdownState.togglePause()
                    : CountdownState.start(hours.value * 3600 + minutes.value * 60 + seconds.value)
            }
        }
    }
}
