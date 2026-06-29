import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Pipewire

Item {
    id: root
    signal navigate(string view)
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg
    implicitWidth: 460

    readonly property bool mediaPlaying: false

    // ── Data helpers ─────────────────────────────────────────────────────────

    // Schedule
    property string currentTask: "Loading..."
    property string nextTask: "..."
    property string timeRemaining: ""
    readonly property bool scheduleSwapped: currentTask.startsWith("🔄")

    Process {
        id: scheduleProc
        command: ["python3", "/home/rley/.config/quickshell/script/track-schedule.py"]
        stdout: SplitParser {
            onRead: function(line) {
                try {
                    var data = JSON.parse(line.trim());
                    root.currentTask = data.current;
                    root.nextTask = data.next;
                    root.timeRemaining = data.remaining;
                } catch(e) {}
            }
        }
        Component.onCompleted: running = true
    }
    Timer {
        interval: 15000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: { scheduleProc.running = false; scheduleProc.running = true; }
    }

    // // Wifi
    // Process {
    //     id: wifiInfoProc
    //     command: ["bash", "-c", "res=$(iwctl station wlan0 show 2>/dev/null | grep 'Connected network' | sed 's/.*Connected network[ \\t]*//' | sed 's/[ \\t]*$//' | sed 's/\\x1b\\[[0-9;]*m//g'); [ -z \"$res\" ] && echo 'Off' || echo \"$res\""]
    //     property string ssid: "Off"
    //     stdout: SplitParser { onRead: (line) => { wifiInfoProc.ssid = line.trim() || "Off"; } }
    //     Component.onCompleted: running = true
    // }
    // Timer { interval: 15000; repeat: true; running: true; onTriggered: wifiInfoProc.running = true }

    // // Bluetooth
    // Process {
    //     id: btInfoProc
    //     command: ["bash", "-c", "connected=$(bluetoothctl info 2>/dev/null | grep 'Name' | sed 's/.*Name: //'); if [ -n \"$connected\" ]; then echo \"$connected\"; else powered=$(bluetoothctl show | grep 'Powered: yes'); if [ -n \"$powered\" ]; then echo \"On\"; else echo \"Off\"; fi; fi"]
    //     property string status: "Off"
    //     stdout: SplitParser { onRead: (line) => { btInfoProc.status = line.trim() || "On"; } }
    //     Component.onCompleted: running = true
    // }
    // Timer { interval: 15000; repeat: true; running: true; onTriggered: btInfoProc.running = true }

    // Brightness
    property int maxBr: 100
    property int curBr: 100
    property real brVolume: maxBr > 0 ? (curBr / maxBr) : 0
    property int brPct: Math.round(brVolume * 100)

    Process { id: getBrMax; command: ["brightnessctl", "m"]; stdout: SplitParser { onRead: (line) => { root.maxBr = parseInt(line.trim()) || 100; } } Component.onCompleted: running = true }
    Process { id: getBrCur; command: ["brightnessctl", "g"]; stdout: SplitParser { onRead: (line) => { root.curBr = parseInt(line.trim()) || 100; } } Component.onCompleted: running = true }
    Process { id: setBrProc; property int target: 100; command: ["bash", "-c", "brightnessctl s " + target + " >/dev/null"] }

    // Volume
    PwObjectTracker { objects: Pipewire.defaultAudioSink ? [ Pipewire.defaultAudioSink ] : [] }
    readonly property PwNode sink:  Pipewire.defaultAudioSink
    readonly property bool   muted: sink?.audio.muted ?? false
    readonly property real   vol:   sink?.audio.volume ?? 0.0
    readonly property int    volPct: Math.round(vol * 100)

    // Power profile
    property var profiles: ["power-saver", "balanced", "performance"]
    property int curProfileIdx: 0
    property string currentProfile: profiles[curProfileIdx]

    Process {
        id: getProf
        command: ["bash", "-c", "powerprofilesctl get"]
        stdout: SplitParser {
            onRead: (line) => {
                const p = line.trim();
                const idx = root.profiles.indexOf(p);
                if (idx >= 0) root.curProfileIdx = idx;
            }
        }
        Component.onCompleted: running = true
    }
    Process { id: setProf; property string target: "balanced"; command: ["bash", "-c", "powerprofilesctl set " + target]; onExited: getProf.running = true }

    // ── UI ─────────────────────────────────────────────────────────────────
    ColumnLayout {
        id: mainLayout
        anchors {
            top: parent.top; left: parent.left; right: parent.right
            margins: Theme.padLg
        }
        spacing: Theme.gapLg

        // Header (Clock & Power)
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            
            ColumnLayout {
                spacing: 0
                property string timeStr: Qt.formatTime(new Date(), "hh:mm")
                property string ampmStr: Qt.formatTime(new Date(), "AP")
                property string dateStr: Qt.formatDate(new Date(), "dddd, MMMM d")

                Timer {
                    interval: 60000; repeat: true; running: true; triggeredOnStart: true
                    onTriggered: {
                        parent.timeStr = Qt.formatTime(new Date(), "hh:mm");
                        parent.ampmStr = Qt.formatTime(new Date(), "AP");
                        parent.dateStr = Qt.formatDate(new Date(), "dddd, MMMM d");
                    }
                }

                RowLayout {
                    spacing: 6
                    Text { text: parent.parent.timeStr; font.family: Theme.fontFamily; font.pixelSize: Theme.fontClock; font.weight: Font.Bold; color: Theme.text }
                    Text { text: parent.parent.ampmStr; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: Theme.accent; Layout.alignment: Qt.AlignVCenter }
                }
                Text { text: parent.dateStr; font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody; color: Theme.muted }
            }
            
            Item { Layout.fillWidth: true }
            
            // Power Actions
            RowLayout {
                spacing: Theme.gap
                Process { id: suspendProc;  command: ["systemctl", "suspend"] }
                Process { id: rebootProc;   command: ["systemctl", "reboot"] }
                Process { id: poweroffProc; command: ["systemctl", "poweroff"] }

                PowerButton { glyph: "bedtime"; tint: Theme.warn; onActivated: suspendProc.running = true }
                PowerButton { glyph: "restart_alt"; tint: Theme.accent; onActivated: rebootProc.running = true }
                PowerButton { glyph: "power_settings_new"; tint: Theme.danger; onActivated: poweroffProc.running = true }
            }
        }

        // // Wi-Fi & Bluetooth tiles
        // RowLayout {
        //     Layout.fillWidth: true
        //     spacing: Theme.gapLg
        //     ConnTile {
        //         Layout.fillWidth: true
        //         on_: wifiInfoProc.ssid !== "Off"
        //         glyph: on_ ? "wifi" : "wifi_off"
        //         title: "Wi-Fi"
        //         subtitle: wifiInfoProc.ssid
        //         onClicked: root.navigate("wifi")
        //     }
        //     ConnTile {
        //         Layout.fillWidth: true
        //         on_: btInfoProc.status !== "Off"
        //         glyph: on_ ? "bluetooth_connected" : "bluetooth"
        //         title: "Bluetooth"
        //         subtitle: btInfoProc.status
        //         onClicked: root.navigate("bt")
        //     }
        // }

        // Sliders
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 96
            radius: Theme.radiusLg
            color: Theme.elev1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.pad
                spacing: Theme.gapLg

                // Brightness
                Slider {
                    Layout.fillWidth: true
                    glyph: "light_mode"
                    value: root.brVolume
                    label: root.brPct + "%"
                    onMoved: (v) => { setBrProc.target = Math.round(v * root.maxBr); root.curBr = setBrProc.target; setBrProc.running = true; }
                }
                // Volume
                Slider {
                    Layout.fillWidth: true
                    glyph: root.muted ? "volume_off" : "volume_up"
                    value: root.vol
                    maxValue: 1.5
                    label: root.volPct + "%"
                    danger: root.muted
                    onMoved: (v) => { if (root.sink) root.sink.audio.volume = v; }
                }
            }
        }

        // Battery & power mode
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                radius: Theme.radiusMd
                color: Theme.elev1
                RowLayout {
                    anchors.fill: parent; anchors.margins: Theme.pad; spacing: Theme.gapMd
                    BatteryWidget { id: batW; Layout.alignment: Qt.AlignVCenter }
                    Text { text: "Battery"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: Theme.text; Layout.fillWidth: true }
                    Text { text: Math.round(batW.pct) + "%"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; color: Theme.muted }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                radius: Theme.radiusMd
                color: root.currentProfile === "performance" ? Theme.dangerSoft :
                       root.currentProfile === "power-saver" ? Theme.goodSoft : Theme.elev1
                Behavior on color { ColorAnimation { duration: Theme.anim } }

                RowLayout {
                    anchors.fill: parent; anchors.margins: Theme.pad; spacing: Theme.gapMd
                    MatIcon {
                        name: root.currentProfile === "performance" ? "bolt" :
                              root.currentProfile === "power-saver" ? "eco" : "tune"
                        size: 18
                        color: root.currentProfile === "performance" ? Theme.danger :
                               root.currentProfile === "power-saver" ? Theme.good : Theme.accent
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 0
                        Text { text: "Mode"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontCaption; color: Theme.muted }
                        Text {
                            text: root.currentProfile.charAt(0).toUpperCase() + root.currentProfile.slice(1)
                            font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel; font.weight: Font.DemiBold; color: Theme.text
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        let step = (mouse.button === Qt.RightButton) ? -1 : 1;
                        let nextIdx = (root.curProfileIdx + step + root.profiles.length) % root.profiles.length;
                        root.curProfileIdx = nextIdx;
                        setProf.target = root.profiles[nextIdx];
                        setProf.running = true;
                    }
                }
            }
        }

        // // Media player
        // MediaPlayerWidget { id: mediaWidget; Layout.fillWidth: true }

        // Schedule tile
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            radius: Theme.radiusLg
            color: root.scheduleSwapped ? Theme.accentSoft : (schedHover.containsMouse ? Theme.elev2 : Theme.elev1)
            border.color: root.scheduleSwapped ? Theme.accentLine : "transparent"
            border.width: 1
            Behavior on color { ColorAnimation { duration: Theme.anim } }

            RowLayout {
                anchors.fill: parent; anchors.margins: Theme.pad; spacing: Theme.gapMd
                MatIcon { name: "event_note"; size: 20; color: root.scheduleSwapped ? Theme.accent : Theme.subtext }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 0
                    Text { text: "Schedule"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: Theme.text }
                    Text { text: root.currentTask.replace("🔄 ", ""); font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody; color: Theme.muted; elide: Text.ElideRight; Layout.fillWidth: true }
                }
                MatIcon { name: "chevron_right"; size: 18; color: Theme.faint }
            }
            MouseArea { id: schedHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.navigate("schedule") }
        }

        // Embedded focus timer
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 116
            radius: Theme.radiusLg
            color: pomoIsRunning ? Theme.accentSoft : Theme.elev1
            border.color: pomoIsRunning ? Theme.accentLine : "transparent"
            border.width: 1
            Behavior on color { ColorAnimation { duration: Theme.anim } }

            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.gapLg
                    ColumnLayout {
                        spacing: -4
                        Text { text: pomoIsStopwatch ? "STOPWATCH" : "FOCUS"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontCaption; font.weight: Font.DemiBold; color: pomoIsRunning ? Theme.accent : Theme.muted }
                        Text {
                            text: {
                                let t = pomoIsStopwatch ? pomoStopwatchTime : pomoTimeRemaining;
                                let m = Math.floor(t / 60); let s = t % 60;
                                return (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
                            }
                            font.family: Theme.fontFamily; font.pixelSize: 32; font.weight: Font.Bold; color: Theme.text
                        }
                    }
                    Item { Layout.fillWidth: true }
                    // Quick Presets
                    RowLayout {
                        spacing: Theme.gap
                        Pill { Layout.preferredWidth: 44; text: "25"; selected: !pomoIsStopwatch && pomoTimeRemaining === 25*60; onClicked: { pomoIsStopwatch = false; pomoIsRunning = false; pomoTimeRemaining = 25*60; } }
                        Pill { Layout.preferredWidth: 44; text: "5";  selected: !pomoIsStopwatch && pomoTimeRemaining === 5*60;  onClicked: { pomoIsStopwatch = false; pomoIsRunning = false; pomoTimeRemaining = 5*60; } }
                        Pill { Layout.preferredWidth: 44; text: "SW"; selected: pomoIsStopwatch; onClicked: { pomoIsStopwatch = true; pomoIsRunning = false; pomoStopwatchTime = 0; } }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.gapLg
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 36; radius: Theme.radiusSm
                        color: pomoIsRunning ? Theme.dangerSoft : Theme.actionBlueSoft
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                        RowLayout { 
                            anchors.centerIn: parent; spacing: 6
                            MatIcon { name: pomoIsRunning ? "pause" : "play_arrow"; size: 16; color: pomoIsRunning ? Theme.danger : Theme.actionBlue }
                            Text { text: pomoIsRunning ? "Pause" : "Start"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: pomoIsRunning ? Theme.danger : Theme.actionBlue } 
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pomoIsRunning = !pomoIsRunning }
                    }
                    Rectangle {
                        Layout.preferredWidth: 44; Layout.preferredHeight: 36; radius: Theme.radiusSm
                        color: resetHover.containsMouse ? Theme.elev3 : Theme.elev2
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                        MatIcon { anchors.centerIn: parent; name: "replay"; size: 18; color: Theme.subtext }
                        MouseArea { id: resetHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { pomoIsRunning = false; pomoStopwatchTime = 0; if (!pomoIsStopwatch) pomoTimeRemaining = (pomoTimeRemaining < 10*60) ? 5*60 : 25*60; } }
                    }
                }
            }
        }
        
        Item { Layout.preferredHeight: 4 }
    }

    // ── Reusable components ──────────────────────────────────────────────────

    // Connectivity tile (Wi-Fi / Bluetooth)
    component ConnTile: Rectangle {
        id: tile
        property bool on_: false
        property string glyph: ""
        property string title: ""
        property string subtitle: ""
        signal clicked()

        Layout.preferredHeight: 60
        radius: Theme.radiusLg
        color: on_ ? Theme.actionBlue : (tileHover.containsMouse ? Theme.elev2 : Theme.elev1)
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        scale: tileHover.containsMouse ? 1.015 : 1.0
        Behavior on scale { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }

        RowLayout {
            anchors.fill: parent; anchors.margins: Theme.pad; spacing: Theme.gapMd
            MatIcon { name: tile.glyph; size: 20; color: tile.on_ ? "#ffffff" : Theme.subtext }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 0
                Text { text: tile.title; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: tile.on_ ? "#ffffff" : Theme.text }
                Text { text: tile.subtitle; font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody; color: tile.on_ ? Qt.rgba(1,1,1,0.7) : Theme.muted; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }
        MouseArea { id: tileHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.clicked() }
    }

    // Horizontal slider (brightness / volume)
    component Slider: RowLayout {
        property string glyph: ""
        property real value: 0        // current value (0 to maxValue)
        property real maxValue: 1.0   // set to 1.5 for volume boost
        property string label: ""
        property bool danger: false
        signal moved(real v)

        // Fraction of track filled (0.0 – 1.0)
        readonly property real fillFraction: maxValue > 0 ? Math.min(value / maxValue, 1.0) : 0
        // Overboost zone: volume > 100%
        readonly property bool overboost: value > 1.0 && maxValue > 1.0

        spacing: Theme.gapMd

        MatIcon { name: glyph; size: 18; color: danger ? Theme.danger : (overboost ? Theme.warn : Theme.actionBlue); Layout.alignment: Qt.AlignVCenter
            Behavior on color { ColorAnimation { duration: Theme.anim } }
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            Layout.alignment: Qt.AlignVCenter
            Rectangle {
                id: track
                width: parent.width; height: 5
                anchors.verticalCenter: parent.verticalCenter
                radius: 2.5
                color: Theme.track

                // Fill bar
                Rectangle {
                    width: Math.max(height, track.width * fillFraction); height: parent.height
                    radius: parent.radius
                    color: danger ? Theme.danger : (overboost ? Theme.warn : Theme.actionBlue)
                    Behavior on width { NumberAnimation { duration: Theme.anim } }
                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                }

                // 100% marker line (only shown when maxValue > 1)
                Rectangle {
                    visible: maxValue > 1.0
                    x: track.width / maxValue - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2; height: 12
                    radius: 1
                    color: Qt.rgba(0, 0, 0, 0.20)
                }

                // Thumb
                Rectangle {
                    x: Math.min(track.width - width, track.width * fillFraction - width / 2)
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14; height: 14; radius: 7
                    color: Theme.text
                    border.color: Theme.background; border.width: 2
                    Behavior on x { NumberAnimation { duration: Theme.anim } }
                }
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onPressed:      (e) => moved(Math.max(0, Math.min(maxValue, (e.x / track.width) * maxValue)))
                onPositionChanged: (e) => { if (pressed) moved(Math.max(0, Math.min(maxValue, (e.x / track.width) * maxValue))); }
                onWheel:        (e) => moved(Math.max(0, Math.min(maxValue, value + (e.angleDelta.y > 0 ? 0.05 : -0.05) * maxValue)))
            }
        }
        Text { text: label; font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody; color: overboost ? Theme.warn : Theme.muted; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight
            Behavior on color { ColorAnimation { duration: Theme.anim } }
        }
    }

    // Preset pill
    component Pill: Rectangle {
        property string text: ""
        property bool selected: false
        signal clicked()

        Layout.preferredHeight: 40
        radius: Theme.radiusSm
        color: selected ? Theme.actionBlue : (pillHover.containsMouse ? Theme.elev3 : Theme.elev2)
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        Text { anchors.centerIn: parent; text: parent.text; font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel; font.weight: Font.DemiBold; color: parent.selected ? "#ffffff" : Theme.text }
        MouseArea { id: pillHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Power action button
    component PowerButton: Rectangle {
        property string glyph: ""
        property color tint: Theme.text
        signal activated()
        Layout.preferredWidth: 32; Layout.preferredHeight: 32
        radius: width / 2
        color: pbHover.containsMouse ? Qt.rgba(tint.r, tint.g, tint.b, 0.12) : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        MatIcon { anchors.centerIn: parent; name: parent.glyph; size: 18; color: parent.tint }
        MouseArea { id: pbHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.activated() }
    }
}
