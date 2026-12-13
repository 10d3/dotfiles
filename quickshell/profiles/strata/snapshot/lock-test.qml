import Quickshell
import QtQuick
import "modules"
import "theme"

// runs the lock screen as an ordinary window. no session lock, so it can't lock
// you out. work on the look here, then use lock.qml for the real thing.
ShellRoot {
    FloatingWindow {
        id: win
        visible: true
        implicitWidth: 960
        implicitHeight: 540
        color: Theme.background

        LockSurface {
            anchors.fill: parent
        }
    }
}
