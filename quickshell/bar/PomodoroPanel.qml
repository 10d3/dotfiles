import QtQuick
import QtQuick.Layouts

Item {
    id: panelRoot
    signal navigate(string view)
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    function fmt(seconds) {
        let m = Math.floor(seconds / 60);
        let s = seconds % 60;
        return (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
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
                MouseArea { id: backHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: panelRoot.navigate("main") }
            }
            MatIcon { name: "timer"; size: 17; color: Theme.accent }
            Text { text: "Focus Timer"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
        }

        // Timer display
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 150
            radius: Theme.radiusLg
            color: root.pomoIsRunning ? Theme.accentSoft : Theme.elev1
            border.color: root.pomoIsRunning ? Theme.accentLine : "transparent"
            border.width: 1
            Behavior on color { ColorAnimation { duration: Theme.anim } }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 4
                Text {
                    text: root.pomoIsStopwatch ? "STOPWATCH" : "TIMER"
                    font.family: Theme.fontFamily; font.pixelSize: Theme.fontCaption; font.weight: Font.DemiBold; font.letterSpacing: 2
                    color: root.pomoIsRunning ? Theme.accent : Theme.muted
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: panelRoot.fmt(root.pomoIsStopwatch ? root.pomoStopwatchTime : root.pomoTimeRemaining)
                    font.family: Theme.fontFamily; font.pixelSize: Theme.fontTimer; font.weight: Font.Bold
                    color: Theme.text
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Presets
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg
            Pill { Layout.fillWidth: true; text: "25m"; selected: !root.pomoIsStopwatch && root.pomoTimeRemaining === 25*60; onClicked: { root.pomoIsStopwatch = false; root.pomoIsRunning = false; root.pomoTimeRemaining = 25*60; } }
            Pill { Layout.fillWidth: true; text: "5m";  selected: !root.pomoIsStopwatch && root.pomoTimeRemaining === 5*60;  onClicked: { root.pomoIsStopwatch = false; root.pomoIsRunning = false; root.pomoTimeRemaining = 5*60; } }
            Pill { Layout.fillWidth: true; text: "Stopwatch"; selected: root.pomoIsStopwatch; onClicked: { root.pomoIsStopwatch = true; root.pomoIsRunning = false; root.pomoStopwatchTime = 0; } }
        }

        // Controls
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapLg

            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 48; radius: Theme.radiusMd
                color: root.pomoIsRunning ? Theme.dangerSoft : Theme.goodSoft
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                RowLayout {
                    anchors.centerIn: parent; spacing: 6
                    MatIcon { name: root.pomoIsRunning ? "pause" : "play_arrow"; size: 20; color: root.pomoIsRunning ? Theme.danger : Theme.good }
                    Text { text: root.pomoIsRunning ? "Pause" : "Start"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; color: root.pomoIsRunning ? Theme.danger : Theme.good }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pomoIsRunning = !root.pomoIsRunning }
            }

            Rectangle {
                Layout.preferredWidth: 48; Layout.preferredHeight: 48; radius: Theme.radiusMd
                color: resetHover.containsMouse ? Theme.elev3 : Theme.elev2
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                MatIcon { anchors.centerIn: parent; name: "replay"; size: 20; color: Theme.subtext }
                MouseArea {
                    id: resetHover
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.pomoIsRunning = false;
                        root.pomoStopwatchTime = 0;
                        if (!root.pomoIsStopwatch)
                            root.pomoTimeRemaining = (root.pomoTimeRemaining < 10*60) ? 5*60 : 25*60;
                    }
                }
            }
        }
    }

    component Pill: Rectangle {
        property string text: ""
        property bool selected: false
        signal clicked()
        Layout.preferredHeight: 40
        radius: Theme.radiusSm
        color: parent.selected ? Theme.accent : Theme.elev2
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        Text { anchors.centerIn: parent; text: parent.text; font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel; font.weight: Font.DemiBold; color: parent.selected ? Theme.accentText : Theme.text }
        MouseArea { id: pillHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }
}
