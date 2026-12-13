import Quickshell
import QtQuick
import "modules"

// runs the lock screen as a normal window - no session lock, so it can never
// lock you out. develop the look here, then use lock.qml for the real thing.
ShellRoot {
    FloatingWindow {
        id: win
        visible: true
        implicitWidth: 960
        implicitHeight: 540
        color: "black"

        LockSurface {
            anchors.fill: parent
        }
    }
}
