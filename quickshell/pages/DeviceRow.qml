import QtQuick
import QtQuick.Layouts
import "../theme"

// A single row in the Wi-Fi / Bluetooth list. Click to connect, disconnect or
// pair depending on the device state.
Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    signal clicked()

    implicitHeight: Theme.deviceRowHeight
    radius: Theme.radiusSm
    color: active ? Theme.accentSoft : hover.containsMouse ? Theme.elev2 : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.anim } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.pad
        spacing: Theme.gapMd

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: root.icon
            font.family: "Material Symbols Rounded"
            font.features: ({ "liga": 1 })
            font.variableAxes: ({ "FILL": 1 })
            font.pixelSize: Theme.iconTile
            color: root.active ? Theme.accent : Theme.muted
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Theme.gapXxs

            Text {
                Layout.fillWidth: true
                text: root.title
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.weightMedium
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: root.subtitle !== ""
                text: root.subtitle
                color: root.active ? Theme.accent : Theme.softText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontCaption
                font.weight: Theme.weightRegular
                font.letterSpacing: Theme.trackingWide
                elide: Text.ElideRight
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            visible: root.active
            text: "check"
            font.family: "Material Symbols Rounded"
            font.features: ({ "liga": 1 })
            font.variableAxes: ({ "FILL": 1 })
            font.pixelSize: Theme.iconTile
            color: Theme.accent
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
