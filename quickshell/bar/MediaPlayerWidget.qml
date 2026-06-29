import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Item {
    id: root
    implicitHeight: 72
    visible: title !== ""

    property string status: "Stopped"
    property string artist: ""
    property string title:  ""
    property string artUrl: ""

    readonly property bool playing: status === "Playing"

    Timer { id: playerRestartTimer; interval: 3000; onTriggered: playerProc.running = true }
    Process {
        id: playerProc
        command: ["playerctl", "-p", "spotify,%any", "--follow", "metadata",
                  "--format", "{{status}}|{{artist}}|{{title}}|{{mpris:artUrl}}"]
        onExited: {
            root.status = "Stopped"; root.artist = ""; root.title = ""; root.artUrl = "";
            playerRestartTimer.start();
        }
        stdout: SplitParser {
            onRead: function(line) {
                const parts = line.trim().split("|");
                if (parts.length >= 4) {
                    root.status = parts[0];
                    root.artist = parts[1];
                    root.title  = parts.slice(2, parts.length - 1).join("|");
                    root.artUrl = parts[parts.length - 1];
                }
            }
        }
    }

    Component.onCompleted: playerProc.running = true

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: root.playing ? Theme.accentSoft : Theme.elev1
        border.color: root.playing ? Theme.accentLine : Theme.border
        border.width: 1
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        Behavior on border.color { ColorAnimation { duration: Theme.anim } }
        clip: true

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            // Album art / fallback icon
            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: Theme.radiusMd
                color: root.playing ? Theme.accentSoft : Theme.elev2
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                clip: true

                // Album art image
                Image {
                    id: artImage
                    anchors.fill: parent
                    source: root.artUrl
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    visible: root.artUrl !== "" && status === Image.Ready
                    opacity: visible ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.anim } }
                }

                // Fallback icon (shown when no art)
                MatIcon {
                    anchors.centerIn: parent
                    name: root.playing ? "graphic_eq" : "music_note"
                    size: 22
                    color: root.playing ? Theme.accent : Theme.subtext
                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                    opacity: artImage.visible ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: Theme.anim } }
                }
            }

            // Track info
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: root.title
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.DemiBold
                    color: Theme.text
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: root.artist || "Unknown artist"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontBody
                    color: Theme.muted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            // Transport controls
            RowLayout {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter

                Process { id: prevProc; command: ["playerctl", "-p", "spotify,%any", "previous"] }
                Process { id: playProc; command: ["playerctl", "-p", "spotify,%any", "play-pause"] }
                Process { id: nextProc; command: ["playerctl", "-p", "spotify,%any", "next"] }

                IconButton { glyph: "skip_previous"; glyphSize: 20; onActivated: prevProc.running = true }

                Rectangle {
                    Layout.preferredWidth: 38
                    Layout.preferredHeight: 38
                    radius: width / 2
                    color: ppHover.containsMouse ? Theme.accent : Theme.accentSoft
                    Behavior on color { ColorAnimation { duration: Theme.anim } }

                    MatIcon {
                        anchors.centerIn: parent
                        name: root.status === "Playing" ? "pause_circle" : "play_circle"
                        size: 34
                        color: ppHover.containsMouse ? Theme.accentText : Theme.accent
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                    }
                    MouseArea {
                        id: ppHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: playProc.running = true
                    }
                }

                IconButton { glyph: "skip_next"; glyphSize: 20; onActivated: nextProc.running = true }
            }
        }
    }

    component IconButton: Rectangle {
        property string glyph: ""
        property int glyphSize: 20
        signal activated()

        Layout.preferredWidth: 30
        Layout.preferredHeight: 30
        radius: Theme.radiusSm
        color: ibHover.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }

        MatIcon {
            anchors.centerIn: parent
            name: parent.glyph
            size: parent.glyphSize
            color: ibHover.containsMouse ? Theme.text : Theme.subtext
            Behavior on color { ColorAnimation { duration: Theme.anim } }
        }
        MouseArea {
            id: ibHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.activated()
        }
    }
}
