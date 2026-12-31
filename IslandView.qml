import QtQuick

// One page of the island. Put exactly one item inside it.
Item {
    id: view

    readonly property bool shown: parent !== null && parent.current === view
    property real reservedWidth: implicitWidth
    property real reservedHeight: implicitHeight

    readonly property int duration: 250
    // Far enough to clear the pill, whether the pill or the view is taller
    readonly property real distance: parent ? Math.max(parent.height, height) : height

    implicitWidth: children.length > 0 ? children[0].implicitWidth : 0
    implicitHeight: children.length > 0 ? children[0].implicitHeight : 0
    anchors.centerIn: parent

    opacity: 0
    visible: opacity > 0   // hidden views receive no input
    enabled: shown

    // A transform, not `y`, because anchors control the position
    transform: Translate {
        id: slide
        y: view.distance   // hidden views wait below
    }

    states: State {
        name: "shown"
        when: view.shown
        PropertyChanges {
            view.opacity: 1
            slide.y: 0
        }
    }

    transitions: [
        Transition {
            to: "shown"
            SequentialAnimation {
                PropertyAction { target: view; property: "opacity" }   // appear at once
                ParallelAnimation {
                    NumberAnimation { target: silde; property: "opacity"; duration: 50 }
                    NumberAnimation {
                        target: slide; property: "y"
                        from: view.distance // always enter from below
                        duration: view.duration; easing.type: Easing.OutCubic
                    }
                }
            }
        },
        Transition {
            from: "shown"
            SequentialAnimation {
                ParallelAnimation {
                    NumberAnimation {
                        target: slide; property: "y"
                        to: -view.distance   // leave through the top
                        duration: view.duration; easing.type: Easing.OutCubic
                    }
                    NumberAnimation { target: silde; property: "opacity"; duration: 50 }
                }
                PropertyAction { target: view; property: "opacity" }   // hide
                PropertyAction { target: slide; property: "y" }        // back below
            }
        }
    ]
}
