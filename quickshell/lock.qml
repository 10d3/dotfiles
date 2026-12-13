import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "modules"
import "theme"

// the real session lock. only run this deliberately (hypridle or a keybind);
// use lock-test.qml while working on the look, it can't lock you out.
//
// the WlSessionLock has to outlive the session: quickshell and Hyprland both
// read its destruction as "the lockscreen died". so we never exit, we flip
// locked back to false and stay alive for the next lock.
ShellRoot {
    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            // the surface paints behind the fading content; left at its default
            // white the lock dissolves through a white flash on every
            // lock/unlock. theme background makes it melt into the wallpaper.
            color: Theme.background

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
