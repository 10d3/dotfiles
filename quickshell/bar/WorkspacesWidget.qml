import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

// Workspace pips: active = amber pill, occupied = dot, empty = faint dot.
RowLayout {
    spacing: 5

    Repeater {
        model: 5

        delegate: Item {
            id: ws
            readonly property int  wsId:       index + 1
            readonly property bool isActive:   Hyprland.focusedWorkspace?.id === wsId
            readonly property bool isOccupied: Hyprland.workspaces.values.some(w => w.id === wsId)

            implicitWidth:  ws.isActive ? 20 : 7
            implicitHeight: 7
            Layout.alignment: Qt.AlignVCenter

            Behavior on implicitWidth { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: ws.isActive   ? Theme.accent
                     : ws.isOccupied ? Theme.muted
                     : Theme.faint
                opacity: ws.isActive ? 1 : ws.isOccupied ? 0.9 : 0.35
                Behavior on color   { ColorAnimation { duration: Theme.anim } }
                Behavior on opacity { NumberAnimation { duration: Theme.anim } }
                scale: ws.isActive ? 1.0 : (wsHover.containsMouse ? 1.2 : 1.0)
                Behavior on scale { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                id: wsHover
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace", ws.wsId.toString())
            }
        }
    }
}
