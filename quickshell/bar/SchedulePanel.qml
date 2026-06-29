import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Item {
    id: root
    signal navigate(string view)
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    property string currentTask: "Loading..."
    property string nextTask: "..."
    property string timeRemaining: ""
    readonly property bool swapped: currentTask.startsWith("🔄")

    Process {
        id: scheduleProc
        command: ["python3", "/home/rley/.config/quickshell/script/track-schedule.py"]
        stdout: SplitParser {
            onRead: function(line) {
                try {
                    var data = JSON.parse(line.trim());
                    root.currentTask = data.current;
                    root.nextTask = data.next;
                    root.timeRemaining = data.remaining;
                } catch(e) {}
            }
        }
        Component.onCompleted: running = true
    }
    Process { id: commandWorker; onExited: { scheduleProc.running = false; scheduleProc.running = true; } }
    Timer {
        interval: 15000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: { scheduleProc.running = false; scheduleProc.running = true; }
    }

    ColumnLayout {
        id: mainLayout
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.padLg }
        spacing: Theme.gapLg

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap
            Rectangle {
                Layout.preferredWidth: 28; Layout.preferredHeight: 28; radius: Theme.radiusSm
                color: backHover.containsMouse ? Theme.hover : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                MatIcon { anchors.centerIn: parent; name: "arrow_back"; size: 17; color: Theme.subtext }
                MouseArea { id: backHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.navigate("main") }
            }
            MatIcon { name: "event_note"; size: 17; color: Theme.accent }
            Text { text: "Schedule"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
        }

        // Current task
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            radius: Theme.radiusMd
            color: root.swapped ? Theme.accentSoft : Theme.elev1
            border.color: root.swapped ? Theme.accentLine : "transparent"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent; anchors.margins: Theme.pad; spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Rectangle { width: 7; height: 7; radius: 3.5; color: Theme.accent }
                    Text { text: root.swapped ? "SWAPPED" : "NOW"; color: Theme.accent; font.pixelSize: Theme.fontCaption; font.family: Theme.fontFamily; font.weight: Font.DemiBold; font.letterSpacing: 1.5; Layout.leftMargin: 2 }
                    Item { Layout.fillWidth: true }
                    Text { text: root.timeRemaining; color: Theme.accent; font.pixelSize: Theme.fontLabel; font.family: Theme.fontFamily; font.weight: Font.DemiBold }
                }
                Text { text: root.currentTask.replace("🔄 ", ""); color: Theme.text; font.pixelSize: Theme.fontHeading; font.family: Theme.fontFamily; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }

        // Up next
        RowLayout {
            Layout.fillWidth: true; spacing: Theme.gap
            MatIcon { name: "skip_next"; size: 16; color: Theme.muted }
            Text { text: "Up next  ·  " + root.nextTask; color: Theme.muted; font.pixelSize: Theme.fontLabel; font.family: Theme.fontFamily; elide: Text.ElideRight; Layout.fillWidth: true }
        }

        // Actions
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg
            ActionButton {
                Layout.fillWidth: true
                glyph: "swap_vert"; label: "Swap"; tint: Theme.actionBlue; soft: Theme.actionBlueSoft
                onActivated: { commandWorker.command = ["python3", "/home/rley/.config/quickshell/script/track-schedule.py", "--swap"]; commandWorker.running = true; }
            }
            ActionButton {
                Layout.fillWidth: true
                glyph: "restart_alt"; label: "Reset"; tint: Theme.danger; soft: Theme.dangerSoft
                onActivated: { commandWorker.command = ["python3", "/home/rley/.config/quickshell/script/track-schedule.py", "--clear"]; commandWorker.running = true; }
            }
        }
    }

    component ActionButton: Rectangle {
        property string glyph: ""
        property string label: ""
        property color tint: Theme.text
        property color soft: Theme.elev1
        signal activated()

        Layout.preferredHeight: 44
        radius: Theme.radiusMd
        color: abHover.containsMouse ? Qt.lighter(soft, 1.25) : soft
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        RowLayout {
            anchors.centerIn: parent; spacing: Theme.gap
            MatIcon { name: parent.parent.glyph; size: 16; color: parent.parent.tint }
            Text { text: parent.parent.label; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: parent.parent.tint }
        }
        MouseArea { id: abHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.activated() }
    }
}
