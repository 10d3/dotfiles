import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "modules"
import "services"
import "theme"

ShellRoot {
    PanelWindow {
        id: panel
        property bool notifOpen: false
        property bool statusOpen: false

        function openPage(page) {
            statusOpen = false;
            if (notifOpen && notifPill.page === page) {
                notifOpen = false;
                return;
            }
            notifPill.page = page;
            notifOpen = true;
            Qt.callLater(() => {
                if (notifPill.focusContent) {
                    notifPill.focusContent();
                }
                if (page === "launcher") {
                    panel.moveCursorIntoLauncher();
                }
            });
        }

        // Layer-shell windows cannot claim the pointer, so ask the compositor
        // to put it inside the launcher. Keeps hover/scroll working immediately.
        function moveCursorIntoLauncher() {
            if (!panel.screen || notifPill.width <= 0 || notifPill.height <= 0)
                return;

            const px = Math.round(panel.screen.x + panel.margins.left + notifPill.x + notifPill.width / 2);
            const py = Math.round(panel.screen.y + panel.screen.height - panel.margins.bottom - panel.height + notifPill.y + notifPill.height / 2);

            Quickshell.execDetached(["hyprctl", "eval",
                "hl.dispatch(hl.dsp.cursor.move({x=" + px + ", y=" + py + "}))"]);
        }

        function toggleStatus() {
            if (statusOpen) {
                statusOpen = false;
                return;
            }
            notifOpen = false;
            statusOpen = true;
        }

        // Global Super+D target: `quickshell ipc call launcher toggle`
        IpcHandler {
            target: "launcher"
            function toggle(): void {
                panel.openPage("launcher");
            }
        }

        // Global Super+N target: `quickshell ipc call notifications toggle`
        IpcHandler {
            target: "notifications"
            function toggle(): void {
                panel.openPage("notifications");
            }
        }

        // `quickshell ipc call status toggle` for the right-hand status panel
        IpcHandler {
            target: "status"
            function toggle(): void {
                panel.toggleStatus();
            }
        }

        // Global Super+Shift+P target: `quickshell ipc call profiles toggle`
        IpcHandler {
            target: "profiles"
            function toggle(): void {
                panel.openPage("profiles");
            }
        }

        // Fixed window: the pill grows inside it, so nothing ever resizes/moves.
        implicitHeight: Theme.windowHeight
        // Reserve the bar only; the drawer overlays windows instead of pushing them.
        exclusiveZone: Theme.barExclusiveZone

        anchors {
            bottom: true
            left: true
            right: true
        }
        margins {
            bottom: Theme.barMarginBottom
            left: Theme.barMarginX
            right: Theme.barMarginX
        }
        color: "transparent" // the window is invisible; only the pills draw

        // Ask the compositor to blur behind the pills. Hyprland won't blur this
        // layer surface from a layer rule, so the client requests it over
        // ext-background-effect-v1 and hands over the pill rectangles. Needs no
        // Hyprland-side config: only the pills opt in, and blur strength is the
        // compositor's own setting.
        Region {
            id: pillBlurRegion
            Region { item: archButton; radius: Math.min(archButton.height / 2, Theme.radiusPill) }
            Region { item: notifPill; radius: panel.notifOpen ? Theme.radiusXl : Math.min(notifPill.height / 2, Theme.radiusPill) }
            Region { item: statusPill; radius: panel.statusOpen ? Theme.radiusXl : Math.min(statusPill.height / 2, Theme.radiusPill) }
        }

        BackgroundEffect.blurRegion: Theme.qmlBlur ? pillBlurRegion : null

        // Closed: only the bar row takes input. Open: the whole surface does,
        // so a click outside the pill can close it.
        mask: panel.notifOpen || panel.statusOpen ? null : barMask
        // Grab the keyboard while the launcher or profile picker is open so typing lands in its search field.
        // Do not set `focusable` too: it forces OnDemand, which waits for a click.
        WlrLayershell.keyboardFocus: panel.notifOpen && (notifPill.page === "launcher" || notifPill.page === "profiles")
            ? WlrKeyboardFocus.Exclusive
            : WlrKeyboardFocus.None

        onNotifOpenChanged: {
            if (notifOpen) {
                Qt.callLater(() => {
                    if (notifPill.focusContent) {
                        notifPill.focusContent();
                    }
                });
            }
        }

        Region {
            id: barMask
            x: 0
            y: panel.implicitHeight - Theme.barRowHeight
            width: panel.width
            height: Theme.barRowHeight
        }

        MouseArea {
            anchors.fill: parent
            enabled: panel.notifOpen || panel.statusOpen
            onClicked: {
                panel.notifOpen = false;
                panel.statusOpen = false;
            }
        }

        RowLayout {
            id: barRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Theme.barRowHeight
            spacing: Theme.gapMd

            ArchButton {
                id: archButton
                Layout.alignment: Qt.AlignVCenter
                onClicked: panel.openPage("launcher")
            }

            // StatusPill {}

            // Slot keeps the layout spacing; the real pill is drawn above it.
            Item {
                id: notifSlot
                Layout.preferredWidth: Theme.barSlotWidth
                Layout.preferredHeight: Theme.pillHeight
            }

            // spacer that pushes the right-hand pills over
            Item {
                Layout.fillWidth: true
            }

            // DockPill {}
            // QuickSettingsPill {}
        }

        NotificationPill {
            id: notifPill
            open: panel.notifOpen
            x: notifSlot.x
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.barMarginBottom
            onClicked: panel.openPage(Notifications.count > 0 ? "notifications" : "palette")
            onCloseRequested: panel.notifOpen = false
        }

        StatusPill {
            id: statusPill
            open: panel.statusOpen
            x: panel.width - width
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.barMarginBottom
            onClicked: panel.toggleStatus()
        }
    }
}
