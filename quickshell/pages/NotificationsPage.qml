import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../theme"
import "../services"

ColumnLayout {
    id: root
    spacing: Theme.gap

    Text {
        text: "Notifications"
        color: Theme.text
        font.pixelSize: Theme.fontTitle
        font.family: Theme.fontFamily
        font.weight: Theme.weightMedium
        font.letterSpacing: Theme.trackingTitle
    }

    Text {
        visible: Notifications.count === 0
        text: "No notifications"
        color: Theme.softText
        font.pixelSize: Theme.fontBody
        font.family: Theme.fontFamily
    }

    Repeater {
        model: Notifications.items
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: Theme.gap

            IconImage {
                implicitSize: 24
                source: Quickshell.iconPath(modelData.appIcon, "dialog-information")
            }

            Text {
                text: modelData.appName
                color: Theme.text
                font.pixelSize: Theme.fontCaption
                font.family: Theme.fontFamily
                font.weight: Theme.weightDemiBold
                font.letterSpacing: Theme.trackingWide
                elide: Text.ElideRight
                Layout.maximumWidth: 90
            }

            Text {
                Layout.fillWidth: true
                text: modelData.summary
                color: Theme.softText
                font.pixelSize: Theme.fontBody
                font.family: Theme.fontFamily
                elide: Text.ElideRight
            }
        }
    }
}
