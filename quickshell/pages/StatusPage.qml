import QtQuick
import QtQuick.Layouts
import Quickshell
import "../theme"
import "../services"

ColumnLayout {
    id: root
    spacing: Theme.gapMd

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property int todayDay: clock.date.getDate()

    function dayAt(index) {
        const first = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1).getDay();
        const offset = (first + 6) % 7;
        const day = index - offset + 1;
        const days = new Date(clock.date.getFullYear(), clock.date.getMonth() + 1, 0).getDate();
        return day >= 1 && day <= days ? day : 0;
    }

    // calendar
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: calendar.implicitHeight + Theme.pad * 2
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: calendar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.pad
            spacing: Theme.gap

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: Qt.formatDate(clock.date, "MMMM yyyy")
                    color: Theme.text
                    font.pixelSize: Theme.fontSearch
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightDemiBold
                }

                Text {
                    text: "Today"
                    color: Theme.text
                    font.pixelSize: Theme.fontCaption
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightMedium
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]

                    delegate: Text {
                        required property string modelData
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.muted
                        font.pixelSize: Theme.fontSubtitle
                        font.family: Theme.fontFamily
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: Theme.gapXxs
                rowSpacing: Theme.gapXxs

                Repeater {
                    model: 42

                    delegate: Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Theme.fontGreeting + 2
                        readonly property int day: root.dayAt(index)

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radiusMd
                            color: parent.day > 0 && parent.day === root.todayDay ? Theme.accentSoft : "transparent"
                            border.width: parent.day > 0 && parent.day === root.todayDay ? 1 : 0
                            border.color: Theme.accent
                        }

                        Text {
                            anchors.centerIn: parent
                            text: parent.day > 0 ? parent.day : ""
                            color: parent.day > 0 && parent.day === root.todayDay ? Theme.text : Theme.text
                            font.pixelSize: Theme.fontSubtitle
                            font.family: Theme.fontFamily
                            font.weight: parent.day > 0 && parent.day === root.todayDay ? Theme.weightDemiBold : Theme.weightRegular
                        }
                    }
                }
            }
        }
    }

    // weather card
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: weather.implicitHeight + Theme.padLg * 2
        radius: Theme.radiusLg
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#5aa9dc"
            }
            GradientStop {
                position: 1
                color: "#2f7fbe"
            }
        }

        ColumnLayout {
            id: weather
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.padLg
            spacing: Theme.gapMd

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gapXxs

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: Weather.area
                        color: "#ffffff"
                        font.pixelSize: Theme.fontSubtitle
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                    }

                    Text {
                        text: Weather.ready ? Weather.tempC + "°" : "--°"
                        color: "#ffffff"
                        font.pixelSize: Theme.fontDisplay
                        font.family: Theme.fontFamily
                        font.weight: Font.Light
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Item {
                    Layout.fillHeight: true
                    implicitWidth: Math.max(glyphText.implicitWidth, descText.implicitWidth)

                    Text {
                        id: glyphText
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.topMargin: Math.max(0, (parent.height - glyphText.implicitHeight - descText.implicitHeight) / 4)
                        text: Weather.glyph
                        color: "#ffd54f"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: Theme.fontGreeting + 4
                        font.features: ({
                                "liga": 1
                            })
                        font.variableAxes: ({
                                "FILL": 1
                            })
                    }

                    Text {
                        id: descText
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.max(0, (parent.height - glyphText.implicitHeight - descText.implicitHeight) / 4)
                        width: Math.min(implicitWidth, 180)
                        horizontalAlignment: Text.AlignRight
                        text: Weather.description
                        color: "#ffffff"
                        font.pixelSize: Theme.fontSection
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                        elide: Text.ElideRight
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: hoursRow.implicitHeight
                visible: Weather.hours.length > 0

                Row {
                    id: hoursRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: Theme.gapXs
                    readonly property real cellWidth: (width - spacing * Math.max(0, Weather.hours.length - 1)) / Math.max(1, Weather.hours.length)

                    Repeater {
                        model: Weather.hours

                        delegate: Column {
                            required property var modelData
                            width: hoursRow.cellWidth
                            spacing: Theme.gap

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: "#d6e9f7"
                                font.pixelSize: Theme.fontSearch
                                font.family: Theme.fontFamily
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.glyph
                                color: modelData.glyph === "sunny" || modelData.glyph === "partly_cloudy_day" || modelData.glyph === "wb_twilight" ? "#ffd54f" : "#ffffff"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: Theme.fontClockSm
                                font.features: ({
                                        "liga": 1
                                    })
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.temp + "°"
                                color: "#ffffff"
                                font.pixelSize: Theme.fontSearch
                                font.family: Theme.fontFamily
                                font.weight: Theme.weightMedium
                            }
                        }
                    }
                }
            }
        }
    }

    // power mode
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: powerCol.implicitHeight + Theme.pad * 2
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: powerCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.pad
            spacing: Theme.gap

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: "Power mode"
                    color: Theme.text
                    font.pixelSize: Theme.fontHeading
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightDemiBold
                }

                Text {
                    visible: Power.available.length > 0
                    text: Power.available.length + " profiles"
                    color: Theme.muted
                    font.pixelSize: Theme.fontCaption
                    font.family: Theme.fontFamily
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gap

                Repeater {
                    model: [
                        {
                            label: "Performance",
                            icon: "rocket_launch",
                            mode: "performance"
                        },
                        {
                            label: "Balanced",
                            icon: "balance",
                            mode: "balanced"
                        },
                        {
                            label: "Power saver",
                            icon: "eco",
                            mode: "power-saver"
                        }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool current: Power.profile === modelData.mode
                        // Performance is not offered on every device; grey it out otherwise.
                        readonly property bool usable: modelData.mode !== "performance" || Power.available.indexOf("performance") !== -1

                        Layout.fillWidth: true
                        implicitHeight: Theme.powerTileHeight
                        radius: Theme.radiusMd
                        color: current ? Theme.accentSoft : hover.containsMouse ? Theme.hover : Theme.elev2
                        border.width: 1
                        border.color: current ? Theme.accentLine : Theme.border
                        opacity: usable ? 1 : 0.4
                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animFast
                            }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: Theme.gapXs

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.icon
                                color: current ? Theme.accent : Theme.subtext
                                font.family: "Material Symbols Rounded"
                                font.features: ({
                                        "liga": 1
                                    })
                                font.variableAxes: ({
                                        "FILL": 1
                                    })
                                font.pixelSize: Theme.iconLauncher
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.label
                                color: current ? Theme.accent : Theme.subtext
                                font.pixelSize: Theme.fontCaption
                                font.family: Theme.fontFamily
                                font.weight: current ? Theme.weightDemiBold : Theme.weightMedium
                            }
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: usable
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Power.setProfile(modelData.mode)
                        }
                    }
                }
            }
        }
    }
}
