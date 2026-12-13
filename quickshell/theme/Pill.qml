import QtQuick

// Floating pill surface. Content (default property) is centered inside.
// Colors come from the wallust-driven Theme singleton (same module).
Rectangle {
    id: root
    default property alias content: inner.data

    implicitHeight: 46
    implicitWidth: inner.implicitWidth + 24
    radius: height / 2

    color: Theme.backgroundTranslucent
    border.width: 1
    border.color: Theme.border

    Item {
        id: inner
        anchors.centerIn: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }
}
