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
        implicitHeight: Theme.lockCardHeight
        width: Theme.lockCardWidth
        // anchors.right: parent.right
        // anchors.left: parent.right
        anchors.top: parent.top
        // anchors.rightMargin: 48
        anchors.topMargin: Theme.lockCardTopMargin
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.player !== null && root.player.trackTitle !== ""
        radius: Theme.radiusLg
        color: Theme.qmlBlur ? "#73000000" : Theme.background
        border.width: Theme.qmlBlur ? 0 : 1
        border.color: Theme.border

        RowLayout {
            anchors.fill: parent
            anchors.margins: Theme.pad
            spacing: Theme.pad

            ClippingRectangle {
                Layout.preferredWidth: Theme.lockCardArt
                Layout.preferredHeight: Theme.lockCardArt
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
                    font.pixelSize: Theme.fontGreeting
                    color: Theme.muted
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.gap

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.gapMd

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Theme.gapXxs

                        Text {
                            Layout.fillWidth: true
                            text: root.player ? root.player.trackTitle : ""
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSearch
                            font.weight: Theme.weightDemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.player && root.player.trackArtist ? root.player.trackArtist : "Unknown artist"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontTitle
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Theme.gapXs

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
                    implicitHeight: Theme.gapXs
                    radius: height / 2
                    color: Theme.track

                    Rectangle {
                        width: parent.width * (root.player && root.player.length > 0 ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0)
                        height: parent.height
                        radius: height / 2
                        color: Theme.accent
                    }
                }
            }
        }
    }
}
