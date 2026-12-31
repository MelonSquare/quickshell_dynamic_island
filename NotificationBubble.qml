import Quickshell
import Quickshell.Widgets
import QtQuick

// One notification. Large in the pill, compact on the page.
Rectangle {
    id: bubble

    property var notif: null
    property bool showActions: true
    property bool compact: false

    readonly property int sidePad: compact ? 8 : 4
    readonly property int endPad: compact ? 8 : 12   // top and bottom
    readonly property int iconSize: compact ? 32 : 44

    // "image" (avatar, album art) wins over the application icon
    readonly property string iconSource: notif?.image || resolve(notif?.appIcon ?? "")
    // The "default" action runs on click and gets no button
    readonly property var actions: notif?.actions ?? []
    readonly property var defaultAction: actions.find(a => a.identifier === "default") ?? null
    readonly property var buttonActions: actions.filter(a => a.identifier !== "default")

    // appIcon may be a path, a URL or a theme icon name
    function resolve(icon: string): string {
        if (icon === "")
            return ""
        if (icon.startsWith("/"))
            return "file://" + icon
        if (icon.includes("://"))
            return icon
        return Quickshell.iconPath(icon, true)   // "" if the theme lacks it
    }

    implicitWidth: 360
    // Compact rows share one height, so the list can fit whole rows
    implicitHeight: compact ? 68 : column.implicitHeight + endPad * 2
    radius: 12
    color: compact ? "#1e1e2e" : "transparent"
    border.width: compact && notif?.urgency === 2 ? 1 : 0   // 2 = critical
    border.color: "#f38ba8"

    MouseArea {
        anchors.fill: parent
        enabled: bubble.defaultAction !== null
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: bubble.defaultAction.invoke()
    }

    Column {
        id: column
        anchors {
            left: parent.left; right: parent.right; top: parent.top
            leftMargin: bubble.sidePad; rightMargin: bubble.sidePad
            // Centred by hand, rounded to a whole pixel
            topMargin: bubble.compact ? Math.floor((bubble.height - column.implicitHeight) / 2)
                                      : bubble.endPad
        }
        spacing: 14   // between the text block and the buttons

        // An Item, not a Row: Row forbids anchors.right on its children
        Item {
            width: parent.width
            implicitHeight: Math.max(texts.implicitHeight,
                                     icon.visible ? icon.height : 0, close.height)

            ClippingRectangle {
                id: icon
                anchors { left: parent.left; top: parent.top; topMargin: 4 }
                width: bubble.iconSize
                height: bubble.iconSize
                radius: 8
                color: "transparent"
                visible: bubble.iconSource !== "" && picture.status !== Image.Error

                Image {
                    id: picture
                    anchors.fill: parent
                    source: bubble.iconSource
                    sourceSize: Qt.size(88, 88)
                    mipmap: true   // smoother when scaled down
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                id: texts
                anchors {
                    left: icon.visible ? icon.right : parent.left
                    leftMargin: icon.visible ? (bubble.compact ? 10 : 13) : 0
                    right: close.left; rightMargin: 8
                    top: parent.top
                }
                spacing: 2

                // PlainText everywhere: notification content is untrusted
                Text {
                    width: parent.width
                    text: bubble.notif?.appName ?? ""
                    visible: text !== ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: "#a6adc8"
                    font.pixelSize: bubble.compact ? 10 : 11
                }
                Text {
                    width: parent.width
                    text: bubble.notif?.summary ?? ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: "#cdd6f4"
                    font.pixelSize: bubble.compact ? 12 : 14
                    font.bold: true
                }
                Text {
                    width: parent.width
                    text: bubble.notif?.body ?? ""
                    visible: text !== ""
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: bubble.compact ? 1 : 3
                    elide: Text.ElideRight
                    color: "#cdd6f4"
                    font.pixelSize: bubble.compact ? 11 : 12
                }
            }

            IconButton {
                id: close
                anchors { right: parent.right; top: parent.top }
                implicitWidth: bubble.compact ? 22 : 26
                implicitHeight: implicitWidth
                radius: width / 2
                icon: "\uf00d"   // nf-fa-xmark
                onClicked: bubble.notif?.dismiss()
            }
        }

        // Buttons share the whole width equally
        Row {
            id: actionRow
            width: parent.width
            spacing: 8
            visible: bubble.showActions && bubble.buttonActions.length > 0

            Repeater {
                model: bubble.showActions ? bubble.buttonActions : []

                Rectangle {
                    id: actionButton
                    required property var modelData

                    width: (actionRow.width - actionRow.spacing * (bubble.buttonActions.length - 1))
                         / bubble.buttonActions.length
                    height: 30
                    radius: 10
                    color: area.containsMouse ? "#585b70" : "#45475a"

                    Text {
                        id: caption
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, parent.width - 16)
                        text: actionButton.modelData.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: "#cdd6f4"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: actionButton.modelData.invoke()
                    }
                }
            }
        }
    }
}
