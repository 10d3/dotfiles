import QtQuick

// Reusable Material Symbols icon.
// Usage:  MatIcon { name: "wifi"; size: 18; color: Theme.text }
// The font uses text ligatures — just pass the icon name as "name".
Text {
    id: root

    // Icon name as used by Material Symbols ligature system
    // e.g. "wifi", "bluetooth", "volume_up", "battery_full"
    property string name:   "help"
    property real   size:   18
    property bool   active: true

    text: name
    font.family: "Material Symbols Rounded"
    // Enable OpenType ligatures so the name string renders as the glyph.
    font.features: ({ "liga": 1 })
    font.pixelSize: size
    color: active ? Theme.text : Theme.faint

    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter

    Behavior on color { ColorAnimation { duration: Theme.anim } }
}
