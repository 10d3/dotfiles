import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io

// WiFi panel: lists visible networks, click to connect to known ones.
Item {
    id: root
    signal navigate(string view)
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    property var networks: []   // [{connected, name, security, bars}]

    Process {
        id: scanProc
        command: ["bash", "-c",
            "iwctl station wlan0 get-networks 2>/dev/null " +
            "| sed 's/\\x1b\\[[0-9;]*m//g' " +
            "| while IFS= read -r line; do " +
            "    [[ \"$line\" =~ ^[[:space:]]*[-=]+ ]] && continue; " +
            "    [[ \"$line\" =~ 'Network name' ]] && continue; " +
            "    [[ \"$line\" =~ Available ]] && continue; " +
            "    [[ -z \"${line// }\" ]] && continue; " +
            "    stripped=\"${line#\"${line%%[! ]*}\"}\"; " +
            "    connected=0; " +
            "    if [[ \"${stripped:0:1}\" == \">\" ]]; then " +
            "      connected=1; stripped=\"${stripped:1}\"; " +
            "      stripped=\"${stripped#\"${stripped%%[! ]*}\"}\"; " +
            "    fi; " +
            "    read -ra tokens <<< \"$stripped\"; " +
            "    n=${#tokens[@]}; [[ $n -lt 3 ]] && continue; " +
            "    signal=\"${tokens[$((n-1))]}\"; " +
            "    security=\"${tokens[$((n-2))]}\"; " +
            "    name=\"${tokens[*]:0:$((n-2))}\"; " +
            "    bars=$(echo \"$signal\" | tr -cd '*' | wc -c); " +
            "    [[ $bars -eq 0 ]] && continue; " +
            "    echo \"${connected}|${name}|${security}|${bars}\"; " +
            "  done"
        ]

        property var _buf: []
        onRunningChanged: { if (running) _buf = []; }
        stdout: SplitParser {
            onRead: function(line) {
                const parts = line.trim().split("|");
                if (parts.length >= 4) {
                    scanProc._buf.push({
                        connected: parts[0] === "1",
                        name:      parts[1],
                        security:  parts[2],
                        bars:      parseInt(parts[3])
                    });
                }
            }
        }
        onExited: function() { root.networks = scanProc._buf.slice(); }
    }

    Process {
        id: connectProc
        property string targetNetwork: ""
        command: ["bash", "-c",
            "if iwctl known-networks list 2>/dev/null | grep -q \"" + targetNetwork + "\"; then " +
            "  iwctl station wlan0 connect \"" + targetNetwork + "\" 2>/dev/null; " +
            "else " +
            "  kitty -e bash -c 'iwctl station wlan0 connect \"$1\"; sleep 1' -- \"" + targetNetwork + "\"; " +
            "fi"
        ]
    }

    Timer {
        interval: 15000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: scanProc.running = true
    }

    ColumnLayout {
        id: mainLayout
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.padLg }
        spacing: Theme.gap

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap

            PanelBackButton { onClicked: root.navigate("main") }
            MatIcon { name: "wifi"; size: 17; color: Theme.actionBlue }
            Text { text: "Wi-Fi"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
            Item { Layout.fillWidth: true }
            PanelIconButton { glyph: scanning ? "sync" : "refresh"; property bool scanning: scanProc.running; onClicked: scanProc.running = true }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.separator }

        ListView {
            id: netList
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, 300)
            model: root.networks
            clip: true
            spacing: 2
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Rectangle {
                width: netList.width
                height: 40
                radius: Theme.radiusSm
                property bool hovered: false
                color: modelData.connected ? Theme.actionBlueSoft
                     : hovered ? Theme.hover : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.anim } }

                RowLayout {
                    anchors { fill: parent; leftMargin: Theme.gapMd; rightMargin: Theme.gapMd }
                    spacing: Theme.gapMd

                    MatIcon {
                        name: {
                            const b = modelData.bars;
                            if (b >= 4) return "wifi";
                            if (b >= 3) return "network_wifi_3_bar";
                            if (b >= 2) return "network_wifi_2_bar";
                            return "network_wifi_1_bar";
                        }
                        size: 16
                        color: modelData.connected ? Theme.actionBlue : Theme.subtext
                        Layout.alignment: Qt.AlignVCenter
                    }
                    Text {
                        text: modelData.name
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontLabel
                        color: Theme.text
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                    }
                    MatIcon {
                        visible: modelData.security !== "open" && modelData.security !== ""
                        name: "lock"; size: 13; color: Theme.faint
                        Layout.alignment: Qt.AlignVCenter
                    }
                    MatIcon {
                        visible: modelData.connected
                        name: "check_circle"; size: 15; color: Theme.actionBlue
                        Layout.alignment: Qt.AlignVCenter
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onEntered: parent.hovered = true
                    onExited:  parent.hovered = false
                    onClicked: {
                        if (!modelData.connected) {
                            connectProc.targetNetwork = modelData.name;
                            connectProc.running = true;
                            Qt.callLater(() => { scanProc.running = true; });
                        }
                    }
                }
            }

            Text {
                visible: root.networks.length === 0
                anchors.centerIn: parent
                text: "Scanning…"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                color: Theme.faint
            }
        }
    }

    // ── Shared header controls ───────────────────────────────────────────────
    component PanelBackButton: Rectangle {
        signal clicked()
        Layout.preferredWidth: 28; Layout.preferredHeight: 28
        radius: Theme.radiusSm
        color: backHover.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        MatIcon { anchors.centerIn: parent; name: "arrow_back"; size: 17; color: Theme.subtext }
        MouseArea { id: backHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }
    component PanelIconButton: Rectangle {
        property string glyph: ""
        signal clicked()
        Layout.preferredWidth: 28; Layout.preferredHeight: 28
        radius: Theme.radiusSm
        color: iconHover.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        MatIcon { anchors.centerIn: parent; name: parent.glyph; size: 16; color: Theme.muted }
        MouseArea { id: iconHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }
}
