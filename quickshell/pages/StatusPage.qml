import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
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
    readonly property bool powerSaver: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property string profileLabel: powerSaver ? "Power saver" : PowerProfiles.profile === PowerProfile.Performance ? "Performance" : "Balanced"

    function dayAt(index) {
        const first = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1).getDay();
        const offset = (first + 6) % 7;
        const day = index - offset + 1;
        const days = new Date(clock.date.getFullYear(), clock.date.getMonth() + 1, 0).getDate();
        return day >= 1 && day <= days ? day : 0;
    }

    function togglePowerSaver() {
        PowerProfiles.profile = powerSaver ? PowerProfile.Balanced : PowerProfile.PowerSaver;
    }

    // calendar
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: calendar.implicitHeight + 24
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: calendar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 8

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: Qt.formatDate(clock.date, "MMMM yyyy")
                    color: Theme.text
                    font.pixelSize: 18
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightDemiBold
                }

                Text {
                    text: "Today"
                    color: Theme.accentText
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
                        font.pixelSize: 16
                        font.family: Theme.fontFamily
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 2
                rowSpacing: 3

                Repeater {
                    model: 42

                    delegate: Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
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
                            color: parent.day > 0 && parent.day === root.todayDay ? Theme.accentText : Theme.text
                            font.pixelSize: 16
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
        implicitHeight: weather.implicitHeight + 32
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
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 2

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: Weather.area
                        color: "#ffffff"
                        font.pixelSize: 16
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                    }

                    Text {
                        text: Weather.ready ? Weather.tempC + "°" : "--°"
                        color: "#ffffff"
                        font.pixelSize: 64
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
                        font.pixelSize: 28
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
                        font.pixelSize: 20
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
                    spacing: 4
                    readonly property real cellWidth: (width - spacing * Math.max(0, Weather.hours.length - 1)) / Math.max(1, Weather.hours.length)

                    Repeater {
                        model: Weather.hours

                        delegate: Column {
                            required property var modelData
                            width: hoursRow.cellWidth
                            spacing: 6

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: "#d6e9f7"
                                font.pixelSize: 18
                                font.family: Theme.fontFamily
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.glyph
                                color: modelData.glyph === "sunny" || modelData.glyph === "partly_cloudy_day" || modelData.glyph === "wb_twilight" ? "#ffd54f" : "#ffffff"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 32
                                font.features: ({
                                        "liga": 1
                                    })
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.temp + "°"
                                color: "#ffffff"
                                font.pixelSize: 18
                                font.family: Theme.fontFamily
                                font.weight: Theme.weightMedium
                            }
                        }
                    }
                }
            }
        }
    }

    // battery saver toggle
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 64
        radius: Theme.radiusLg
        color: Theme.elev1
        border.width: 1
        border.color: Theme.border

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: "battery_charging_full"
                color: Theme.accent
                font.family: "Material Symbols Rounded"
                font.pixelSize: 24
                font.features: ({
                        "liga": 1
                    })
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                Text {
                    text: "Battery saver"
                    color: Theme.text
                    font.pixelSize: Theme.fontHeading
                    font.family: Theme.fontFamily
                    font.weight: Theme.weightMedium
                }

                Text {
                    text: root.profileLabel + " profile"
                    color: Theme.muted
                    font.pixelSize: Theme.fontCaption
                    font.family: Theme.fontFamily
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: 44
                implicitHeight: 24
                radius: 12
                color: root.powerSaver ? Theme.accent : Theme.track

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animFast
                    }
                }

                Rectangle {
                    width: 20
                    height: 20
                    radius: 10
                    y: 2
                    x: root.powerSaver ? parent.width - width - 2 : 2
                    color: root.powerSaver ? Theme.accentText : Theme.muted

                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.togglePowerSaver()
        }
    }
}
