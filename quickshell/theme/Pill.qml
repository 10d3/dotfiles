import QtQuick

// Floating pill surface. Content (default property) is centered inside.
// Colors come from the wallust-driven Theme singleton (same module).
Rectangle {
    id: root
    default property alias content: inner.data

    implicitHeight: Theme.pillHeight
    implicitWidth: inner.implicitWidth + Theme.pad * 2
    radius: Math.min(height / 2, Theme.radiusPill)

    color: Theme.backgroundTranslucent
    border.width: 0
    // border.color: Theme.border

    Item {
        id: inner
        anchors.centerIn: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }
}
