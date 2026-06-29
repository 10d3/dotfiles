import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io

// Bluetooth panel — lists paired devices, click to connect/disconnect.
Item {
    id: root
    signal navigate(string view)
    implicitHeight: mainLayout.implicitHeight + 2 * Theme.padLg

    property var devices: []  // [{mac, name, connected}]

    Process {
        id: btProc
        command: ["bash", "-c",
            "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do " +
            "  [ -z \"$mac\" ] && continue; " +
            "  connected=$(bluetoothctl info \"$mac\" 2>/dev/null | grep -c 'Connected: yes'); " +
            "  echo \"${mac}|${connected}|${name}\"; " +
            "done"
        ]
        property var _buf: []
        onRunningChanged: { if (running) _buf = []; }
        stdout: SplitParser {
            onRead: function(line) {
                const parts = line.trim().split("|");
                if (parts.length >= 3) {
                    btProc._buf.push({
                        mac:       parts[0],
                        connected: parts[1] === "1",
                        name:      parts.slice(2).join("|")
                    });
                }
            }
        }
        onExited: { root.devices = btProc._buf.slice(); }
    }

    Process {
        id: btActionProc
        property string action: "connect"
        property string mac:    ""
        command: ["bash", "-c", "bluetoothctl " + action + " \"" + mac + "\" 2>/dev/null"]
        onExited: btProc.running = true
    }

    Timer {
        interval: 10000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: btProc.running = true
    }

    ColumnLayout {
        id: mainLayout
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.padLg }
        spacing: Theme.gap

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gap
            PanelBackButton { onClicked: root.navigate("main") }
            MatIcon { name: "bluetooth"; size: 17; color: Theme.actionBlue }
            Text { text: "Bluetooth"; font.family: Theme.fontFamily; font.pixelSize: Theme.fontHeading; font.weight: Font.DemiBold; color: Theme.text }
            Item { Layout.fillWidth: true }
            PanelIconButton { glyph: "refresh"; onClicked: btProc.running = true }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.separator }

        ListView {
            id: devList
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, 380)
            model: root.devices
            clip: true
            spacing: 2
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Rectangle {
                width: devList.width
                height: 46
                radius: Theme.radiusSm
                property bool hovered: false
                color: modelData.connected ? Theme.actionBlueSoft
                     : hovered ? Theme.hover : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.anim } }

                RowLayout {
                    anchors { fill: parent; leftMargin: Theme.gapMd; rightMargin: Theme.gapMd }
                    spacing: Theme.gapMd

                    MatIcon {
                        name: modelData.connected ? "bluetooth_connected" : "bluetooth"
                        size: 16
                        color: modelData.connected ? Theme.actionBlue : Theme.subtext
                        Layout.alignment: Qt.AlignVCenter
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter; spacing: 0
                        Text {
                            text: modelData.name || modelData.mac
                            font.family: Theme.fontFamily; font.pixelSize: Theme.fontLabel
                            color: Theme.text; elide: Text.ElideRight; Layout.fillWidth: true
                        }
                        Text {
                            text: modelData.connected ? "Connected" : "Paired"
                            font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody
                            color: modelData.connected ? Theme.actionBlue : Theme.muted
                        }
                    }
                    Rectangle {
                        width: 26; height: 26; radius: Theme.radiusSm
                        color: hoverToggle.containsMouse ? Theme.elev3 : Theme.elev2
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                        MatIcon {
                            anchors.centerIn: parent
                            name: modelData.connected ? "link_off" : "link"
                            size: 15
                            color: modelData.connected ? Theme.danger : Theme.actionBlue
                        }
                        MouseArea {
                            id: hoverToggle
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                btActionProc.action = modelData.connected ? "disconnect" : "connect";
                                btActionProc.mac = modelData.mac;
                                btActionProc.running = true;
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onEntered: parent.hovered = true
                    onExited:  parent.hovered = false
                    propagateComposedEvents: true
                    onClicked: mouse.accepted = false
                }
            }

            Text {
                visible: root.devices.length === 0
                anchors.centerIn: parent
                text: "No paired devices.\nPair a device from your system settings first."
                horizontalAlignment: Text.AlignHCenter
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontBody
                color: Theme.muted
                lineHeight: 1.3
            }
        }
    }

    component PanelBackButton: Rectangle {
        signal clicked()
        Layout.preferredWidth: 28; Layout.preferredHeight: 28
        radius: Theme.radiusSm
        color: backHover.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        MatIcon { anchors.centerIn: parent; name: "arrow_back"; size: 17; color: Theme.subtext }
        MouseArea { id: backHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }
    component PanelIconButton: Rectangle {
        property string glyph: ""
        signal clicked()
        Layout.preferredWidth: 28; Layout.preferredHeight: 28
        radius: Theme.radiusSm
        color: iconHover.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.anim } }
        MatIcon { anchors.centerIn: parent; name: parent.glyph; size: 16; color: Theme.muted }
        MouseArea { id: iconHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }
}
