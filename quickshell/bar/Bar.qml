import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    required property var screen
    screen: root.screen

    property bool isExpanded: false
    property string currentView: "main"

    readonly property int pillH:     34
    readonly property int topMargin: 8
    
    // Dynamic width calculation
    readonly property int pillContentWidth: pillLayout.implicitWidth + 2 * Theme.padLg
    readonly property int expandedWidth: Math.max(460, pillContentWidth)
    
    // Smooth width property
    property int currentContainerWidth: pillContentWidth
    Behavior on currentContainerWidth { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }
    


    property int currentPanelHeight: 550
    property bool _animateHeight: true

    function _updatePanelHeight() {
        if (panelLoader.item && panelLoader.item.implicitHeight > 0) {
            let maxH = root.screen.height - root.pillH - 64;
            root.currentPanelHeight = Math.min(panelLoader.item.implicitHeight, maxH);
        }
    }

    Connections {
        target: panelLoader.item
        function onImplicitHeightChanged() {
            root._updatePanelHeight();
        }
    }

    Connections {
        target: panelLoader
        function onItemChanged() {
            if (!root.isExpanded) return;
            // Snap instantly when swapping views (no animation)
            root._animateHeight = false;
            root._updatePanelHeight();
            _reEnableAnim.restart();
        }
    }

    Timer {
        id: _reEnableAnim
        interval: 50
        onTriggered: root._animateHeight = true;
    }

    onIsExpandedChanged: {
        currentContainerWidth = isExpanded ? expandedWidth : pillContentWidth;
        if (!isExpanded) {
            // Unload after animation finishes to prevent visual glitches
            unloadTimer.restart();
        } else {
            unloadTimer.stop();
            _updatePanelHeight();
        }
    }

    Timer {
        id: unloadTimer
        interval: Theme.animSlow
        onTriggered: { if (!root.isExpanded) root.currentView = ""; }
    }

    // Window grows with the container
    implicitHeight: root.topMargin + container.height + 16

    // ── Pomodoro global state ────────────────────────────────────────────────
    property int  pomoTimeRemaining: 25 * 60
    property bool pomoIsRunning: false
    property bool pomoIsStopwatch: false
    property int  pomoStopwatchTime: 0
    property bool pomoIsActive: pomoIsRunning
        || (!pomoIsStopwatch && pomoTimeRemaining < 25*60)
        || (pomoIsStopwatch && pomoStopwatchTime > 0)

    Process {
        id: pomoNotifProc
        command: ["bash", "-c", "notify-send 'Focus Timer' 'Time is up! Take a break.' -u critical -i timer && paplay /usr/share/sounds/freedesktop/stereo/complete.oga &"]
    }

    Timer {
        interval: 1000; repeat: true; running: root.pomoIsRunning
        onTriggered: {
            if (root.pomoIsStopwatch) root.pomoStopwatchTime += 1;
            else if (root.pomoTimeRemaining > 0) root.pomoTimeRemaining -= 1;
            else {
                root.pomoIsRunning = false;
                pomoNotifProc.running = true;
            }
        }
    }

    // ── Media global state (driven by MediaPlayerWidget, no extra polling) ───
    // mediaIsPlaying is updated by the Loader's item once it's loaded.
    property bool mediaIsPlaying: false

    anchors { top: true; left: true; right: true }
    color: "transparent"

    WlrLayershell.namespace:     "quickshell:bar"
    WlrLayershell.layer:         WlrLayer.Top
    WlrLayershell.exclusiveZone: topMargin + pillH + 4
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Close on backdrop click
    MouseArea {
        anchors.fill: parent
        enabled: root.isExpanded
        onClicked: { root.isExpanded = false; root.currentView = "main"; }
        z: 0
    }

    // ── Layered shadow ───────────────────────────────────────────────────────
    Rectangle {
        width:  container.width + 8
        height: container.height + 8
        radius: Theme.radiusLg + 6
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.topMargin + 10
        color: Qt.rgba(0, 0, 0, 0.20)
        opacity: root.isExpanded ? 0.8 : 0.3
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }
        z: 1
    }
    Rectangle {
        width:  container.width
        height: container.height
        radius: Theme.radiusLg + 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.topMargin + 4
        color: Theme.shadow
        opacity: root.isExpanded ? 0.7 : 0.5
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }
        z: 1
    }

    // ── Unified container ────────────────────────────────────────────────────
    Rectangle {
        id: container
        width:  root.currentContainerWidth
        radius: Theme.radiusLg
        clip:   true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.topMargin
        color: Theme.background
        z: 2

        height: root.isExpanded ? root.pillH + 1 + root.currentPanelHeight : root.pillH
        Behavior on height { enabled: root._animateHeight; NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }
        Behavior on width  { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }

        // Hairline border
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.color: root.isExpanded ? Qt.rgba(1,1,1,0.10) : Theme.border
            border.width: 1
            Behavior on border.color { ColorAnimation { duration: Theme.anim } }
            z: 10
        }

        // ── Pill row ───────────────────────────────────────────────────────
        Item {
            id: pillRow
            width: parent.width
            height: root.pillH

            RowLayout {
                id: pillLayout
                anchors.centerIn: parent
                spacing: Theme.padLg

                // Left: workspaces + pomodoro chip
                RowLayout {
                    spacing: 10
                    Layout.alignment: Qt.AlignVCenter
                    WorkspacesWidget { Layout.alignment: Qt.AlignVCenter }

                    Rectangle {
                        width: 1; height: 12; color: Theme.separator
                        Layout.alignment: Qt.AlignVCenter
                        visible: root.pomoIsActive
                    }
                    RowLayout {
                        spacing: 5; visible: root.pomoIsActive
                        Layout.alignment: Qt.AlignVCenter
                        MatIcon { name: "timer"; size: 15; color: Theme.accent }
                        Text {
                            text: {
                                let t = root.pomoIsStopwatch ? root.pomoStopwatchTime : root.pomoTimeRemaining;
                                let m = Math.floor(t / 60); let s = t % 60;
                                return (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
                            }
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontLabel
                            font.weight: Font.DemiBold
                            color: Theme.text
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: { root.isExpanded = true; root.currentView = "pomodoro"; }
                        }
                    }

                    Rectangle {
                        width: 1; height: 12; color: Theme.separator
                        Layout.alignment: Qt.AlignVCenter
                        visible: root.mediaIsPlaying
                    }
                    RowLayout {
                        spacing: 5; visible: root.mediaIsPlaying
                        Layout.alignment: Qt.AlignVCenter
                        MatIcon { name: "graphic_eq"; size: 15; color: Theme.accent }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: { root.isExpanded = true; root.currentView = "main"; }
                        }
                    }
                }

                // Right: status icons
                RowLayout {
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    WifiWidget {
                        Layout.alignment: Qt.AlignVCenter
                        highlighted: root.isExpanded && root.currentView === "main"
                        onClicked: { root.isExpanded = !root.isExpanded; root.currentView = "main"; }
                    }
                    // BluetoothWidget {
                    //     Layout.alignment: Qt.AlignVCenter
                    //     highlighted: root.isExpanded && root.currentView === "main"
                    //     onClicked: { root.isExpanded = !root.isExpanded; root.currentView = "main"; }
                    // }
                    VolumeWidget {
                        Layout.alignment: Qt.AlignVCenter
                        highlighted: root.isExpanded && root.currentView === "main"
                        onClicked: { root.isExpanded = !root.isExpanded; root.currentView = "main"; }
                    }
                    BatteryWidget {
                        Layout.alignment: Qt.AlignVCenter
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.isExpanded = !root.isExpanded; root.currentView = "main"; }
                        }
                    }
                }
            }
        }

        // Separator
        Rectangle {
            anchors.top: pillRow.bottom
            width: parent.width
            height: 1
            color: Qt.rgba(1,1,1,0.04)
            opacity: root.isExpanded ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.anim } }
        }

        // ── Panel area ───────────────────────────────────────────────────────
        Item {
            anchors.top: pillRow.bottom
            anchors.topMargin: 1
            width: parent.width
            height: root.currentPanelHeight
            opacity: root.isExpanded ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.anim } }

            Loader {
                id: panelLoader
                anchors.fill: parent
                source: root.currentView === ""         ? "" :
                        root.currentView === "wifi"     ? "WifiPanel.qml" :
                        root.currentView === "bt"       ? "BluetoothPanel.qml" :
                        root.currentView === "schedule" ? "SchedulePanel.qml" :
                        root.currentView === "pomodoro" ? "PomodoroPanel.qml" :
                        "MainPanelView.qml"
            }

            Connections {
                target: panelLoader.item
                function onNavigate(view) { root.currentView = view; }
                function onMediaPlayingChanged(playing) { root.mediaIsPlaying = playing; }
            }
            // Sync on load too
            Binding { target: root; property: "mediaIsPlaying"; value: panelLoader.item ? panelLoader.item.mediaPlaying : false }
        }
    }
}
