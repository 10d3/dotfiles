import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: root
    implicitWidth:  ico.implicitWidth + 8
    implicitHeight: 22

    signal clicked()
    property bool highlighted: false

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [ Pipewire.defaultAudioSink ] : []
    }

    readonly property PwNode sink:   Pipewire.defaultAudioSink
    readonly property bool   muted:  sink?.audio.muted  ?? false
    readonly property real   volume: sink?.audio.volume ?? 0.0

    readonly property string iconName: {
        if (muted || !sink) return "volume_off";
        if (volume < 0.34)  return "volume_down";
        return "volume_up";
    }

    MatIcon {
        id: ico
        anchors.centerIn: parent
        name: root.iconName
        size: 18
        active: !root.muted && !!root.sink
        color: root.highlighted          ? Theme.accent
             : (root.muted || !root.sink) ? Theme.faint
             : Theme.text
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: (event) => {
            if (!root.sink) return;
            const d = event.angleDelta.y > 0 ? 0.03 : -0.03;
            root.sink.audio.volume = Math.max(0.0, Math.min(1.5, root.volume + d));
        }
    }
}
