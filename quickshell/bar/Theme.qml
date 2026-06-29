pragma Singleton
import QtQuick
import Quickshell

// ─────────────────────────────────────────────────────────────────────────────
//  Theme — single source of truth for the whole shell.
//  Retheme everything by editing the tokens below.
//  Usage:  color: Theme.accent   font.pixelSize: Theme.fontTitle
// ─────────────────────────────────────────────────────────────────────────────
Singleton {
    id: theme

    // ── Surfaces ─────────────────────────────────────────────────────────────
    readonly property color background: "#f9af4f"            // amber container base
    readonly property color shadow:     Qt.rgba(0, 0, 0, 0.35)

    // Translucent elevations layered over the background.
    readonly property color elev1:  Qt.rgba(255, 255, 255, 0.25)  // resting cards
    readonly property color elev2:  Qt.rgba(255, 255, 255, 0.40)   // tiles / inputs
    readonly property color elev3:  Qt.rgba(255, 255, 255, 0.55)   // raised controls
    readonly property color hover:  Qt.rgba(0, 0, 0, 0.07)   // hover overlay
    readonly property color track:  Qt.rgba(0, 0, 0, 0.10)   // slider tracks

    readonly property color border:    Qt.rgba(0, 0, 0, 0.10)
    readonly property color separator: Qt.rgba(0, 0, 0, 0.08)

    // ── Text ─────────────────────────────────────────────────────────────────
    readonly property color text:    "#1e1e2e"   // primary
    readonly property color subtext: "#313244"   // secondary
    readonly property color muted:   "#45475a"   // tertiary / values
    readonly property color faint:   "#585b70"   // disabled / hints

    // ── Accent (Dark) ───────────────────────────────────────────────────────
    readonly property color accent:     "#1e1e2e"
    readonly property color accentSoft: Qt.rgba(30/255, 30/255, 46/255, 0.12)
    readonly property color accentLine: Qt.rgba(30/255, 30/255, 46/255, 0.30)
    readonly property color accentText: "#f9af4f"   // text/icons on a filled accent surface

    // ── Status (adjusted for light amber bg) ─────────────────────────────────
    readonly property color good:       "#40a02b"
    readonly property color goodSoft:   Qt.rgba(64/255, 160/255, 43/255, 0.15)
    readonly property color warn:       "#df8e1d"
    readonly property color danger:     "#dd1c1a"
    readonly property color dangerSoft: Qt.rgba(221/255, 28/255, 26/255, 0.15)
    readonly property color warnSoft:   Qt.rgba(223/255, 142/255, 29/255, 0.15)
    
    // ── Action Blue ──────────────────────────────────────────────────────────
    readonly property color actionBlue:       "#006E90"
    readonly property color actionBlueSoft:   Qt.rgba(0, 110/255, 144/255, 0.15)

    // ── Typography ───────────────────────────────────────────────────────────
    readonly property string fontFamily: "JetBrains Mono"

    readonly property int fontClock:   38   // big clock
    readonly property int fontTimer:    50   // pomodoro digits
    readonly property int fontHeading:  15   // panel headers
    readonly property int fontTitle:    14   // tile titles
    readonly property int fontLabel:    13   // labels / list items
    readonly property int fontBody:     12   // secondary copy
    readonly property int fontCaption:  11   // captions / values

    // ── Geometry ─────────────────────────────────────────────────────────────
    readonly property int radiusXs:   8
    readonly property int radiusSm:   10
    readonly property int radiusMd:   12
    readonly property int radiusLg:   18
    readonly property int radiusPill: 14
    readonly property int radiusXl:  22

    readonly property int gap:   8
    readonly property int gapMd: 10
    readonly property int gapLg: 12
    readonly property int pad:   14
    readonly property int padLg: 16

    // ── Motion ───────────────────────────────────────────────────────────────
    readonly property int animFast: 120
    readonly property int anim:     180
    readonly property int animSlow: 230
    readonly property int animSpring: 300
}
