pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    // Do Not Disturb: swallow incoming notifications instead of tracking them.
    property bool dnd: false

    readonly property var items: server.trackedNotifications.values
    readonly property int count: server.trackedNotifications.values.length
    readonly property var latest: count > 0 ? items[count - 1] : null

    // The API carries no wall-clock time, so stamp each notification on arrival.
    property var received: ({})
    property int tick: 0 // bumped periodically so the relative labels refresh

    function dismiss(n) {
        n.dismiss();
    }

    function clearAll() {
        for (const n of server.trackedNotifications.values)
            n.dismiss();
        received = ({});
    }

    function relativeTime(id) {
        root.tick; // read so the binding re-evaluates on each tick
        const t = received[id];
        if (!t)
            return "";
        const s = Math.floor((Date.now() - t) / 1000);
        if (s < 60)
            return "now";
        const m = Math.floor(s / 60);
        if (m < 60)
            return m + "m";
        const h = Math.floor(m / 60);
        return h < 24 ? h + "h" : Math.floor(h / 24) + "d";
    }

    NotificationServer {
        id: server
        keepOnReload: true

        onNotification: n => {
            if (root.dnd) {
                n.expire();
                return;
            }
            n.tracked = true;
            const stamp = Object.assign({}, root.received);
            stamp[n.id] = Date.now();
            root.received = stamp;
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.tick++
    }
}
