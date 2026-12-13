pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Theme — single source of truth for the whole shell.
// Colors follow the wallpaper: wallust writes
// ~/.cache/wallust/quickshell-palette.json and FileView watches it.
// Geometry, typography and motion follow the active shape profile:
// ~/.cache/wallust/quickshell-shape.json (falling back to the 4px strata baseline).
// Usage: color: Theme.accent, font.pixelSize: Theme.fontTitle, radius: Theme.radiusMd
Singleton {
    id: theme

    // live palette — wallust rewrites this on every background switch
    property var palette: ({})

    // live shape — profile-apply.sh writes this on every profile switch
    property var shape: ({})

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

    FileView {
        id: shapeFile
        path: Quickshell.env("HOME") + "/.cache/wallust/quickshell-shape.json"
        watchChanges: true
        onFileChanged: shapeReload.restart()
        onTextChanged: theme._readShape()
    }

    Timer {
        id: shapeReload
        interval: 150
        onTriggered: shapeFile.reload()
    }

    function _readShape() {
        const raw = shapeFile.text();
        if (!raw || raw.trim() === "")
            return;
        try {
            const parsed = JSON.parse(raw);
            if (parsed && typeof parsed === "object")
                theme.shape = parsed;
        } catch (e) {
            console.warn("Theme: invalid shape JSON:", e);
        }
    }

    function _shapeNum(group, key, fallback) {
        const g = theme.shape ? theme.shape[group] : null;
        return (g && typeof g[key] === "number" && !isNaN(g[key])) ? g[key] : fallback;
    }

    function _shapeBool(group, key, fallback) {
        const g = theme.shape ? theme.shape[group] : null;
        return (g && typeof g[key] === "boolean") ? g[key] : fallback;
    }

    // QML surface glass/blur control (true + 0.75 for frosted/mac, false + 1.0 for solid matte)
    readonly property bool qmlBlur:          _shapeBool("qml", "blur", true)
    readonly property real qmlSurfaceAlpha:  _shapeNum("qml", "surfaceAlpha", 0.75)

    // surfaces
    readonly property color background: palette.background || "#1f2227"
    // Frosted when qmlSurfaceAlpha < 1 (strata/mac), solid matte when 1.0 (obsidian/halo).
    readonly property color backgroundTranslucent: Qt.rgba(background.r, background.g, background.b, qmlSurfaceAlpha)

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

    readonly property int fontSearch:     _shapeNum("font", "search", 18)     // launcher search input
    readonly property int fontHeading:    _shapeNum("font", "heading", 15)    // panel / section headers
    readonly property int fontTitle:      _shapeNum("font", "title", 14)      // card and app titles
    readonly property int fontLabel:      _shapeNum("font", "label", 13)      // tile labels, row titles
    readonly property int fontBar:        _shapeNum("font", "bar", 12)        // bar labels
    readonly property int fontBody:       _shapeNum("font", "body", 12)       // secondary copy
    readonly property int fontCaption:    _shapeNum("font", "caption", 11)    // subtitles, captions
    readonly property int fontBadge:      _shapeNum("font", "badge", 10)      // shortcut badges

    readonly property int fontSubtitle:   _shapeNum("font", "subtitle", 16)
    readonly property int fontSection:    _shapeNum("font", "section", 20)
    readonly property int fontMediaTitle: _shapeNum("font", "mediaTitle", 22)
    readonly property int fontGreeting:   _shapeNum("font", "greeting", 24)
    readonly property int fontClockSm:    _shapeNum("font", "clockSm", 32)
    readonly property int fontClock:      _shapeNum("font", "clock", 38)      // big clock (legacy bar)
    readonly property int fontTimer:      _shapeNum("font", "timer", 50)      // pomodoro digits
    readonly property int fontDisplay:    _shapeNum("font", "display", 64)    // weather temperature
    readonly property int fontLockClock:  _shapeNum("font", "lockClock", 440) // depth-cutout lockscreen clock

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

    // icon sizes (Phosphor / Material Symbols glyphs)
    readonly property int iconLauncher:     _shapeNum("icon", "launcher", 20)     // launcher / tile action icons
    readonly property int iconTile:         _shapeNum("icon", "tile", 18)         // icons inside quick-setting tiles
    readonly property int iconBar:          _shapeNum("icon", "bar", 15)          // top-bar status icons
    readonly property int iconMedia:        _shapeNum("icon", "media", 36)        // secondary circular media button
    readonly property int iconMediaPrimary: _shapeNum("icon", "mediaPrimary", 44) // primary circular media button
    readonly property int iconTileBig:      _shapeNum("icon", "tileBig", 46)      // quick-tile hero icon

    // Bar labels and the active-window title sit a hair under full opacity.
    readonly property color barText: Qt.rgba(text.r, text.g, text.b, 0.95)

    // Same 75% as subtext, but kept separate so the role is explicit.
    readonly property color badgeText: Qt.rgba(text.r, text.g, text.b, 0.75)

    // Subtitles use 65% text, between `muted` (55%) and `subtext` (75%).
    readonly property color softText: Qt.rgba(text.r, text.g, text.b, 0.65)

    // geometry (defaults match 4px strata baseline until quickshell-shape.json overrides them)
    readonly property int radiusXs:   _shapeNum("radius", "xs", 4)
    readonly property int radiusSm:   _shapeNum("radius", "sm", 8)
    readonly property int radiusMd:   _shapeNum("radius", "md", 12)
    readonly property int radiusLg:   _shapeNum("radius", "lg", 16)
    readonly property int radiusPill: _shapeNum("radius", "pill", 24)
    readonly property int radiusXl:   _shapeNum("radius", "xl", 24)

    readonly property int gapXxs: _shapeNum("gap", "xxs", 2)
    readonly property int gapXs:  _shapeNum("gap", "xs", 4)
    readonly property int gap:    _shapeNum("gap", "sm", 8)
    readonly property int gapMd:  _shapeNum("gap", "md", 12)
    readonly property int gapLg:  _shapeNum("gap", "lg", 16)
    readonly property int padSm:  _shapeNum("pad", "sm", 8)
    readonly property int pad:    _shapeNum("pad", "md", 12)
    readonly property int padLg:  _shapeNum("pad", "lg", 16)

    // bar, drawers, launcher
    readonly property int pillHeight:         _shapeNum("bar", "height", 48)
    readonly property int barRowHeight:       _shapeNum("bar", "rowHeight", 56)
    readonly property int barMarginBottom:    _shapeNum("bar", "marginBottom", 4)
    readonly property int barMarginX:         _shapeNum("bar", "marginX", 160)
    readonly property int barExclusiveZone:   _shapeNum("bar", "exclusiveZone", 60)
    readonly property int barSlotWidth:       _shapeNum("bar", "slotWidth", 620)
    readonly property int pillWidth:          _shapeNum("bar", "pillWidth", 520)
    readonly property int launcherWidth:      _shapeNum("bar", "launcherWidth", 970)
    readonly property int launcherGridHeight: _shapeNum("bar", "launcherGridHeight", 720)
    readonly property int launcherCellHeight: _shapeNum("bar", "launcherCellHeight", 120)
    readonly property int launcherAppIcon:    _shapeNum("bar", "launcherAppIcon", 80)
    readonly property int drawerMaxHeight:    _shapeNum("bar", "drawerMaxHeight", 940)
    readonly property int statusMaxHeight:    _shapeNum("bar", "statusMaxHeight", 820)
    readonly property int windowHeight:       _shapeNum("bar", "windowHeight", 960)

    // lockscreen
    readonly property int lockCardWidth:         _shapeNum("lock", "cardWidth", 420)
    readonly property int lockCardHeight:        _shapeNum("lock", "cardHeight", 88)
    readonly property int lockCardArt:           _shapeNum("lock", "cardArt", 64)
    readonly property int lockCardTopMargin:     _shapeNum("lock", "cardTopMargin", 48)
    readonly property int lockInputWidth:        _shapeNum("lock", "inputWidth", 260)
    readonly property int lockInputHeight:       _shapeNum("lock", "inputHeight", 48)
    readonly property int lockInputBottomMargin: _shapeNum("lock", "inputBottomMargin", 80)
    readonly property int lockClockTopMargin:    _shapeNum("lock", "clockTopMargin", 180)

    // card heights
    readonly property int quickTileHeight: _shapeNum("card", "quickTileHeight", 80)
    readonly property int deviceRowHeight: _shapeNum("card", "deviceRowHeight", 40)
    readonly property int powerTileHeight: _shapeNum("card", "powerTileHeight", 58)
    readonly property int mediaCardHeight: _shapeNum("card", "mediaCardHeight", 114)
    readonly property int mediaCardArt:    _shapeNum("card", "mediaCardArt", 90)

    // motion
    readonly property int animFast:        _shapeNum("anim", "fast", 120)
    readonly property int anim:            _shapeNum("anim", "normal", 180)
    readonly property int animSlow:        _shapeNum("anim", "slow", 230)
    readonly property int animSpring:      _shapeNum("anim", "spring", 300)
    readonly property int animLockFadeIn:  _shapeNum("anim", "lockFadeIn", 650)
    readonly property int animLockFadeOut: _shapeNum("anim", "lockFadeOut", 550)
}
