import QtQuick

// Clock widget — JetBrains Mono, white, HH:MM
Item {
    id: root
    implicitWidth:  label.implicitWidth
    implicitHeight: label.implicitHeight

    property string timeStr: Qt.formatTime(new Date(), "hh:mm")

    Timer {
        interval: 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.timeStr = Qt.formatTime(new Date(), "hh:mm")
    }

    Text {
        id: label
        text: root.timeStr
        font.pixelSize: 17
        font.family: "JetBrains Mono"
        font.weight: Font.Bold
        font.letterSpacing: 1
        color: "#cdd6f4"
    }
}
