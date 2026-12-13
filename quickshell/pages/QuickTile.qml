import QtQuick
import QtQuick.Layouts
import "../theme"

// Connectivity tile: click the body to toggle on/off, the chevron to expand a
// list of networks / devices below it.
Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool available: true
    property bool expanded: false
    signal toggled
    signal expandRequested

    Layout.fillWidth: true
    implicitHeight: Theme.quickTileHeight
    radius: Theme.radiusLg
    color: !available ? Theme.elev1 : hover.containsMouse ? Theme.elev2 : Theme.elev1
    border.width: 1
    border.color: active ? Theme.accentLine : Theme.border
    opacity: available ? 1 : 0.5
    Behavior on color {
        ColorAnimation {
            duration: Theme.anim
        }
    }
    Behavior on border.color {
        ColorAnimation {
            duration: Theme.anim
        }
    }

    // Body click zone — declared before the row so the chevron sits on top.
    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.available
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.gap
        spacing: Theme.gapMd

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: root.icon
            font.family: "Material Symbols Rounded"
            font.features: ({
                    "liga": 1
                })
            font.variableAxes: ({
                    "FILL": 1
                })
            font.pixelSize: Theme.iconTileBig
            color: root.active ? Theme.accent : Theme.muted
            Behavior on color {
                ColorAnimation {
                    duration: Theme.anim
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Theme.gapXxs

            Text {
                text: root.title
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.weightDemiBold
            }

            Text {
                Layout.fillWidth: true
                text: root.subtitle
                color: Theme.softText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontCaption
                font.weight: Theme.weightRegular
                font.letterSpacing: Theme.trackingWide
                elide: Text.ElideRight
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: Theme.iconTile + Theme.gap + 2
            implicitHeight: Theme.iconTile + Theme.gap + 2
            radius: Theme.radiusSm
            visible: root.available
            color: chev.containsMouse ? Theme.hover : "transparent"
            Behavior on color {
                ColorAnimation {
                    duration: Theme.animFast
                }
            }

            Text {
                anchors.centerIn: parent
                text: "expand_more"
                font.family: "Material Symbols Rounded"
                font.features: ({
                        "liga": 1
                    })
                font.variableAxes: ({
                        "FILL": 1
                    })
                font.pixelSize: Theme.iconTile
                color: Theme.subtext
                rotation: root.expanded ? 180 : 0
                Behavior on rotation {
                    NumberAnimation {
                        duration: Theme.anim
                        easing.type: Easing.OutCubic
                    }
                }
            }

            MouseArea {
                id: chev
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expandRequested()
            }
        }
    }
}
