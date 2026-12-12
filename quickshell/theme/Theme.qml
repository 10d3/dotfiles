pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Theme — single source of truth for the whole shell.
// Colors follow the wallpaper: wallust writes
// ~/.cache/wallust/quickshell-palette.json and FileView watches it.
// Typography, geometry and motion are static tokens edited below.
// Usage: color: Theme.accent, font.pixelSize: Theme.fontTitle
Singleton {
    id: theme

    // live palette — wallust rewrites this on every background switch
    property var palette: ({})

    FileView {
        id: paletteFile
        path: Quickshell.env("HOME") + "/.cache/wallust/quickshell-palette.json"
        watchChanges: true
        onFileChanged: paletteReload.restart()
        onTextChanged: theme._readPalette()
    }

    // wallust truncates then writes; wait for the write to finish before parsing.
    Timer {
        id: paletteReload
        interval: 150
        onTriggered: paletteFile.reload()
    }

    function _readPalette() {
        try {
            theme.palette = JSON.parse(paletteFile.text())
        } catch (e) {
            console.warn("Theme: invalid palette JSON:", e)
        }
    }

    // surfaces
    readonly property color background: palette.background || "#1f2227"
    // Frosted look: bar surface at 0.75 alpha so Hyprland's layer blur shows through.
    readonly property color backgroundTranslucent: Qt.rgba(background.r, background.g, background.b, 0.75)
    // Opaque, darkened surface for floating pills (no translucency / blur).
    readonly property color surface: Qt.darker(background, 1.4)

    // text
    readonly property color text:    palette.foreground || "#f1f3c9"   // primary
    readonly property color subtext: Qt.rgba(text.r, text.g, text.b, 0.75)
    readonly property color muted:   Qt.rgba(text.r, text.g, text.b, 0.55)
    readonly property color faint:   Qt.rgba(text.r, text.g, text.b, 0.35)

    // Translucent elevations layered over the background.
    readonly property color elev1:  Qt.rgba(text.r, text.g, text.b, 0.06)  // resting cards
    readonly property color elev2:  Qt.rgba(text.r, text.g, text.b, 0.10)  // tiles / inputs
    readonly property color elev3:  Qt.rgba(text.r, text.g, text.b, 0.15)  // raised controls
    readonly property color hover:  Qt.rgba(text.r, text.g, text.b, 0.08)  // hover overlay
    readonly property color track:  Qt.rgba(text.r, text.g, text.b, 0.13)  // slider tracks

    readonly property color border:    Qt.rgba(text.r, text.g, text.b, 0.12)
    readonly property color separator: Qt.rgba(text.r, text.g, text.b, 0.09)

    // accent
    // A near-grey palette colour (from a black & white wallpaper) leaves highlights
    // indistinguishable, so anything below this chroma falls back to a vivid hue.
    readonly property color accent:     vivid(palette.color3, "#d7de64")
    readonly property color accentSoft: Qt.rgba(accent.r, accent.g, accent.b, 0.14)
    readonly property color accentLine: Qt.rgba(accent.r, accent.g, accent.b, 0.30)

    // Colourfulness of a "#rrggbb" string: 0 (grey) .. 1 (saturated).
    function _chroma(hex) {
        if (typeof hex !== "string" || hex.charAt(0) !== "#" || hex.length < 7)
            return 0;
        const r = parseInt(hex.substr(1, 2), 16);
        const g = parseInt(hex.substr(3, 2), 16);
        const b = parseInt(hex.substr(5, 2), 16);
        return (Math.max(r, g, b) - Math.min(r, g, b)) / 255;
    }
    // Use the palette colour only when it is actually colourful.
    function vivid(hex, fallback) {
        return (hex && _chroma(hex) >= 0.10) ? hex : fallback;
    }

    // Relative luminance (WCAG) — readable text on any filled surface.
    function _luminance(c) {
        const lin = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }
    function textOn(c) {
        return _luminance(c) > 0.179 ? background : text
    }

    readonly property color accentText: textOn(accent)   // text/icons on a filled accent surface

    // status colors (fixed, tuned for dark surfaces)
    readonly property color good:       "#a6e3a1"
    readonly property color goodSoft:   Qt.rgba(166/255, 227/255, 161/255, 0.15)
    readonly property color warn:       "#f9e2af"
    readonly property color danger:     "#f38ba8"
    readonly property color dangerSoft: Qt.rgba(243/255, 139/255, 168/255, 0.15)
    readonly property color warnSoft:   Qt.rgba(249/255, 226/255, 175/255, 0.15)

    // action blue
    readonly property color actionBlue:       vivid(palette.color4, "#89b4fa")
    readonly property color actionBlueSoft:   Qt.rgba(actionBlue.r, actionBlue.g, actionBlue.b, 0.15)
    readonly property color actionBlueText:   textOn(actionBlue)   // text/icons on a filled blue surface

    // typography
    // Inter carries the UI text; mono is reserved for live numbers and clocks.
    readonly property string fontFamily: "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    readonly property int fontSearch:  18   // launcher search input
    readonly property int fontHeading: 15   // panel / section headers
    readonly property int fontTitle:   14   // card and app titles
    readonly property int fontLabel:   13   // tile labels, row titles
    readonly property int fontBar:     12   // bar labels
    readonly property int fontBody:    12   // secondary copy
    readonly property int fontCaption: 11   // subtitles, captions
    readonly property int fontBadge:   10   // shortcut badges

    readonly property int fontClock:   38   // big clock (legacy bar)
    readonly property int fontTimer:   50   // pomodoro digits
    readonly property int fontDisplay: 64   // weather temperature

    // Optical tracking: negative for large text, positive for small caps.
    readonly property real trackingTight:  -0.3
    readonly property real trackingHeader: -0.2
    readonly property real trackingTitle:  -0.1
    readonly property real trackingWide:    0.1
    readonly property real trackingBadge:   0.2

    // font weights
    readonly property int weightRegular:  Font.Normal    // 400 — subtitles / descriptions
    readonly property int weightMedium:   Font.Medium    // 500 — search, titles, bar labels, live stats
    readonly property int weightDemiBold: Font.DemiBold  // 600 — headers, tile labels, badges
    readonly property int weightBold:     Font.Bold      // 700 — reserved for large display figures

    // icon sizes (Phosphor glyphs)
    readonly property int iconLauncher: 20   // launcher / tile action icons
    readonly property int iconTile:     18   // icons inside quick-setting tiles
    readonly property int iconBar:      15   // top-bar status icons

    // Bar labels and the active-window title sit a hair under full opacity.
    readonly property color barText: Qt.rgba(text.r, text.g, text.b, 0.95)

    // Same 75% as subtext, but kept separate so the role is explicit.
    readonly property color badgeText: Qt.rgba(text.r, text.g, text.b, 0.75)

    // Subtitles use 65% text, between `muted` (55%) and `subtext` (75%).
    readonly property color softText: Qt.rgba(text.r, text.g, text.b, 0.65)

    // geometry
    // 4 px grid: every radius, gap and padding below is a multiple of 4.
    readonly property int radiusXs:   4
    readonly property int radiusSm:   8
    readonly property int radiusMd:  12
    readonly property int radiusLg:  16
    readonly property int radiusPill: 12
    readonly property int radiusXl:  24

    readonly property int gap:    8
    readonly property int gapMd: 12
    readonly property int gapLg: 16
    readonly property int pad:   12
    readonly property int padLg: 16

    readonly property int pillHeight: 48

    // motion
    readonly property int animFast: 120
    readonly property int anim:     180
    readonly property int animSlow: 230
    readonly property int animSpring: 300
}
