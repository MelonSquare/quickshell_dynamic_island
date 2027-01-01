pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Every color of the shell. The theme switcher picks a file in themes/.
// Theme files use the names on material-theme.com/docs/reference/color-palette
// A "Shell <role>: #hex" line overrides one role below.
Singleton {
    id: root

    readonly property string defaultName: "catppuccin-mocha"
    property string name: defaultName
    property var loaded: null   // palette from a theme file

    // Safety copy of catppuccin-mocha, used until a theme file loads
    // or when it fails. To change colors, edit the file, not this.
    readonly property var fallback: ({
        base: "#101010", surface: "#1e1e2e", surfaceHover: "#262637",
        surfaceAlt: "#313244", overlay: "#45475a", overlayHover: "#585b70",
        text: "#cdd6f4", textBright: "#ffffff", subtext: "#a6adc8",
        muted: "#9399b2", inactive: "#6c7086", faint: "#585b70",
        accent: "#89b4fa", accentText: "#1e1e2e", brightText: "#000000",
        warning: "#f9e2af", danger: "#f38ba8", success: "#a6e3a1",
        criticalSurface: "#3b2531"
    })

    readonly property var p: loaded ?? fallback

    readonly property real opacity: {
        const v = Settings.values.opacity
        return typeof v === "number" ? Math.max(0, Math.min(1, v)) : 1
    }

    function fade(value: var): color {
        const c = Qt.tint(value, "transparent")    // string or color -> color
        return Qt.alpha(c, c.a * opacity)
    }

    // "over" laid on "under" with the given strength, 0..1
    function mix(under: string, over: string, amount: real): color {
        return Qt.tint(under, Qt.alpha(over, amount))
    }

    // Reads "Name: #hex" lines; other lines are ignored
    function parse(content: string): var {
        const c = {}
        for (const line of content.split("\n")) {
            const m = line.match(/^\s*([^:]+?)\s*:\s*#([0-9a-f]{6})([0-9a-f]{2})?\s*$/i)
            if (m)   // the page writes alpha last, QML reads it first
                c[m[1].toLowerCase()] = "#" + (m[3] ?? "") + m[2]
        }
        return c
    }

    // Turns Material Theme names into the roles used by the shell
    function convert(content: string, label: string): var {
        const c = parse(content)
        const needed = ["background", "second background", "contrast", "active",
                        "highlight", "foreground", "accent color", "white/black color",
                        "yellow color", "red color", "green color"]
        const missing = needed.filter(key => !c[key])
        if (missing.length > 0) {
            console.warn(`theme ${label}: missing ${missing.join(", ")}`)
            return null
        }
        const bg = c["background"]
        const fg = c["foreground"]
        const roles = {
            base: c["contrast"], surface: bg,
            surfaceHover: c["second background"], surfaceAlt: c["active"],
            overlay: c["highlight"], overlayHover: mix(c["highlight"], fg, 0.15),
            text: fg, textBright: c["white/black color"],
            subtext: mix(fg, bg, 0.2), muted: mix(fg, bg, 0.35),
            inactive: mix(fg, bg, 0.5), faint: mix(fg, bg, 0.65),
            accent: c["accent color"], accentText: c["contrast"], brightText: bg,
            warning: c["yellow color"], danger: c["red color"],
            success: c["green color"],
            criticalSurface: mix(bg, c["red color"], 0.18)
        }
        for (const role in roles)
            roles[role] = c["shell " + role.toLowerCase()] ?? roles[role]
        return roles
    }

    function select(theme: string): void {
        name = theme    // applies right away
        saved.setText(JSON.stringify({ theme: theme }) + "\n")
    }

    // The choice is state, not configuration: ~/.local/state/quickshell/...
    FileView {
        id: saved
        path: Quickshell.statePath("theme.json")
        printErrors: false   // missing until a theme is first picked
        onLoaded: {
            try {
                root.name = JSON.parse(text()).theme || root.defaultName
            } catch (error) {
                console.warn("theme.json:", error)
            }
        }
        onSaveFailed: error => console.warn("theme.json:", FileViewError.toString(error))
    }

    FileView {
        path: Quickshell.shellPath("themes/" + root.name + ".theme")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.loaded = root.convert(text(), root.name)
        onLoadFailed: root.loaded = null
    }

    readonly property color base: fade(p.base)                 // pill and tray circles
    readonly property color surface: fade(p.surface)           // cards, rows, fields
    readonly property color surfaceHover: fade(p.surfaceHover)
    readonly property color surfaceAlt: fade(p.surfaceAlt)     // tracks, focused rows
    readonly property color overlay: fade(p.overlay)           // hover, buttons
    readonly property color overlayHover: fade(p.overlayHover)
    readonly property color text: p.text
    readonly property color textBright: p.textBright     // titles, clock
    readonly property color subtext: p.subtext
    readonly property color muted: p.muted
    readonly property color inactive: p.inactive         // unfocused workspace glyphs
    readonly property color faint: p.faint               // DND icon, other months
    readonly property color accent: p.accent
    readonly property color accentText: p.accentText     // on accent or warning fills
    readonly property color brightText: p.brightText     // on textBright fills
    readonly property color warning: p.warning           // armed confirm button
    readonly property color danger: p.danger
    readonly property color success: p.success
    readonly property color criticalSurface: fade(p.criticalSurface)

    // Never faded
    readonly property color baseSolid: p.base
    readonly property color surfaceSolid: p.surface
}
