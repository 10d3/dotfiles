import QtQuick

// Floating pill surface. Content (default property) is centered inside.
// Colors come from the wallust-driven Theme singleton (same module).
Rectangle {
    id: root
    default property alias content: inner.data

    implicitHeight: 46
    implicitWidth: inner.implicitWidth + 24
    radius: height / 2

    color: Theme.surface
    border.width: 0

    Item {
        id: inner
        anchors.centerIn: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }
}
