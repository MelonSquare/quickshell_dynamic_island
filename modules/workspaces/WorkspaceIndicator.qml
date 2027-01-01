import Quickshell
import QtQuick
import qs.common
import qs.services

// App glyphs of one output, grouped by workspace
Row {
    id: indicator

    property string output
    property int iconSize: 18
    property int groupGap: 6   // added to spacing between workspaces

    spacing: 6
    height: iconSize

    // Workspace order, then column, then tile; floating windows go last
    readonly property var items: {
        const ordered = NiriState.workspaces
            .filter(ws => ws.output === output)
            .sort((a, b) => a.index - b.index)
        const result = []
        for (const ws of ordered) {
            NiriState.windows
                .filter(w => w.workspaceId === ws.id)
                .sort((a, b) => (a.floating - b.floating) || (a.column - b.column)
                             || (a.tile - b.tile) || (a.id - b.id))
                .forEach((w, i) => result.push(
                    Object.assign({ gap: i === 0 && result.length > 0 }, w)))
        }
        return result
    }

    readonly property var byId: {
        const map = {}
        for (const item of items) map[item.id] = item
        return map
    }

    Repeater {
        // Keeps existing delegates, so focus changes can animate
        model: ScriptModel { values: indicator.items.map(item => item.id) }

        delegate: Item {
            id: entry

            required property var modelData
            readonly property var win: indicator.byId[modelData] ?? null
            readonly property bool focused: win?.focused ?? false

            width: indicator.iconSize + (win?.gap ? indicator.groupGap : 0)
            height: indicator.iconSize

            Text {
                anchors.right: parent.right
                width: indicator.iconSize
                height: indicator.iconSize
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                text: AppGlyphs.glyph(entry.win?.appId ?? "")
                font.family: "Symbols Nerd Font"
                font.pixelSize: indicator.iconSize - 2
                color: entry.focused ? Theme.textBright : Theme.inactive
                Behavior on color { ColorAnimation { duration: 150 } }
            }
        }
    }

    // Shown when this output has no windows
    Text {
        visible: indicator.items.length === 0
        width: indicator.iconSize
        height: indicator.iconSize
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        text: "\ueae4"   // nf-cod-empty_window
        font.family: "Symbols Nerd Font"
        font.pixelSize: indicator.iconSize - 2
        color: Theme.inactive
    }
}
