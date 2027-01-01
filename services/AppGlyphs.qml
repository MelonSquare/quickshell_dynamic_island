pragma Singleton

import Quickshell
import QtQuick
import qs.common

// App ID -> Nerd Font glyph, set in settings.json ("appIcons")
Singleton {
    id: root

    readonly property var table: {
        const map = {}
        for (const [key, value] of Object.entries(Settings.values.appIcons ?? {}))
            map[key.toLowerCase()] = value
        return map
    }

    // App IDs are matched without regard to case
    function glyph(appId: string): string {
        return table[appId.toLowerCase()] ?? table["default"] ?? "\uf2d0"
    }
}
