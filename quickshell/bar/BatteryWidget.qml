import QtQuick
import Quickshell.Io

// Battery — reads from sysfs via cat (no upower overhead), polls every 30s
Item {
    id: root
    implicitWidth:  ico.implicitWidth
    implicitHeight: 22

    property real   pct:      0.0
    property bool   charging: false

    // Single bash command reading two sysfs files — much cheaper than upower
    Process {
        id: batProc
        command: ["bash", "-c",
            "cap=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null); " +
            "st=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null); " +
            "echo \"$cap $st\""
        ]
        stdout: SplitParser {
            onRead: function(line) {
                const parts = line.trim().split(" ");
                if (parts.length >= 1) {
                    const p = parseFloat(parts[0]);
                    if (!isNaN(p)) root.pct = p;
                }
                if (parts.length >= 2) {
                    const s = parts[1];
                    root.charging = (s === "Charging" || s === "Full");
                }
            }
        }
    }

    // 30s is plenty for battery — it barely changes faster than that
    Timer {
        interval: 30000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: batProc.running = true
    }

    readonly property string iconName: {
        if (charging) {
            if (pct >= 95) return "battery_charging_full";
            if (pct >= 80) return "battery_charging_90";
            if (pct >= 65) return "battery_charging_80";
            if (pct >= 50) return "battery_charging_60";
            if (pct >= 35) return "battery_charging_50";
            if (pct >= 20) return "battery_charging_30";
            return "battery_charging_20";
        } else {
            if (pct >= 95) return "battery_full";
            if (pct >= 82) return "battery_6_bar";
            if (pct >= 68) return "battery_5_bar";
            if (pct >= 54) return "battery_4_bar";
            if (pct >= 40) return "battery_3_bar";
            if (pct >= 26) return "battery_2_bar";
            if (pct >= 12) return "battery_1_bar";
            return "battery_0_bar";
        }
    }

    readonly property color iconColor: {
        if (charging)  return Theme.accent;
        if (pct < 15)  return Theme.danger;
        if (pct < 30)  return Theme.warn;
        return Theme.text;
    }

    MatIcon {
        id: ico
        anchors.centerIn: parent
        name: root.iconName
        size: 18
        active: root.pct > 0
        color: root.iconColor
        Behavior on color { ColorAnimation { duration: Theme.anim } }
    }
}
