import QtQuick

// One page of the island. Put exactly one item inside it.
Item {
    id: view

    readonly property bool shown: parent !== null && parent.current === view
    property real reservedWidth: implicitWidth
    property real reservedHeight: implicitHeight

    implicitWidth: children.length > 0 ? children[0].implicitWidth : 0
    implicitHeight: children.length > 0 ? children[0].implicitHeight : 0
    anchors.centerIn: parent

    opacity: 0
    visible: opacity > 0   // hidden views receive no input
    enabled: shown

    states: State {
        name: "shown"
        when: view.shown
        PropertyChanges { view.opacity: 1 }
    }

    transitions: [
        Transition {
            to: "shown"
            SequentialAnimation {
                PauseAnimation { duration: 100 }   // let the old view fade out first
                NumberAnimation { property: "opacity"; duration: 200 }
            }
        },
        Transition {
            from: "shown"
            NumberAnimation { property: "opacity"; duration: 100 }
        }
    ]
}
