import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../theme"
import "../services"
import "../pages"

Item {
    id: root

    property bool open: false
    signal clicked

    width: Math.ceil(barContent.implicitWidth + Theme.pad * 2)
    readonly property int maxExpandedHeight: Theme.statusMaxHeight
    readonly property int expandedHeight: Math.min(maxExpandedHeight, Theme.pillHeight + Theme.padLg * 2 + statusBody.implicitHeight)
    height: open ? expandedHeight : Theme.pillHeight
    clip: true

    // battery
    property var battery: UPower.displayDevice
    property int pct: Math.round((battery ? battery.percentage : 0) * 100)
    property bool plugged: battery ? (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.PendingCharge || battery.state === UPowerDeviceState.FullyCharged) : false
    property color levelColor: pct <= 20 ? Theme.danger : (pct <= 40 ? Theme.warn : Theme.text)

    // cpu / ram / gpu readings
    property int cpuPct: 0
    property int ramPct: 0
    property int gpuPct: 0
    property real _prevIdle: 0
    property real _prevTotal: 0

    FileView {
        id: cpuFile
        path: "/proc/stat"
        onLoaded: {
            const parts = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = parts[3] + (parts[4] || 0);
            const total = parts.reduce((a, b) => a + b, 0);

            if (root._prevTotal > 0 && total > root._prevTotal) {
                root.cpuPct = Math.round((1 - (idle - root._prevIdle) / (total - root._prevTotal)) * 100);
            }
            root._prevIdle = idle;
            root._prevTotal = total;
        }
    }

    FileView {
        id: ramFile
        path: "/proc/meminfo"
        onLoaded: {
            const raw = text();
            const total = Number((raw.match(/MemTotal:\s+(\d+)/) || [])[1] || 1);
            const avail = Number((raw.match(/MemAvailable:\s+(\d+)/) || [])[1] || 0);
            root.ramPct = Math.round(((total - avail) / total) * 100);
        }
    }

    Process {
        id: nvidiaProc
        command: ["nvidia-smi", "--query-gpu=utilization.gpu", "--format=csv,noheader,nounits"]
        stdout: StdioCollector {
            onStreamFinished: root.gpuPct = Number(this.text.trim()) || 0
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cpuFile.reload();
            ramFile.reload();
            nvidiaProc.running = true;
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // One surface for both states: the bar grows upward, bar content stays put.
    Rectangle {
        anchors.fill: parent
        radius: root.open ? Theme.radiusXl : Math.min(height / 2, Theme.radiusPill)
        color: Theme.backgroundTranslucent
        border.width: 1
        border.color: Theme.border
    }

    // Clicking the collapsed pill opens the panel; tray icons keep their own clicks.
    MouseArea {
        anchors.fill: parent
        enabled: !root.open
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Loader {
        id: statusBody
        active: root.open
        visible: root.open
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: barContent.top
        anchors.margins: Theme.padLg
        clip: true

        sourceComponent: statusPage
    }

    Component {
        id: statusPage
        StatusPage {}
    }

    // Clicking the bar strip closes the panel; tray icons above keep their clicks.
    MouseArea {
        anchors.fill: barContent
        enabled: root.open
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    RowLayout {
        id: barContent
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: implicitWidth
        height: Theme.pillHeight
        spacing: Theme.gapMd

        // system tray
        RowLayout {
            id: trayRow
            spacing: Theme.gap
            visible: SystemTray.items.values.length > 0

            Repeater {
                model: SystemTray.items

                Item {
                    id: trayItem
                    required property SystemTrayItem modelData
                    Layout.preferredWidth: Theme.iconLauncher
                    Layout.preferredHeight: Theme.iconLauncher
                    Layout.alignment: Qt.AlignVCenter
                    visible: modelData.status !== Status.Passive

                    QsMenuAnchor {
                        id: menuAnchor
                        menu: trayItem.modelData.menu
                        anchor.item: trayItem
                        anchor.edges: Edges.Top
                        anchor.gravity: Edges.Top
                    }

                    IconImage {
                        anchors.fill: parent
                        source: trayItem.modelData.icon
                        smooth: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            if (mouse.button === Qt.LeftButton) {
                                if (trayItem.modelData.onlyMenu && trayItem.modelData.hasMenu) {
                                    menuAnchor.open();
                                } else {
                                    trayItem.modelData.activate();
                                }
                            } else if (mouse.button === Qt.RightButton && trayItem.modelData.hasMenu) {
                                menuAnchor.open();
                            } else if (mouse.button === Qt.MiddleButton) {
                                trayItem.modelData.secondaryActivate();
                            }
                        }
                    }
                }
            }
        }

        // Subtle divider (only visible when tray has icons)
        // Rectangle {
        //     visible: trayRow.visible
        //     Layout.preferredWidth: 1
        //     Layout.preferredHeight: 16
        //     Layout.alignment: Qt.AlignVCenter
        //     color: Qt.alpha(Theme.text, 0.15)
        // }

        // cpu / ram / gpu
        RowLayout {
            spacing: Theme.gapMd

            // CPU
            RowLayout {
                spacing: Theme.gapXs
                Text {
                    text: "memory"
                    font.family: "Material Symbols Rounded"
                    font.features: ({
                            "liga": 1
                        })
                    font.variableAxes: ({
                            "FILL": 1
                        })
                    font.pixelSize: Theme.iconBar
                    color: root.cpuPct >= 85 ? Theme.danger : Theme.accent
                }
                Text {
                    text: root.cpuPct + "%"
                    color: root.cpuPct >= 85 ? Theme.danger : Theme.text
                    font.pixelSize: Theme.fontBar
                    font.family: Theme.fontMono
                    font.weight: Theme.weightMedium
                }
            }

            // RAM
            RowLayout {
                spacing: Theme.gapXs
                Text {
                    text: "storage"
                    font.family: "Material Symbols Rounded"
                    font.features: ({
                            "liga": 1
                        })
                    font.variableAxes: ({
                            "FILL": 1
                        })
                    font.pixelSize: Theme.iconBar
                    color: root.ramPct >= 85 ? Theme.danger : Theme.accent
                }
                Text {
                    text: root.ramPct + "%"
                    color: root.ramPct >= 85 ? Theme.danger : Theme.text
                    font.pixelSize: Theme.fontBar
                    font.family: Theme.fontMono
                    font.weight: Theme.weightMedium
                }
            }

            // GPU
            RowLayout {
                spacing: Theme.gapXs
                Text {
                    text: "monitor"
                    font.family: "Material Symbols Rounded"
                    font.features: ({
                            "liga": 1
                        })
                    font.variableAxes: ({
                            "FILL": 1
                        })
                    font.pixelSize: Theme.iconBar
                    color: root.gpuPct >= 85 ? Theme.danger : Theme.accent
                }
                Text {
                    text: root.gpuPct + "%"
                    color: root.gpuPct >= 85 ? Theme.danger : Theme.text
                    font.pixelSize: Theme.fontBar
                    font.family: Theme.fontMono
                    font.weight: Theme.weightMedium
                }
            }
        }

        // divider
        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 16
            Layout.alignment: Qt.AlignVCenter
            color: Qt.alpha(Theme.text, 0.15)
        }

        // date + time
        Text {
            text: Qt.formatDate(clock.date, "d MMM ddd")
            color: Qt.alpha(Theme.text, 0.6)
            font.pixelSize: Theme.fontHeading
            font.family: Theme.fontFamily
            font.weight: Theme.weightMedium
        }

        Text {
            text: Qt.formatTime(clock.date, "hh:mm")
            color: Theme.text
            font.pixelSize: Theme.fontHeading
            font.family: Theme.fontFamily
            font.weight: Theme.weightMedium
        }

        Text {
            text: Weather.shortText
            color: Theme.subtext
            font.pixelSize: Theme.fontHeading
            font.family: Theme.fontFamily
        }

        // battery
        RowLayout {
            spacing: Theme.gapXs

            Text {
                Layout.alignment: Qt.AlignVCenter
                visible: root.plugged
                text: "bolt"
                font.family: "Material Symbols Rounded"
                font.features: ({
                        "liga": 1
                    })
                font.variableAxes: ({
                        "FILL": 1
                    })
                font.pixelSize: Theme.fontSubtitle
                color: Theme.good
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: root.pct + "%"
                color: root.plugged ? Theme.good : root.levelColor
                font.pixelSize: Theme.fontHeading
                font.family: Theme.fontFamily
                font.weight: Theme.weightMedium
            }

            Item {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: Theme.iconBar * 2 + 2
                implicitHeight: Theme.fontSubtitle

                Rectangle {
                    id: body
                    width: parent.width - 4
                    height: parent.height
                    radius: Theme.radiusXs
                    color: "transparent"
                    border.width: 1.5
                    border.color: root.plugged ? Theme.good : Theme.muted
                }

                Rectangle {
                    anchors.left: body.right
                    anchors.leftMargin: 1
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: parent.height * 0.5
                    radius: 1.5
                    color: root.plugged ? Theme.good : Theme.muted
                }

                Rectangle {
                    anchors.verticalCenter: body.verticalCenter
                    anchors.left: body.left
                    anchors.leftMargin: 3
                    height: body.height - 6
                    radius: 2
                    color: root.plugged ? Theme.good : root.levelColor
                    width: Math.max(0, (body.width - 6) * (root.pct / 100))
                }
            }
        }
    }
}
