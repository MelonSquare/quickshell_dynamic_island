import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.common
import qs.modules.clipboard
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.theme
import qs.modules.tray
import qs.modules.wallpaper
import qs.modules.workspaces
import qs.modules.power
import qs.services

Scope {
    id: root

    // Whether the board is open. Lives here so IPC can reach it.
    property bool expanded: false

    // Output showing the clipboard or notification page, "" when closed
    property string clipboardScreen: ""
    property string notificationScreen: ""
    property string launcherScreen: ""
    property string wallpaperScreen: ""
    property string themeScreen: ""
    property string powerScreen: ""
    onExpandedChanged: if (expanded) closePages()

    // +1 = next board, -1 = previous board
    signal boardStep(int step)
    signal showTimer

    // True for a moment after focus moves
    property bool peeking: false

    function focusedScreen(): string {
        return NiriState.workspaces.find(w => w.focused)?.output
            ?? Quickshell.screens[0].name
    }

    function closePages(): void {
        clipboardScreen = ""
        notificationScreen = ""
        launcherScreen = ""
        wallpaperScreen = ""
        themeScreen = ""
        powerScreen = ""
    }

    // Opens on the focused output only, so one surface takes the keyboard
    function toggleClipboard(): void {
        const open = clipboardScreen === ""
        closePages()
        if (open) {
            expanded = false
            clipboardScreen = focusedScreen()
        }
    }

    function toggleNotifications(): void {
        const open = notificationScreen === ""
        closePages()
        if (open) {
            expanded = false
            NotificationState.hidePopup()
            notificationScreen = focusedScreen()
        }
    }

    function toggleLauncher() : void {
        const open = launcherScreen === ""
        closePages()
        if (open) {
            expanded = false
            launcherScreen = focusedScreen()
        }
    }

    function toggleWallpaper(): void {
        const open = wallpaperScreen === ""
        closePages()
        if (open) {
            expanded = false
            wallpaperScreen = focusedScreen()
        }
    }

    function toggleTheme(): void {
        const open = themeScreen === ""
        closePages()
        if (open) {
            expanded = false
            themeScreen = focusedScreen()
        }
    }

    function togglePower(): void {
        const open = powerScreen === ""
        closePages()
        if (open) {
            expanded = false
            powerScreen = focusedScreen()
        }
    }

    Connections {
        target: NiriState
        function onFocusMoved(): void {
            root.peeking = true
            peekTimer.restart()
        }
    }

    Connections {
        target: LockState
        function onLockedChanged(): void {
            if (LockState.locked) { root.expanded = false; root.closePages() }
        }
    }

    Connections {
        target: TrayState
        function onTimerRequested(): void {
            root.expanded = true
            root.showTimer()
        }
    }

    Timer {
        id: peekTimer
        interval: 1000    // how long the indicator stays
        onTriggered: root.peeking = false
    }

    // Outside Variants: a target name must be unique
    IpcHandler {
        target: "island"

        function toggle(): void { root.expanded = !root.expanded }
        function open(): void { root.expanded = true }
        function close(): void { root.expanded = false; root.closePages() }
        function clipboard(): void { root.toggleClipboard() }
        function notifications(): void { root.toggleNotifications() }
        function dnd(): void { NotificationState.toggleDnd() }
        function launcher(): void { root.toggleLauncher() }
        function wallpaper(): void { root.toggleWallpaper() }
        function theme(): void { root.toggleTheme() }
        function power(): void { root.togglePower() }
        function next(): void { if (root.expanded) root.boardStep(1) }
        function previous(): void { if (root.expanded) root.boardStep(-1) }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: island
            required property var modelData
            screen: modelData
            // visible: modelData.name === "DP-1"

            readonly property bool clipboardHere: root.clipboardScreen === modelData.name
            readonly property bool centerHere: root.notificationScreen === modelData.name
            readonly property bool launcherHere: root.launcherScreen === modelData.name
            readonly property bool popupHere: NotificationState.popup !== null
                                           && NotificationState.popupScreen === modelData.name
                                           && !pageHere && !root.expanded
            readonly property bool wallpaperHere: root.wallpaperScreen === modelData.name
            readonly property bool themeHere: root.themeScreen === modelData.name
            readonly property bool powerHere: root.powerScreen === modelData.name
            readonly property bool pageHere: clipboardHere || centerHere || launcherHere || wallpaperHere || themeHere || powerHere
            // Hovering the popup pauses its timeout
            readonly property bool holdingPopup: popupHere && pill.hovered
            onHoldingPopupChanged: NotificationState.hold(holdingPopup)

            onClipboardHereChanged: resizeTimer.restart()
            onCenterHereChanged: resizeTimer.restart()
            onLauncherHereChanged: resizeTimer.restart()
            onWallpaperHereChanged: resizeTimer.restart()
            onThemeHereChanged: resizeTimer.restart()
            onPowerHereChanged: resizeTimer.restart()

            // Typing needs the keyboard. Overlay keeps pages visible over fullscreen.
            WlrLayershell.keyboardFocus:
            clipboardHere || launcherHere || wallpaperHere || themeHere || powerHere
            ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.layer: pageHere ? WlrLayer.Overlay : WlrLayer.Top

            // tray-related things
            readonly property real traySize: exclusiveZone
            readonly property real trayWidth: Math.max(TrayState.left.length,
                                                       TrayState.right.length) * (traySize + 6)
            readonly property bool pointerInside:
                                   pill.hovered || leftTray.hovered || rightTray.hovered
            property bool hoverView: false

            color: "transparent"
            // Fits the largest view and never resizes on hover.
            // The extra width is for the OutBack bounce.
            implicitWidth: Math.ceil(pill.maxWidth + 2 * trayWidth) + 64
            implicitHeight: Math.ceil(pill.maxHeight)
            margins.top: 5
            anchors.top: true

            // Reserve only the closed pill (+13 is IslandPill's vertical padding)
            exclusiveZone: Math.ceil(Math.max(timeView.implicitHeight,
                                              dateView.implicitHeight)) + 13

            onPointerInsideChanged: {
                if (pointerInside)
                    leaveTimer.stop()
                else
                    leaveTimer.restart()
            }
        
            // Everything outside the pill is click-through
            mask: Region {
                item: pill
                Region { item: leftTray }
                Region { item: rightTray }
            }

            BackgroundEffect.blurRegion: Region {
                item: pill
                intersection: Intersection.Intersect
                radius: pill.radius
            }

            IslandPill {
                id: pill
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter

                // Decides what the island shows. Add new conditions here.
                current: island.powerHere ? powerView
                       : island.themeHere ? themeView
                       : island.wallpaperHere ? wallpaperView
                       : island.launcherHere ? launcherView
                       : island.clipboardHere ? clipboardView
                       : island.centerHere ? centerView
                       : root.expanded ? boardView
                       : island.popupHere ? popupView
                       : root.peeking ? workspaceView
                       : hoverView ? dateView
                       : timeView
                   
                onHoveredChanged: if (hovered) island.hoverView = true

                Timer {
                    id: leaveTimer
                    interval: 50
                    onTriggered: {
                        island.hoverView = false
                        if (resizeTimer.running)
                            return
                        if (island.pageHere)
                            root.closePages()
                        else if (!pager.busy)
                            root.expanded = false
                    }
                }

                Timer {
                    id: resizeTimer
                    interval: 400
                }

                // Left click opens the board (not while a popup is up)
                TapHandler {
                    enabled: !root.expanded && !island.pageHere && !island.popupHere
                    onTapped: root.expanded = true
                }
                // Right click closes whatever is open
                TapHandler {
                    enabled: root.expanded || island.pageHere || island.popupHere
                    acceptedButtons: Qt.RightButton
                    onTapped: {
                        if (island.popupHere)
                            NotificationState.hidePopup()
                        root.expanded = false
                        root.closePages()
                    }
                }

                IslandView {
                    id: timeView
                    ClockWidget {}
                }

                IslandView {
                    id: dateView
                    ClockWidget { detail: true }
                }

                IslandView {
                    id: workspaceView
                    implicitHeight: timeView.implicitHeight
                    WorkspaceIndicator {
                        output: island.modelData.name
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                IslandView {
                    id: popupView
                    NotificationBubble { notif: NotificationState.popup }
                }

                IslandView {
                    id: boardView
                    reservedWidth: pager.maxPageWidth
                    reservedHeight: pager.maxPageHeight
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7   // whole pixels keep text sharp
                    anchors.horizontalCenter: parent.horizontalCenter
                    BoardPager {
                        id: pager
                        onImplicitWidthChanged: resizeTimer.restart()
                        onBusyChanged: if (!busy && !island.pointerInside && root.expanded)
                                       leaveTimer.restart()

                        Connections {
                            target: root
                            function onBoardStep(step: int): void { pager.step(step) }
                            function onShowTimer(): void {
                                pager.showTimer()
                                resizeTimer.restart()
                            }
                        }
                    }
                }

                IslandView {
                    id: clipboardView
                    reservedWidth: 483
                    reservedHeight: 460
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7   // whole pixels keep text sharp
                    anchors.horizontalCenter: parent.horizontalCenter

                    // Unloaded once the close fade has finished
                    Loader {
                        active: island.clipboardHere || clipboardView.visible
                        sourceComponent: ClipboardPage {
                            onCloseRequested: root.clipboardScreen = ""
                        }
                        // A shrinking list must not count as the pointer leaving
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }

                IslandView {
                    id: centerView
                    reservedWidth: 483
                    reservedHeight: 400
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7   // whole pixels keep text sharp
                    anchors.horizontalCenter: parent.horizontalCenter

                    Loader {
                        active: island.centerHere || centerView.visible
                        sourceComponent: NotificationPage {}
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }

                IslandView {
                    id: launcherView
                    reservedWidth: 483
                    reservedHeight: 460
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter

                    Loader {
                        active: island.launcherHere || launcherView.visible
                        sourceComponent: AppLauncherPage {
                            onCloseRequested: root.launcherScreen = ""
                        }
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }

                IslandView {
                    id: wallpaperView
                    reservedWidth: 800
                    reservedHeight: 400
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter

                    Loader {
                        active: island.wallpaperHere || wallpaperView.visible
                        sourceComponent: WallpaperSwitcherPage {
                            onCloseRequested: root.wallpaperScreen = ""
                        }
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }

                IslandView {
                    id: themeView
                    reservedWidth: 483
                    reservedHeight: 460
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter

                    Loader {
                        active: island.themeHere || themeView.visible
                        sourceComponent: ThemePage {
                            onCloseRequested: root.themeScreen = ""
                        }
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }

                IslandView {
                    id: powerView
                    reservedWidth: 483
                    reservedHeight: 112   // 80 px buttons + 16 px above and below
                    anchors.centerIn: undefined
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter

                    Loader {
                        active: island.powerHere || powerView.visible
                        sourceComponent: PowerPage {
                            onCloseRequested: root.powerScreen = ""
                        }
                        onImplicitHeightChanged: resizeTimer.restart()
                    }
                }
            }

            TraySide {
                id: leftTray
                pill: pill
                items: TrayState.left
                leftOfPill: true
                size: island.traySize
            }

            TraySide {
                id: rightTray
                pill: pill
                items: TrayState.right
                leftOfPill: false
                size: island.traySize
            }
        }
    }
}
