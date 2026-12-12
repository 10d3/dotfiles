import QtQuick
import "../theme"

Rectangle {
    id: root

    signal clicked()

    implicitWidth: Theme.pillHeight
    implicitHeight: Theme.pillHeight
    radius: height / 2
    color: hover.hovered ? Theme.hover : Theme.surface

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
        font.pixelSize: 20
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
