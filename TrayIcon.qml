import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

// One tray item in its own circular island
Rectangle {
    id: button

    required property SystemTrayItem item

    radius: width / 2
    color: "#101010"   // same as IslandPill

    // Grow in when the item appears
    scale: 0
    Component.onCompleted: scale = 1
    Behavior on scale {
        NumberAnimation { duration: 250; easing.type: Easing.OutBack }
    }

    function openMenu(): void {
        if (button.item?.hasMenu)
            menuAnchor.open()
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: Math.round(button.height * 0.55)
        source: button.item?.icon ?? ""
    }

    QsMenuAnchor {
        id: menuAnchor
        menu: button.item?.menu ?? null
        anchor.item: button
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: mouse => {
            if (!button.item)
                return
            if (mouse.button === Qt.RightButton)
                button.openMenu()
            else if (mouse.button === Qt.MiddleButton)
                button.item.secondaryActivate()
            else if (button.item.onlyMenu)
                button.openMenu()
            else
                button.item.activate()
        }

        onWheel: wheel => {
            const horizontal = wheel.angleDelta.y === 0
            button.item?.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y,
                                horizontal)
        }
    }
}
