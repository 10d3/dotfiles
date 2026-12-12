pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property var latest: {
        const notes = server.trackedNotifications.values;
        return notes.length > 0 ? notes[notes.length - 1] : null;
    }
    readonly property var items: server.trackedNotifications.values
    readonly property int count: server.trackedNotifications.values.length

    function clearAll() {
    }

    NotificationServer {
        id: server
        keepOnReload: true
        onNotification: n => {
            n.tracked = true;
        }
    }
}
