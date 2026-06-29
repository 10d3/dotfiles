import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Item {
    id: root
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    property int maxBr: 100
    property int curBr: 100
    property real volume: maxBr > 0 ? (curBr / maxBr) : 0
    property int pct: Math.round(volume * 100)

    Process { id: getMax; command: ["brightnessctl", "m"]; stdout: SplitParser { onRead: (line) => { root.maxBr = parseInt(line.trim()) || 100; } } Component.onCompleted: running = true }
    Process { id: getCur; command: ["brightnessctl", "g"]; stdout: SplitParser { onRead: (line) => { root.curBr = parseInt(line.trim()) || 100; } } Component.onCompleted: running = true }
    Process { id: setProc; property int target: 100; command: ["bash", "-c", "brightnessctl s " + target + " >/dev/null"] }
    Timer { interval: 2000; repeat: true; running: true; triggeredOnStart: true; onTriggered: getCur.running = true }

    ColumnLayout {
        id: mainLayout
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.padLg }
        spacing: Theme.gapLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap
            MatIcon { name: "light_mode"; size: 17; color: Theme.accent }
            Text { text: "Brightness"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.separator }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg

            Rectangle {
                Layout.preferredWidth: 36; Layout.preferredHeight: 36
                radius: Theme.radiusSm
                color: Theme.elev2
                MatIcon { anchors.centerIn: parent; name: "light_mode"; size: 18; color: Theme.accent }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                Layout.alignment: Qt.AlignVCenter
                Rectangle {
                    id: track
                    width: parent.width; height: 5
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 2.5
                    color: Theme.track
                    Rectangle {
                        width: Math.max(height, track.width * root.volume); height: parent.height
                        radius: parent.radius
                        color: Theme.accent
                        Behavior on width { NumberAnimation { duration: Theme.anim } }
                    }
                    Rectangle {
                        x: Math.min(track.width - width, track.width * root.volume - width / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        width: 13; height: 13; radius: 6.5
                        color: Theme.text
                        border.color: Theme.background; border.width: 2
                        Behavior on x { NumberAnimation { duration: Theme.anim } }
                    }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onPressed: (e) => { const v = Math.max(0, Math.min(1.0, e.x / track.width)); setProc.target = Math.round(v * root.maxBr); root.curBr = setProc.target; setProc.running = true; }
                    onPositionChanged: (e) => { if (pressed) { const v = Math.max(0, Math.min(1.0, e.x / track.width)); setProc.target = Math.round(v * root.maxBr); root.curBr = setProc.target; setProc.running = true; } }
                    onWheel: (e) => { const d = e.angleDelta.y > 0 ? 0.05 : -0.05; const v = Math.max(0, Math.min(1.0, root.volume + d)); setProc.target = Math.round(v * root.maxBr); root.curBr = setProc.target; setProc.running = true; }
                }
            }

            Text { text: root.pct + "%"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel; color: Theme.muted; Layout.alignment: Qt.AlignVCenter; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight }
        }
    }
}
