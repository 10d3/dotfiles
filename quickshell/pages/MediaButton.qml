import QtQuick
import "../theme"

Rectangle {
    id: button
    property string icon: ""
    property bool primary: false
    property color accentColor: Theme.text // hover tint
    signal activated

    implicitWidth: primary ? Theme.iconMediaPrimary : Theme.iconMedia
    implicitHeight: primary ? Theme.iconMediaPrimary : Theme.iconMedia
    radius: Math.min(width / 2, Theme.radiusPill)

    color: primary ? (hover.containsMouse ? Theme.accent : Theme.accentSoft) : (hover.containsMouse ? Qt.alpha(button.accentColor, 0.16) : "transparent")

    opacity: enabled ? 1 : 0.35
    scale: hover.pressed ? 0.92 : (hover.containsMouse ? 1.06 : 1.0)

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.animFast
            easing.type: Easing.OutCubic
        }
    }

    Text {
        anchors.centerIn: parent
        text: button.icon
        font.family: "Phosphor-Fill"
        font.features: ({
                "liga": 1
            })
        font.pixelSize: button.primary ? Theme.fontGreeting : Theme.iconLauncher

        color: button.primary ? (hover.containsMouse ? Theme.accentText : Theme.accent) : (hover.containsMouse ? button.accentColor : Theme.subtext)

        Behavior on color {
            ColorAnimation {
                duration: Theme.animFast
            }
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        enabled: button.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: button.activated()
    }
}
