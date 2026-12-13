import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "../theme"
import "../pages"

Item {
    id: root
    readonly property var player: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++)
            if (players[i].isPlaying)
                return players[i];
        return players.length > 0 ? players[0] : null;
    }

    Rectangle {
        implicitHeight: 88
        width: 420
        // anchors.right: parent.right
        // anchors.left: parent.right
        anchors.top: parent.top
        // anchors.rightMargin: 48
        anchors.topMargin: 48
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.player !== null && root.player.trackTitle !== ""
        radius: Theme.radiusLg
        color: "#73000000"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            ClippingRectangle {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                Layout.alignment: Qt.AlignVCenter
                radius: Theme.radiusMd
                color: Theme.elev2

                Image {
                    id: art
                    anchors.fill: parent
                    source: root.player ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: !art.visible
                    text: "music_note"
                    font.family: "Material Symbols Rounded"
                    font.features: ({
                            "liga": 1
                        })
                    font.pixelSize: 24
                    color: Theme.muted
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: root.player ? root.player.trackTitle : ""
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                            font.weight: Theme.weightDemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.player && root.player.trackArtist ? root.player.trackArtist : "Unknown artist"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 4

                        MediaButton {
                            icon: "\ue5a4"
                            enabled: root.player ? root.player.canGoPrevious : false
                            onActivated: {
                                if (root.player)
                                    root.player.previous();
                            }
                        }

                        MediaButton {
                            icon: root.player && root.player.isPlaying ? "\ue39e" : "\ue3d0"
                            primary: true
                            enabled: root.player ? root.player.canTogglePlaying : false
                            onActivated: {
                                if (root.player)
                                    root.player.togglePlaying();
                            }
                            color: "#fff"
                        }

                        MediaButton {
                            icon: "\ue5a6"
                            enabled: root.player ? root.player.canGoNext : false
                            onActivated: {
                                if (root.player)
                                    root.player.next();
                            }
                        }
                    }
                }

                Rectangle {
                    id: progressTrack
                    Layout.fillWidth: true
                    implicitHeight: 4
                    radius: 2
                    color: Theme.track

                    Rectangle {
                        width: parent.width * (root.player && root.player.length > 0 ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0)
                        height: parent.height
                        radius: 2
                        color: Theme.accent
                    }
                }
            }
        }
    }
}
