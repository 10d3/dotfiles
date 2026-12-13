import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import "../services"
import "../theme"

ColumnLayout {
    id: root
    spacing: Theme.gapMd

    // clock + current media player

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property int hour: clock.date.getHours()

    readonly property string greeting: hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good Evening"

    readonly property var player: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++)
            if (players[i].isPlaying)
                return players[i];
        return players.length > 0 ? players[0] : null;
    }

    // MPRIS position only updates on demand.
    Timer {
        running: root.player !== null && root.player.isPlaying
        interval: 500
        repeat: true
        onTriggered: {
            if (root.player)
                root.player.positionChanged();
        }
    }

    // wifi via iwd

    readonly property var wifiList: Wifi.networks

    function wifiGlyph(s) {
        return s > 0.75 ? "network_wifi" : s > 0.5 ? "network_wifi_3_bar" : s > 0.25 ? "network_wifi_2_bar" : "network_wifi_1_bar";
    }

    // bluetooth via Quickshell.Bluetooth

    readonly property var btAdapter: Bluetooth.defaultAdapter

    readonly property var btConnected: Bluetooth.devices.values.filter(d => d.connected)

    readonly property var btList: {
        if (!btAdapter || !btAdapter.enabled)
            return [];
        return Bluetooth.devices.values.filter(d => d.name !== "").sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired));
    }

    readonly property string btSubtitle: {
        if (!btAdapter)
            return "Unavailable";
        if (!btAdapter.enabled)
            return "Off";
        if (btConnected.length === 0)
            return "On";
        return btConnected[0].name + (btConnected.length > 1 ? " +" + (btConnected.length - 1) : "");
    }

    function btGlyph(icon) {
        const i = (icon || "").toLowerCase();
        if (i.includes("headset") || i.includes("headphone"))
            return "headphones";
        if (i.includes("mouse"))
            return "mouse";
        if (i.includes("keyboard"))
            return "keyboard";
        if (i.includes("phone"))
            return "smartphone";
        if (i.includes("gaming") || i.includes("joystick"))
            return "sports_esports";
        if (i.includes("audio") || i.includes("speaker"))
            return "speaker";
        return "bluetooth";
    }

    // Scan only while the matching panel is open
    Binding {
        target: root.btAdapter
        property: "discovering"
        value: true
        when: root.panel === "bluetooth" && root.btAdapter !== null && root.btAdapter.enabled
    }

    // Which list is expanded: "", "wifi" or "bluetooth"
    property string panel: ""
    property string shownPanel: "wifi"
    onPanelChanged: {
        if (panel !== "")
            shownPanel = panel;
        if (panel === "wifi")
            Wifi.scan();
    }

    // volume via Pipewire

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    readonly property string volumeIcon: muted || volume <= 0 ? "volume_off" : volume < 0.34 ? "volume_mute" : volume < 0.67 ? "volume_down" : "volume_up"

    function setVolume(v) {
        const a = root.sink ? root.sink.audio : null;
        if (!a)
            return;
        if (a.muted)
            a.muted = false;
        a.volume = v;
    }

    function toggleMute() {
        const a = root.sink ? root.sink.audio : null;
        if (a)
            a.muted = !a.muted;
    }

    // brightness — no native QML module, so shell out to brightnessctl

    property real brightness: 0
    property bool hasBacklight: false

    readonly property string brightnessIcon: brightness < 0.34 ? "brightness_low" : brightness < 0.67 ? "brightness_medium" : "brightness_high"

    function setBrightness(v) {
        root.brightness = v;
        if (!brightWrite.running)
            brightWrite.start();
    }

    Process {
        id: brightRead
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = this.text.trim().split("\n")[0].split(",");
                if (parts.length < 5)
                    return;
                const pct = parseInt(parts[3]);
                if (isNaN(pct))
                    return;
                root.hasBacklight = true;
                if (!brightSlider.pressed && !brightWrite.running)
                    root.brightness = pct / 100;
            }
        }
    }

    // Throttled write while dragging
    Timer {
        id: brightWrite
        interval: 60
        onTriggered: Quickshell.execDetached(["brightnessctl", "-c", "backlight", "set", Math.max(1, Math.round(root.brightness * 100)) + "%"])
    }

    // Pick up changes made by keybinds
    Timer {
        interval: 3000
        repeat: true
        running: root.visible && root.hasBacklight
        onTriggered: brightRead.running = true
    }

    Component.onCompleted: brightRead.running = true

    // header

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.gap

        ColumnLayout {
            spacing: Theme.gapXxs

            Text {
                text: root.greeting + ", Rley"
                color: "#fff"
                font.pixelSize: Theme.fontGreeting
                font.bold: true
                font.weight: Theme.weightMedium
                font.family: Theme.fontFamily
            }

            Text {
                text: Qt.formatDate(clock.date, "dddd, MMM d")
                color: Theme.text
                font.pixelSize: Theme.fontHeading
                font.family: Theme.fontFamily
                font.weight: Theme.weightMedium
            }
        }
        Item {
            Layout.fillWidth: true
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: "#fff"
            font.pixelSize: Theme.fontClockSm
            font.family: Theme.fontFamily
            font.weight: Theme.weightMedium
        }
    }

    // ───────────── Media card ─────────────

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Theme.mediaCardHeight
        visible: root.player !== null && root.player.trackTitle !== ""
        radius: Theme.radiusLg
        color: Theme.qmlBlur ? "#73000000" : Theme.elev1
        border.width: Theme.qmlBlur ? 0 : 1
        border.color: Theme.border

        RowLayout {
            anchors.fill: parent
            anchors.margins: Theme.pad
            spacing: Theme.pad

            ClippingRectangle {
                Layout.preferredWidth: Theme.mediaCardArt
                Layout.preferredHeight: Theme.mediaCardArt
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
                    spacing: Theme.pad

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Theme.gapXxs

                        Text {
                            Layout.fillWidth: true
                            text: root.player ? root.player.trackTitle : ""
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontMediaTitle
                            font.weight: Theme.weightDemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.player && root.player.trackArtist ? root.player.trackArtist : "Unknown artist"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSubtitle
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

    // connectivity tiles

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.gap

        QuickTile {
            icon: Wifi.enabled ? "wifi" : "wifi_off"
            title: "Wi-Fi"
            subtitle: !Wifi.enabled ? "Off" : Wifi.connected ? Wifi.ssid : "Not connected"
            active: Wifi.enabled
            available: Wifi.available
            expanded: root.panel === "wifi"
            onToggled: Wifi.setEnabled(!Wifi.enabled)
            onExpandRequested: root.panel = root.panel === "wifi" ? "" : "wifi"
        }

        QuickTile {
            icon: !root.btAdapter || !root.btAdapter.enabled ? "bluetooth_disabled" : root.btConnected.length > 0 ? "bluetooth_connected" : "bluetooth"
            title: "Bluetooth"
            subtitle: root.btSubtitle
            active: root.btAdapter !== null && root.btAdapter.enabled
            available: root.btAdapter !== null
            expanded: root.panel === "bluetooth"
            onToggled: root.btAdapter.enabled = !root.btAdapter.enabled
            onExpandRequested: root.panel = root.panel === "bluetooth" ? "" : "bluetooth"
        }
    }

    // expandable network / device list

    Rectangle {
        id: panelCard
        property real shown: root.panel !== "" ? 1 : 0
        Behavior on shown {
            NumberAnimation {
                duration: Theme.anim
                easing.type: Easing.OutCubic
            }
        }

        Layout.fillWidth: true
        Layout.preferredHeight: shown * (panelCol.implicitHeight + Theme.pad * 2)
        visible: shown > 0
        opacity: shown
        clip: true
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: panelCol
            x: Theme.pad
            y: Theme.pad
            width: parent.width - Theme.pad * 2
            spacing: Theme.gap

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Theme.gapXs
                Layout.rightMargin: Theme.gapXs

                Text {
                    text: root.shownPanel === "wifi" ? "Wi-Fi networks" : "Bluetooth devices"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSubtitle
                    font.weight: Theme.weightDemiBold
                }

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    visible: root.shownPanel === "wifi" ? Wifi.scanning : (root.btAdapter !== null && root.btAdapter.enabled)
                    text: "Scanning…"
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontLabel
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(Math.max(root.shownPanel === "wifi" ? wifiView.contentHeight : btView.contentHeight, 56), 196)

                ListView {
                    id: wifiView
                    anchors.fill: parent
                    visible: root.shownPanel === "wifi"
                    clip: true
                    spacing: Theme.gapXxs
                    boundsBehavior: Flickable.StopAtBounds
                    model: ScriptModel {
                        values: root.wifiList
                    }

                    delegate: DeviceRow {
                        required property var modelData
                        width: ListView.view.width
                        icon: root.wifiGlyph(modelData.signalStrength)
                        title: modelData.name
                        subtitle: modelData.connected ? "Connected" : modelData.known ? "Saved" : ""
                        active: modelData.connected
                        onClicked: {
                            if (modelData.connected)
                                Wifi.disconnect();
                            else
                                Wifi.connectNetwork(modelData.name);
                        }
                    }
                }

                ListView {
                    id: btView
                    anchors.fill: parent
                    visible: root.shownPanel === "bluetooth"
                    clip: true
                    spacing: Theme.gapXxs
                    boundsBehavior: Flickable.StopAtBounds
                    model: ScriptModel {
                        values: root.btList
                    }

                    delegate: DeviceRow {
                        required property var modelData
                        width: ListView.view.width
                        icon: root.btGlyph(modelData.icon)
                        title: modelData.name
                        subtitle: modelData.connected ? (modelData.batteryAvailable ? "Connected · " + Math.round(modelData.battery * 100) + "%" : "Connected") : modelData.paired ? "Paired" : "Available"
                        active: modelData.connected
                        onClicked: {
                            if (modelData.connected)
                                modelData.disconnect();
                            else if (modelData.paired)
                                modelData.connect();
                            else
                                modelData.pair();
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: (root.shownPanel === "wifi" ? wifiView.count : btView.count) === 0
                    color: Theme.muted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                    text: root.shownPanel === "wifi" ? (Wifi.enabled ? (Wifi.scanning ? "Scanning…" : "Searching for networks…") : "Wi-Fi is off") : (!root.btAdapter ? "No Bluetooth adapter" : !root.btAdapter.enabled ? "Bluetooth is off" : "Searching for devices…")
                }
            }
        }
    }

    // volume + brightness sliders
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: sliderColDis.implicitHeight + Theme.pad * 2
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: sliderColDis
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.pad
            spacing: Theme.gap

            Text {
                color: "#fff"
                text: "Display"
                font.pixelSize: Theme.fontSubtitle
                font.bold: true
                font.weight: Theme.weightBold
            }

            PillSlider {
                id: brightSlider
                visible: root.hasBacklight
                icon: root.brightnessIcon
                value: root.brightness
                onMoved: v => root.setBrightness(v)
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: sliderColVol.implicitHeight + Theme.pad * 2
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: sliderColVol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.pad
            spacing: Theme.gap

            Text {
                color: "#fff"
                text: "Volume"
                font.pixelSize: Theme.fontSubtitle
                font.bold: true
                font.weight: Theme.weightBold
            }

            PillSlider {
                icon: root.volumeIcon
                value: root.volume
                iconClickable: true
                onMoved: v => root.setVolume(v)
                onIconClicked: root.toggleMute()
            }
        }
    }
}
