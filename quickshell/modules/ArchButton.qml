import QtQuick
import "../theme"

Rectangle {
    id: root

    signal clicked()

    implicitWidth: Theme.pillHeight
    implicitHeight: Theme.pillHeight
    radius: Math.min(height / 2, Theme.radiusPill)
    color: hover.hovered ? Theme.hover : Theme.backgroundTranslucent
    border.width: 1
    border.color: Theme.border

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Text {
        anchors.centerIn: parent
        text: "\uf303"
        color: Theme.text
        font.family: Theme.fontMono
        font.pixelSize: Theme.iconLauncher
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
