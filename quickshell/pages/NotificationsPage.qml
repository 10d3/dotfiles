import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import "../theme"
import "../services"

ColumnLayout {
    id: root
    spacing: Theme.gapMd

    readonly property int listCap: 460
    // The drawer sizes to the list content (capped, then it scrolls), or a fixed
    // block for the empty state.
    readonly property int contentHeight: Notifications.count > 0 ? Math.min(list.contentHeight, listCap) : 200
    implicitHeight: contentHeight

    // empty state
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.contentHeight
        visible: Notifications.count === 0

        ColumnLayout {
            anchors.centerIn: parent
            spacing: Theme.gap

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "notifications"
                color: Theme.faint
                font.family: "Material Symbols Rounded"
                font.features: ({ "liga": 1 })
                font.pixelSize: Theme.fontClock + 2
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "You're all caught up"
                color: Theme.softText
                font.pixelSize: Theme.fontBody
                font.family: Theme.fontFamily
            }
        }
    }

    // list
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: root.contentHeight
        visible: Notifications.count > 0
        clip: true
        spacing: Theme.gap
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.items

        delegate: Rectangle {
            id: card
            required property var modelData

            width: ListView.view.width
            implicitHeight: cardCol.implicitHeight + Theme.pad * 2
            radius: Theme.radiusMd
            color: cardHover.containsMouse ? Theme.elev2 : Theme.elev1
            border.width: 1
            border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.danger : Theme.border
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            // Declared first so the dismiss/action buttons above it win the click.
            MouseArea {
                id: cardHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (modelData.actions.length > 0)
                        modelData.actions[0].invoke();
                    modelData.dismiss();
                }
            }

            ColumnLayout {
                id: cardCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.pad
                spacing: Theme.gap

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.gap

                    IconImage {
                        Layout.alignment: Qt.AlignVCenter
                        implicitSize: 22
                        source: Quickshell.iconPath(modelData.appIcon, "dialog-information")
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.appName
                        color: Theme.subtext
                        font.pixelSize: Theme.fontCaption
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                        elide: Text.ElideRight
                    }

                    Text {
                        text: Notifications.relativeTime(modelData.id)
                        color: Theme.faint
                        font.pixelSize: Theme.fontCaption
                        font.family: Theme.fontFamily
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        visible: cardHover.containsMouse
                        implicitWidth: Theme.fontTitle + Theme.gap
                        implicitHeight: Theme.fontTitle + Theme.gap
                        radius: height / 2
                        color: closeHover.containsMouse ? Theme.hover : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "close"
                            color: Theme.muted
                            font.family: "Material Symbols Rounded"
                            font.features: ({ "liga": 1 })
                            font.pixelSize: Theme.fontTitle
                        }

                        MouseArea {
                            id: closeHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.dismiss()
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: modelData.summary
                    color: Theme.text
                    font.pixelSize: Theme.fontLabel
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightDemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                Text {
                    Layout.fillWidth: true
                    visible: modelData.body !== ""
                    text: modelData.body
                    color: Theme.softText
                    font.pixelSize: Theme.fontBody
                    font.family: Theme.fontFamily
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: modelData.actions.length > 0
                    spacing: Theme.gap

                    Repeater {
                        model: modelData.actions

                        delegate: Rectangle {
                            required property var modelData
                            implicitWidth: actionText.implicitWidth + Theme.padLg + Theme.gapXs
                            implicitHeight: Theme.fontTitle + Theme.pad
                            radius: Theme.radiusSm
                            color: actionHover.containsMouse ? Theme.accentSoft : Theme.elev2
                            border.width: 1
                            border.color: actionHover.containsMouse ? Theme.accentLine : Theme.border
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            Text {
                                id: actionText
                                anchors.centerIn: parent
                                text: modelData.text
                                color: Theme.accent
                                font.pixelSize: Theme.fontCaption
                                font.family: Theme.fontFamily
                                font.weight: Theme.weightMedium
                            }

                            MouseArea {
                                id: actionHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: modelData.invoke()
                            }
                        }
                    }
                }
            }
        }
    }
}
