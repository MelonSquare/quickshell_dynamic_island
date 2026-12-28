import QtQuick
import QtQml.Models

// Horizontal pages, swapped by dragging with the left button
Item {
    implicitWidth: 515
    implicitHeight: 307

    ListView {
        id: pages
        anchors.fill: parent
        clip: true

        orientation: ListView.Horizontal
        snapMode: ListView.SnapOneItem                     // one page per drag
        highlightRangeMode: ListView.StrictlyEnforceRange  // keeps currentIndex in sync
        highlightMoveDuration: 250
        boundsBehavior: Flickable.StopAtBounds

        model: ObjectModel {
            Board {
                width: pages.width
                height: pages.height
                title: "Hello, World!"
            }
            Board {
                width: pages.width
                height: pages.height
                title: "Hello, World! (2)"
            }
        }
    }

    // Page indicator
    Row {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 6
        spacing: 8

        Repeater {
            model: pages.count

            Rectangle {
                required property int index
                width: 8
                height: 8
                radius: 4
                color: "#cdd6f4"
                opacity: index === pages.currentIndex ? 1 : 0.3
            }
        }
    }
}
