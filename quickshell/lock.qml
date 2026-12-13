import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "modules"

// the real session lock. only run this deliberately (hypridle or a keybind);
// while developing the look use lock-test.qml - it can't lock you out.
//
// the WlSessionLock object has to outlive the session: quickshell and Hyprland
// both read its destruction as "the lockscreen died", so we never exit - we
// flip `locked` back to false and stay alive for the next lock.
ShellRoot {
    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                onAuthenticated: lock.locked = false
            }
        }
    }

    // `quickshell ipc call lock lock` / `... call lock unlock`
    IpcHandler {
        target: "lock"
        function lock(): void {
            lock.locked = true;
        }
        function unlock(): void {
            lock.locked = false;
        }
    }
}
