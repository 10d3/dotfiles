import QtQuick
import Quickshell.Io

Item {
    id: root
    implicitWidth:  ico.implicitWidth + 8
    implicitHeight: 22

    signal clicked()
    property bool highlighted: false
    property bool connected: false
    property real signal_:    0.0

    Process {
        id: wifiProc
        command: ["bash", "-c",
            "iface=$(iwctl station list 2>/dev/null" +
            "  | grep -oE '[a-zA-Z0-9_-]+[[:space:]]+connected'" +
            "  | awk '{print $1}');" +
            "if [ -n \"$iface\" ]; then" +
            "  rssi=$(iwctl station \"$iface\" show 2>/dev/null" +
            "    | awk '/AverageRSSI/{print $(NF-1)}');" +
            "  echo \"connected ${rssi:--70}\";" +
            "else echo \"disconnected 0\"; fi"
        ]
        stdout: SplitParser {
            onRead: function(line) {
                const parts = line.trim().split(" ");
                root.connected = (parts[0] === "connected");
                if (root.connected && parts.length >= 2) {
                    const rssi = parseInt(parts[1]);
                    root.signal_ = Math.max(0.0, Math.min(1.0, (rssi + 85) / 55.0));
                } else { root.signal_ = 0.0; }
            }
        }
    }

    Timer {
        interval: 10000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: wifiProc.running = true
    }

    readonly property string iconName: {
        if (!connected)       return "wifi_off";
        if (signal_ >= 0.75)  return "wifi";
        if (signal_ >= 0.50)  return "network_wifi_3_bar";
        if (signal_ >= 0.25)  return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    MatIcon {
        id: ico
        anchors.centerIn: parent
        name: root.iconName
        size: 18
        active: root.connected
        color: root.highlighted ? Theme.accent
             : root.connected   ? Theme.text
             : Theme.faint
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
