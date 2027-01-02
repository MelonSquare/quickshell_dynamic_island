import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import qs.common

// Media controls over MPRIS. Hidden while no player exists.
ClippingRectangle {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer playing: players.find(p => p.isPlaying) ?? null
    property MprisPlayer lastPlayer: null
    // The playing one, else the last one that played, else the first
    readonly property MprisPlayer player: playing
        ?? (players.includes(lastPlayer) ? lastPlayer : players[0]) ?? null
    onPlayingChanged: if (playing) lastPlayer = playing

    readonly property string art: player?.trackArtUrl ?? ""
    readonly property bool hasLength: (player?.lengthSupported ?? false) && player.length > 0
    readonly property bool hasPosition: player?.positionSupported ?? false
    readonly property bool seekable: hasLength && hasPosition && player.canSeek

    // True while the progress bar is held, so the island must not close
    readonly property alias dragging: seek.pressed
    property real dragRatio: 0
    readonly property real ratio: dragging ? dragRatio
        : hasLength && hasPosition ? Math.max(0, Math.min(1, player.position / player.length))
        : 0

    function time(seconds: real): string {
        const t = Math.max(0, Math.floor(seconds))
        const h = Math.floor(t / 3600)
        const m = Math.floor(t / 60) % 60
        const s = String(t % 60).padStart(2, "0")
        return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${s}` : `${m}:${s}`
    }

    // At most `max` characters; Array.from keeps emoji whole
    function clip(value: string, max: int): string {
        const chars = Array.from(value)
        return chars.length > max ? chars.slice(0, max).join("") + "..." : value
    }

    visible: player !== null
    implicitHeight: content.implicitHeight + 2 * padding
    readonly property int padding: 14
    radius: 14
    color: Theme.surface

    // MPRIS position doesn't update by itself
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.visible && (root.player?.isPlaying ?? false)
        onTriggered: root.player.positionChanged()
    }
    // Covers a paused player when the board is opened
    onVisibleChanged: if (visible) player?.positionChanged()

    // Blurred cover behind everything, tinted so the text stays readable
    Item {
        anchors.fill: parent
        visible: backdrop.status === Image.Ready
        opacity: Theme.opacity
        layer.enabled: true   // fade the picture and tint as one

        Image {
            id: backdrop
            anchors { fill: parent; margins: -32 }   // keeps soft blur edges outside
            source: root.art
            sourceSize: Qt.size(128, 128)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false   // only drawn through the effect
        }
        MultiEffect {
            anchors.fill: backdrop
            source: backdrop
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 0.5
            blurMax: 32
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Theme.surfaceSolid, 0.65)
        }
    }

    Column {
        id: content
        anchors {
            left: parent.left; right: parent.right; top: parent.top
            margins: root.padding
        }
        spacing: 8

        // Cover, title, artist
        Row {
            width: parent.width
            spacing: 12

            ClippingRectangle {
                id: cover
                width: 40
                height: 40
                radius: 8
                color: Theme.surfaceAlt

                Text {
                    anchors.centerIn: parent
                    visible: picture.status !== Image.Ready
                    text: "\uf001"   // nf-fa-music
                    color: Theme.accent
                    font.family: "Symbols Nerd Font"
                    font.pixelSize: 18
                }
                Image {
                    id: picture
                    anchors.fill: parent
                    source: root.art
                    sourceSize: Qt.size(80, 80)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                width: parent.width - cover.width - parent.spacing
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Text {
                    width: parent.width
                    text: root.clip(root.player?.trackTitle || "Unknown title", 30)
                    textFormat: Text.PlainText   // player metadata is untrusted
                    elide: Text.ElideRight
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: root.clip(root.player?.trackArtist || root.player?.identity || "", 30)
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.subtext
                    font.pixelSize: 11
                }
            }
        }

        // Position, progress bar, duration
        Item {
            width: parent.width
            implicitHeight: 16
            transform: Translate { y: 7 }   // move the whole row down

            Text {
                id: current
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: !root.hasPosition ? "--:--"
                    : root.time(root.dragging ? root.dragRatio * root.player.length
                                              : root.player.position)
                color: Theme.subtext
                font.pixelSize: 12
                font.features: { "tnum": 1 }
            }
            Text {
                id: total
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: root.hasLength ? root.time(root.player.length) : "--:--"
                color: Theme.subtext
                font.pixelSize: 12
                font.features: { "tnum": 1 }
            }

            Item {
                anchors {
                    left: current.right; right: total.left
                    leftMargin: 10; rightMargin: 10
                    top: parent.top; bottom: parent.bottom
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Theme.surfaceAlt

                    Rectangle {
                        width: parent.width * root.ratio
                        height: parent.height
                        radius: parent.radius
                        color: Theme.text
                    }
                }

                // Taller than the bar, so it is easy to hit
                MouseArea {
                    id: seek
                    anchors.fill: parent
                    enabled: root.seekable
                    preventStealing: true   // otherwise PathView swipes the page
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function pick(x: real): void {
                        root.dragRatio = Math.max(0, Math.min(1, x / width))
                    }

                    onPressed: mouse => pick(mouse.x)
                    onPositionChanged: mouse => pick(mouse.x)
                    // Seek once, on release, instead of flooding the player
                    onReleased: {
                        if (root.seekable)
                            root.player.position = root.dragRatio * root.player.length
                    }
                }
            }
        }

        // Previous, play/pause, next
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 56
            transform: Translate { y: 3 }   // move the whole row down

            IconButton {
                implicitWidth: 36
                implicitHeight: 36
                radius: width / 2
                iconSize: 20
                icon: "\uf049"   // nf-fa-backward_fast
                enabled: root.player?.canGoPrevious ?? false
                opacity: enabled ? 1 : 0.35
                onClicked: root.player.previous()
            }
            IconButton {
                implicitWidth: 36
                implicitHeight: 36
                radius: width / 2
                iconSize: 20
                // nf-fa-pause / nf-fa-play
                icon: root.player?.isPlaying ? "\uf04c" : "\uf04b"
                enabled: root.player?.canTogglePlaying ?? false
                opacity: enabled ? 1 : 0.35
                onClicked: root.player.togglePlaying()
            }
            IconButton {
                implicitWidth: 36
                implicitHeight: 36
                radius: width / 2
                iconSize: 20
                icon: "\uf050"   // nf-fa-forward_fast
                enabled: root.player?.canGoNext ?? false
                opacity: enabled ? 1 : 0.35
                onClicked: root.player.next()
            }
        }
    }
}
