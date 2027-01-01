import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Shapes
import qs.common
import qs.services

// One tray entry in its own circular island
Rectangle {
    id: button

    required property var entry
    readonly property var item: entry?.item ?? null
    readonly property bool leaving: entry?.leaving ?? false
    readonly property bool isTimer: entry?.statusKey === "status-timer"

    radius: width / 2
    color: Theme.base   // same as IslandPill
    enabled: !leaving

    scale: 0
    Component.onCompleted: {
        if (leaving)
            disappear.start()
        else
            appear.start()
    }
    onLeavingChanged: if (leaving) {
        appear.stop()
        disappear.start()
    }

    NumberAnimation {
        id: appear
        target: button; property: "scale"; to: 1
        duration: 250; easing.type: Easing.OutBack
    }

    // Shrink to a tiny dot, hold it briefly, then vanish
    SequentialAnimation {
        id: disappear

        ParallelAnimation {
            NumberAnimation {
                target: button; property: "scale"; to: 0.2
                duration: 220; easing.type: Easing.InCubic
            }
            NumberAnimation { target: content; property: "opacity"; to: 0; duration: 150 }
        }
        PauseAnimation { duration: 120 }
        NumberAnimation { target: button; property: "scale"; to: 0; duration: 100 }
        ScriptAction { script: TrayState.drop(button.entry) }
    }

    function openMenu(): void {
        console.info(`tray: open menu, hasMenu=${item?.hasMenu}`)
        if (item?.hasMenu)
            menuAnchor.open()
    }

    Item {
        id: content
        anchors.fill: parent

        Text {
            anchors.centerIn: parent
            anchors.alignWhenCentered: false    // allow sub-pixel centering
            anchors.horizontalCenterOffset: 0.6
            visible: text !== ""
            text: button.entry?.glyph ?? ""
            // Red marks a status warning
            color: button.isTimer ? Theme.accent
                 : button.entry?.statusKey ? Theme.danger : Theme.text
            font.family: "Symbols Nerd Font"
            font.pixelSize: Math.round(button.height * 0.55)
        }

        // Apps without a glyph in settings.json keep their own icon
        IconImage {
            anchors.centerIn: parent
            visible: (button.entry?.glyph ?? "") === ""
            implicitSize: Math.round(button.height * 0.6)
            source: button.entry?.image ?? ""
        }

        Shape {
            anchors.fill: parent
            visible: button.isTimer
            preferredRendererType: Shape.CurveRenderer   // smooth edges

            ShapePath {   // track
                strokeColor: Theme.surfaceAlt; strokeWidth: 2; fillColor: "transparent"
                PathAngleArc {
                    centerX: button.width / 2; centerY: button.height / 2
                    radiusX: button.width / 2 - 2; radiusY: radiusX
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {   // time left, starting at 12 o'clock
                strokeColor: CountdownState.paused ? Theme.muted : Theme.accent
                strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: button.width / 2; centerY: button.height / 2
                    radiusX: button.width / 2 - 2; radiusY: radiusX
                    startAngle: -90; sweepAngle: -360 * CountdownState.progress
                }
            }
        }
    }

    QsMenuAnchor {
        id: menuAnchor
        menu: button.item?.menu ?? null
        anchor.item: button
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        onOpened: console.info("tray: menu opened")
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: mouse => {
            if (button.entry?.statusKey === "status-timer") {
                if (mouse.button === Qt.LeftButton)
                    TrayState.timerRequested()
                else if (mouse.button === Qt.RightButton)
                    CountdownState.togglePause()
                return
            }
            if (button.entry?.statusKey === "status-bluetooth") {
                Quickshell.execDetached(["blueman-manager"])
                return
            }
            if (!button.item)
                return
            console.info(`tray: click button=${mouse.button} id="${button.item.id}"`)
            // Left and right open the menu; middle activates the app
            if (mouse.button === Qt.MiddleButton || !button.item.hasMenu)
                button.item.activate()
            else
                button.openMenu()
        }

        onWheel: wheel => {
            const horizontal = wheel.angleDelta.y === 0
            button.item?.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y,
                                horizontal)
        }
    }
}
