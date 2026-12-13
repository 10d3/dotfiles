import QtQuick
import QtQuick.Layouts
import "../theme"

// Placeholder quick-settings pill — swap for volume / wifi / brightness controls.
Pill {
    RowLayout {
        spacing: 8

        Repeater {
            model: 3

            Rectangle {
                required property int index
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: 22
                implicitHeight: 22
                radius: 11
                color: index === 0 ? Theme.accent : "transparent"
                border.width: index === 0 ? 0 : 1
                border.color: Theme.muted
            }
        }
    }
}
