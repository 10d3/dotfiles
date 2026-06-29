import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// Volume panel — master volume slider + mute toggle.
Item {
    id: root
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [ Pipewire.defaultAudioSink ] : []
    }

    readonly property PwNode sink:   Pipewire.defaultAudioSink
    readonly property bool   muted:  sink?.audio.muted  ?? false
    readonly property real   volume: sink?.audio.volume ?? 0.0
    readonly property int    pct:    Math.round(volume * 100)

    ColumnLayout {
        id: mainLayout
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.padLg }
        spacing: Theme.gapLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap
            MatIcon { name: "volume_up"; size: 17; color: Theme.accent }
            Text { text: "Volume"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.separator }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg

            Rectangle {
                Layout.preferredWidth: 36; Layout.preferredHeight: 36
                radius: Theme.radiusSm
                color: root.muted ? Theme.dangerSoft : Theme.elev2
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                MatIcon {
                    anchors.centerIn: parent
                    name: root.muted ? "volume_off" : "volume_up"
                    size: 18
                    color: root.muted ? Theme.danger : Theme.text
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (root.sink) root.sink.audio.muted = !root.muted; } }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
                Rectangle {
                    id: track
                    width: parent.width; height: 5
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 2.5
                    color: Theme.track

                    // Fill: maps 0-1.5 → 0-track.width
                    Rectangle {
                        width: Math.max(height, track.width * (root.volume / 1.5)); height: parent.height
                        radius: parent.radius
                        color: root.muted ? Theme.danger : (root.volume > 1.0 ? Theme.warn : Theme.actionBlue)
                        Behavior on width { NumberAnimation { duration: Theme.anim } }
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                    }

                    // 100% marker tick
                    Rectangle {
                        x: (track.width / 1.5) - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2; height: 12; radius: 1
                        color: Qt.rgba(0, 0, 0, 0.20)
                    }

                    // Thumb
                    Rectangle {
                        x: Math.min(track.width - width, track.width * (root.volume / 1.5) - width / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        width: 13; height: 13; radius: 6.5
                        color: Theme.text
                        border.color: Theme.background; border.width: 2
                        Behavior on x { NumberAnimation { duration: Theme.anim } }
                    }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onPressed:         (e) => { if (root.sink) root.sink.audio.volume = Math.max(0, Math.min(1.5, (e.x / track.width) * 1.5)); }
                    onPositionChanged: (e) => { if (pressed && root.sink) root.sink.audio.volume = Math.max(0, Math.min(1.5, (e.x / track.width) * 1.5)); }
                    onWheel:           (e) => { if (root.sink) { const d = e.angleDelta.y > 0 ? 0.03 : -0.03; root.sink.audio.volume = Math.max(0, Math.min(1.5, root.volume + d)); } }
                }
            }

            Text {
                text: root.pct + "%"
                font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel
                color: root.volume > 1.0 ? Theme.warn : Theme.muted
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                Layout.alignment: Qt.AlignVCenter; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight
            }
        }

        // Visual level meter — last 4 bars = overboost zone (101–150%)
        RowLayout {
            Layout.fillWidth: true
            spacing: 3
            Repeater {
                model: 15  // 15 bars = 10% each, full range 0–150%
                Rectangle {
                    Layout.fillWidth: true
                    height: 3 + (index / 14) * 14
                    radius: 2
                    // Bars 0-9 = 0-100%, bars 10-14 = 100-150% (overboost, amber)
                    readonly property bool isOverboost: index >= 10
                    readonly property real barThreshold: (index + 1) / 15  // as fraction of 1.5 range
                    color: (root.volume / 1.5) > (index / 15)
                        ? (root.muted ? Theme.dangerSoft : (isOverboost ? Theme.warn : Theme.actionBlue))
                        : Theme.track
                    Layout.alignment: Qt.AlignBottom
                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                }
            }
        }

        Text {
            visible: !root.sink
            text: "No audio device"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            color: Theme.faint
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
