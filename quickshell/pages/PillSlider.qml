import QtQuick
import QtQuick.Layouts
import "../theme"

// Icon + horizontal slider used for volume and brightness. `value` is 0..1.
// `pressed` is true while the user is dragging (used to throttle backends).
RowLayout {
    id: root
    property string icon: ""
    property real value: 0
    property bool iconClickable: false
    readonly property alias pressed: drag.pressed
    signal moved(real v)
    signal iconClicked()

    Layout.fillWidth: true
    spacing: Theme.gapMd

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.icon
        font.family: "Material Symbols Rounded"
        font.features: ({ "liga": 1 })
        font.variableAxes: ({ "FILL": 1 })
        font.pixelSize: Theme.iconTile
        color: iconHover.containsMouse && root.iconClickable ? Theme.text : Theme.muted
        Behavior on color { ColorAnimation { duration: Theme.animFast } }

        MouseArea {
            id: iconHover
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            enabled: root.iconClickable
            cursorShape: root.iconClickable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.iconClicked()
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 24
        Layout.alignment: Qt.AlignVCenter

        readonly property real frac: Math.max(0, Math.min(1, root.value))

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: Math.max(4, Theme.gapXs + 2)
            radius: height / 2
            color: Theme.track

            Rectangle {
                width: Math.max(height, track.width * parent.parent.frac)
                height: parent.height
                radius: parent.radius
                color: Theme.accent
                Behavior on width { NumberAnimation { duration: root.pressed ? 0 : Theme.animFast } }
            }
        }

        Rectangle {
            width: Theme.fontTitle
            height: Theme.fontTitle
            radius: height / 2
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(track.width - width, track.width * parent.frac - width / 2))
            color: Theme.text
            border.width: 2
            border.color: Theme.background
            Behavior on x { NumberAnimation { duration: root.pressed ? 0 : Theme.animFast } }
        }

        MouseArea {
            id: drag
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            function apply(e) {
                root.moved(Math.max(0, Math.min(1, e.x / track.width)));
            }

            onPressed: (e) => apply(e)
            onPositionChanged: (e) => {
                if (pressed)
                    apply(e);
            }
            onWheel: (e) => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }
}
