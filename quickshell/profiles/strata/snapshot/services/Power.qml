pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Power profiles via powerprofilesctl.
//
// Two reasons this shells out instead of using Quickshell's PowerProfiles:
//  - quickshell 0.3.2 misreads newer power-profiles-daemon: it reports the
//    default "balanced" whatever the real profile, sets hasPerformanceProfile
//    = false, and refuses to set performance.
//  - powerprofilesctl is a PyGObject script with a `#!/usr/bin/env python3`
//    shebang, so we pin the system python to guarantee it finds `gi`.
Singleton {
    id: root

    // Current active profile: "performance" | "balanced" | "power-saver".
    property string profile: "balanced"
    // Profiles the daemon actually offers for this device.
    property var available: []

    function refresh() {
        if (!get.running)
            get.running = true;
    }

    function setProfile(name) {
        if (name === root.profile)
            return;
        root.profile = name; // optimistic; the read-back confirms
        Quickshell.execDetached(["/usr/bin/python3", "/usr/bin/powerprofilesctl", "set", name]);
        refreshTimer.restart();
    }

    Process {
        id: get
        command: ["/usr/bin/python3", "/usr/bin/powerprofilesctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: root.profile = this.text.trim()
        }
    }

    Process {
        id: list
        command: ["/usr/bin/python3", "/usr/bin/powerprofilesctl", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = this.text;
                const names = [];
                for (const p of ["performance", "balanced", "power-saver"])
                    if (out.indexOf(p + ":") !== -1)
                        names.push(p);
                if (names.length > 0)
                    root.available = names;
            }
        }
    }

    Component.onCompleted: {
        refresh();
        list.running = true;
    }

    // Keep the profile current (it can change from keybinds) and keep retrying the
    // profile list until it loads.
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!get.running)
                get.running = true;
            if (root.available.length === 0 && !list.running)
                list.running = true;
        }
    }

    // Give the daemon a beat to commit before reading the profile back.
    Timer {
        id: refreshTimer
        interval: 400
        onTriggered: get.running = true
    }
}
