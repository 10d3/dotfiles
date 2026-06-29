import QtQuick
import Quickshell.Io

Item {
    id: root
    implicitWidth:  ico.implicitWidth + 8
    implicitHeight: 22

    signal clicked()
    property bool highlighted: false

    property bool powered: false
    property bool hasConnected: false

    Process {
        id: btProc
        command: ["bash", "-c", "if bluetoothctl show | grep -q 'Powered: yes'; then " +
            "bluetoothctl info | grep -q 'Connected: yes' && echo 'Connected' || echo 'On'; else echo 'Off'; fi"]
        stdout: SplitParser {
            onRead: function(line) {
                let status = line.trim();
                root.powered = (status !== "Off");
                root.hasConnected = (status === "Connected");
            }
        }
    }

    Timer {
        interval: 15000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: btProc.running = true
    }

    readonly property string iconName:
        !powered     ? "bluetooth_disabled" :
        hasConnected ? "bluetooth_connected" : "bluetooth"

    MatIcon {
        id: ico
        anchors.centerIn: parent
        name: root.iconName
        size: 18
        active: root.powered
        color: root.highlighted   ? Theme.accent
             : root.hasConnected  ? Theme.accent
             : root.powered       ? Theme.text
             : Theme.faint
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
