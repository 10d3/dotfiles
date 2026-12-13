pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string device: "wlan0"

    property bool available: false
    property bool enabled: false
    property bool connected: false
    property string ssid: ""
    property real signal: 0
    property var networks: []
    property bool scanning: false

    property var _pending: []

    function refreshStatus() {
        if (!statusProc.running)
            statusProc.running = true;
    }

    function refreshNetworks() {
        if (!enabled || networksProc.running)
            return;
        _pending = [];
        networksProc.running = true;
    }

    function scan() {
        if (!enabled || scanProc.running)
            return;
        scanning = true;
        scanProc.running = true;
    }

    function setEnabled(on) {
        enabled = on;
        if (!on) {
            connected = false;
            ssid = "";
            networks = [];
        }
        toggleProc.command = ["iwctl", "device", device, "set-property", "Powered", on ? "on" : "off"];
        toggleProc.running = true;
    }

    function connectNetwork(name) {
        connectProc.command = ["bash", "-c",
            "if iwctl known-networks list 2>/dev/null | grep -Fq -- \"$1\"; then " +
            "  iwctl station " + device + " connect \"$1\"; " +
            "else " +
            "  kitty -e bash -c 'iwctl station " + device + " connect \"$1\"; sleep 2' -- \"$1\"; " +
            "fi",
            "--", name];
        connectProc.running = true;
    }

    function disconnect() {
        disconnectProc.running = true;
    }

    function clamp(v) {
        return Math.max(0, Math.min(1, v));
    }

    function parseStatus(raw) {
        const line = raw.replace(/\x1b\[[0-9;]*m/g, "").trim();
        if (line.includes("Powered")) {
            available = true;
            enabled = line.split(/\s+/).pop() === "on";
            if (!enabled) {
                connected = false;
                ssid = "";
            }
        } else if (line.startsWith("State")) {
            connected = line.split(/\s+/).pop() === "connected";
            if (!connected)
                ssid = "";
        } else if (line.startsWith("Connected network")) {
            ssid = line.slice("Connected network".length).trim();
        } else if (line.startsWith("AverageRSSI") || line.startsWith("RSSI")) {
            const match = line.match(/(-?\d+)/);
            if (match)
                signal = clamp((parseInt(match[1]) + 85) / 55);
        }
    }

    function parseNetwork(raw) {
        const clean = raw.replace(/\x1b\[[0-9;]*m/g, "").trim();
        if (clean === "" || clean.startsWith("---") || clean.indexOf("Network name") !== -1)
            return;

        let line = clean;
        let isConnected = false;
        if (line.startsWith(">")) {
            isConnected = true;
            line = line.substring(1).trim();
        }

        const parts = line.split(/\s+/);
        if (parts.length < 3)
            return;

        const stars = parts[parts.length - 1];
        if (!/^\*+$/.test(stars))
            return;

        const name = parts.slice(0, parts.length - 2).join(" ");
        if (name === "")
            return;

        _pending.push({
            name: name,
            connected: isConnected || name === root.ssid,
            signalStrength: root.clamp(stars.length / 4),
            known: false
        });
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refreshStatus()
    }

    Process {
        id: statusProc
        command: ["bash", "-c",
            "iwctl device " + root.device + " show 2>/dev/null; " +
            "iwctl station " + root.device + " show 2>/dev/null"]
        stdout: SplitParser {
            onRead: line => root.parseStatus(line)
        }
        onExited: {
            if (root.enabled && root.networks.length === 0)
                root.scan();
        }
    }

    Process {
        id: networksProc
        command: ["iwctl", "station", root.device, "get-networks"]
        stdout: SplitParser {
            onRead: line => root.parseNetwork(line)
        }
        onExited: {
            const list = root._pending.slice();
            list.sort((a, b) => (b.connected - a.connected)
                || (b.signalStrength - a.signalStrength)
                || a.name.localeCompare(b.name));
            root.networks = list;
            root.scanning = false;
        }
    }

    Process {
        id: scanProc
        command: ["iwctl", "station", root.device, "scan"]
        onExited: {
            root.scanning = false;
            root.refreshNetworks();
        }
    }

    Process {
        id: toggleProc
        onExited: {
            root.refreshStatus();
            if (root.enabled)
                root.scan();
        }
    }

    Process {
        id: connectProc
        onExited: {
            root.refreshStatus();
            root.scan();
        }
    }

    Process {
        id: disconnectProc
        command: ["iwctl", "station", root.device, "disconnect"]
        onExited: {
            root.refreshStatus();
            root.scan();
        }
    }

    Component.onCompleted: refreshStatus()
}
