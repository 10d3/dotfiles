pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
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

    property var activeTrayItem: null
    property Item activeTrayAnchor: null
    property var trayMenuStack: []
    property var activeTrayRootChildren: []

    readonly property var currentTrayMenuHandle: trayMenuStack.length > 0
        ? trayMenuStack[trayMenuStack.length - 1]
        : (activeTrayItem ? activeTrayItem.menu : null)

    readonly property string _closeTrayScript: [
        "import json, os, signal, subprocess, sys",
        "target_id, target_title, shell_pid = sys.argv[1], sys.argv[2], int(sys.argv[3])",
        "def busctl(*args):",
        "    out = subprocess.check_output(['busctl', '--user', '-j', *args], text=True)",
        "    return json.loads(out)['data']",
        "items = busctl('get-property', 'org.kde.StatusNotifierWatcher', '/StatusNotifierWatcher', 'org.kde.StatusNotifierWatcher', 'RegisteredStatusNotifierItems')",
        "matches = []",
        "for item in items:",
        "    if not isinstance(item, str) or '/' not in item:",
        "        continue",
        "    svc, rel = item.split('/', 1)",
        "    path = '/' + rel",
        "    def prop(name):",
        "        try:",
        "            val = busctl('get-property', svc, path, 'org.kde.StatusNotifierItem', name)",
        "            return str(val or '')",
        "        except Exception:",
        "            return ''",
        "    iid = prop('Id')",
        "    title = prop('Title')",
        "    if (target_id and iid == target_id) or (target_title and title == target_title):",
        "        matches.append((iid == target_id and title == target_title, svc))",
        "matches.sort(key=lambda pair: not pair[0])",
        "for _, svc in matches:",
        "    try:",
        "        pid = int(busctl('call', 'org.freedesktop.DBus', '/org/freedesktop/DBus', 'org.freedesktop.DBus', 'GetConnectionUnixProcessID', 's', svc)[0])",
        "    except Exception:",
        "        continue",
        "    if pid > 1 and pid != shell_pid:",
        "        os.kill(pid, signal.SIGTERM)",
        "        break"
    ].join("\n")

    function cleanMenuLabel(raw: string): string {
        return String(raw || "").replace(/[_&]/g, "").trim();
    }

    function trayDisplayName(item): string {
        if (!item)
            return "App";
        return String(item.tooltipTitle || item.title || item.id || "App").trim() || "App";
    }

    function findQuitEntry(entries) {
        if (!entries || entries.length === 0)
            return null;
        for (let i = 0; i < entries.length; ++i) {
            const e = entries[i];
            if (!e || e.isSeparator || !e.enabled)
                continue;
            const label = cleanMenuLabel(e.text).toLowerCase();
            if (label === "quit" || label === "exit" || label.startsWith("quit ") || label.startsWith("exit "))
                return e;
        }
        for (let i = 0; i < entries.length; ++i) {
            const e = entries[i];
            if (!e || e.isSeparator || !e.enabled)
                continue;
            const label = cleanMenuLabel(e.text).toLowerCase();
            if (label === "close" || label.startsWith("close "))
                return e;
        }
        return null;
    }

    function openTrayMenu(anchorItem: Item, item, rootChildren): void {
        if (root.activeTrayAnchor === anchorItem && root.activeTrayItem === item) {
            root.closeTrayMenu();
            return;
        }
        if (root.open)
            root.clicked();
        root.trayMenuStack = [];
        root.activeTrayRootChildren = rootChildren || [];
        root.activeTrayAnchor = anchorItem;
        root.activeTrayItem = item;
    }

    function closeTrayMenu(): void {
        root.activeTrayItem = null;
        root.activeTrayAnchor = null;
        root.trayMenuStack = [];
        root.activeTrayRootChildren = [];
    }

    function closeTrayApp(item, entries): void {
        if (!item)
            return;
        const quitEntry = root.findQuitEntry(entries);
        if (quitEntry) {
            quitEntry.triggered();
            root.closeTrayMenu();
            return;
        }
        if (!closeTrayProc.running) {
            closeTrayProc.command = [
                "python3",
                "-c",
                root._closeTrayScript,
                String(item.id || ""),
                String(item.title || ""),
                String(Quickshell.processId)
            ];
            closeTrayProc.running = true;
        }
        root.closeTrayMenu();
    }

    onOpenChanged: {
        if (open)
            root.closeTrayMenu();
    }

    Process {
        id: closeTrayProc
    }

    QsMenuOpener {
        id: trayMenuOpener
        menu: root.currentTrayMenuHandle
    }

    HyprlandFocusGrab {
        active: trayMenu.visible
        windows: [trayMenu]
        onCleared: root.closeTrayMenu()
    }

    PopupWindow {
        id: trayMenu
        visible: root.activeTrayItem !== null && root.activeTrayAnchor !== null
        color: "transparent"
        anchor.item: root.activeTrayAnchor
        anchor.edges: Edges.Top
        anchor.gravity: Edges.Top
        anchor.margins.bottom: Theme.gap
        implicitWidth: menuCard.implicitWidth
        implicitHeight: menuCard.implicitHeight

        Rectangle {
            id: menuCard
            readonly property var menuEntries: {
                const raw = trayMenuOpener.children ? trayMenuOpener.children.values : [];
                return raw.filter(e => e && (e.isSeparator || root.cleanMenuLabel(e.text) !== "Label Empty"));
            }
            readonly property string headerTitle: root.trayMenuStack.length > 0
                ? root.cleanMenuLabel(root.trayMenuStack[root.trayMenuStack.length - 1].text)
                : root.trayDisplayName(root.activeTrayItem)

            implicitWidth: Math.max(220, Math.min(280, Math.round(Theme.pillWidth * 0.48)))
            implicitHeight: menuCol.implicitHeight + Theme.padSm * 2
            radius: Theme.radiusLg
            color: Theme.background
            border.width: 1
            border.color: Theme.border
            focus: trayMenu.visible
            Keys.onEscapePressed: root.closeTrayMenu()

            ColumnLayout {
                id: menuCol
                anchors.fill: parent
                anchors.margins: Theme.padSm
                spacing: Theme.gapXs

                // Header (app name, or back button inside a submenu)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.max(32, menuHeaderRow.implicitHeight + Theme.gapXs)
                    radius: Theme.radiusSm
                    color: root.trayMenuStack.length > 0 && backMouse.containsMouse ? Theme.hover : "transparent"

                    RowLayout {
                        id: menuHeaderRow
                        anchors.fill: parent
                        anchors.leftMargin: Theme.padSm
                        anchors.rightMargin: Theme.padSm
                        spacing: Theme.gapXs

                        Text {
                            visible: root.trayMenuStack.length > 0
                            text: "arrow_back"
                            font.family: "Material Symbols Rounded"
                            font.features: ({ "liga": 1 })
                            font.pixelSize: Theme.fontLabel
                            color: Theme.subtext
                        }

                        Text {
                            Layout.fillWidth: true
                            text: menuCard.headerTitle
                            color: root.trayMenuStack.length > 0 ? Theme.text : Theme.softText
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontBody
                            font.weight: Theme.weightDemiBold
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        enabled: root.trayMenuStack.length > 0
                        hoverEnabled: enabled
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.trayMenuStack = root.trayMenuStack.slice(0, -1)
                    }
                }

                Rectangle {
                    visible: menuCard.menuEntries.length > 0
                    Layout.fillWidth: true
                    Layout.leftMargin: Theme.padSm
                    Layout.rightMargin: Theme.padSm
                    Layout.preferredHeight: 1
                    color: Theme.separator
                }

                Flickable {
                    visible: menuCard.menuEntries.length > 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(menuItemsCol.implicitHeight, 340)
                    contentWidth: width
                    contentHeight: menuItemsCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: menuItemsCol
                        width: parent.width
                        spacing: 2

                        Repeater {
                            model: menuCard.menuEntries

                            delegate: Item {
                                id: entryWrap
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: modelData.isSeparator ? 7 : Math.max(30, entryText.implicitHeight + Theme.gap)

                                Rectangle {
                                    visible: entryWrap.modelData.isSeparator
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.leftMargin: Theme.padSm
                                    anchors.rightMargin: Theme.padSm
                                    height: 1
                                    color: Theme.separator
                                }

                                Rectangle {
                                    visible: !entryWrap.modelData.isSeparator
                                    anchors.fill: parent
                                    radius: Theme.radiusSm
                                    color: entryWrap.modelData.enabled && entryMouse.containsMouse ? Theme.hover : "transparent"

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Theme.padSm
                                        anchors.rightMargin: Theme.padSm
                                        spacing: Theme.gap

                                        Text {
                                            id: entryText
                                            Layout.fillWidth: true
                                            text: root.cleanMenuLabel(entryWrap.modelData.text)
                                            color: entryWrap.modelData.enabled ? Theme.text : Theme.muted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontLabel
                                            font.weight: Theme.weightMedium
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            visible: entryWrap.modelData.checkState === Qt.Checked
                                            text: "check"
                                            font.family: "Material Symbols Rounded"
                                            font.features: ({ "liga": 1 })
                                            font.pixelSize: Theme.fontLabel
                                            color: Theme.accent
                                        }

                                        Text {
                                            visible: entryWrap.modelData.hasChildren
                                            text: "chevron_right"
                                            font.family: "Material Symbols Rounded"
                                            font.features: ({ "liga": 1 })
                                            font.pixelSize: Theme.fontLabel
                                            color: Theme.muted
                                        }
                                    }

                                    MouseArea {
                                        id: entryMouse
                                        anchors.fill: parent
                                        enabled: entryWrap.modelData.enabled
                                        hoverEnabled: enabled
                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: {
                                            if (entryWrap.modelData.hasChildren) {
                                                root.trayMenuStack = root.trayMenuStack.concat([entryWrap.modelData]);
                                            } else {
                                                entryWrap.modelData.triggered();
                                                root.closeTrayMenu();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: Theme.padSm
                    Layout.rightMargin: Theme.padSm
                    Layout.preferredHeight: 1
                    color: Theme.separator
                }

                // Always-available close/quit action at the bottom of the menu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.max(32, closeRow.implicitHeight + Theme.gap)
                    radius: Theme.radiusSm
                    color: closeMouse.containsMouse ? Theme.dangerSoft : "transparent"

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    RowLayout {
                        id: closeRow
                        anchors.fill: parent
                        anchors.leftMargin: Theme.padSm
                        anchors.rightMargin: Theme.padSm
                        spacing: Theme.gap

                        Text {
                            text: "power_settings_new"
                            font.family: "Material Symbols Rounded"
                            font.features: ({ "liga": 1 })
                            font.pixelSize: Theme.fontLabel
                            color: Theme.danger
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Close " + root.trayDisplayName(root.activeTrayItem)
                            color: Theme.danger
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontLabel
                            font.weight: Theme.weightMedium
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const openerChildren = trayMenuOpener.children ? trayMenuOpener.children.values : [];
                            const entries = root.activeTrayRootChildren.length > 0 ? root.activeTrayRootChildren : openerChildren;
                            root.closeTrayApp(root.activeTrayItem, entries);
                        }
                    }
                }
            }
        }
    }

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
                    Layout.preferredWidth: Theme.iconLauncher + 6
                    Layout.preferredHeight: Theme.iconLauncher + 6
                    Layout.alignment: Qt.AlignVCenter
                    visible: modelData.status !== Status.Passive

                    // Preload item menu children so middle-click can quit cleanly at any time
                    QsMenuOpener {
                        id: itemOpener
                        menu: trayItem.modelData.menu
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusSm
                        color: root.activeTrayAnchor === trayItem || hover.containsMouse ? Theme.hover : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: Theme.iconLauncher
                        source: trayItem.modelData.icon
                        smooth: true
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            const entries = itemOpener.children ? itemOpener.children.values : [];
                            if (mouse.button === Qt.LeftButton) {
                                if (trayItem.modelData.onlyMenu && trayItem.modelData.hasMenu) {
                                    root.openTrayMenu(trayItem, trayItem.modelData, entries);
                                } else {
                                    root.closeTrayMenu();
                                    trayItem.modelData.activate();
                                }
                            } else if (mouse.button === Qt.RightButton) {
                                root.openTrayMenu(trayItem, trayItem.modelData, entries);
                            } else if (mouse.button === Qt.MiddleButton) {
                                root.closeTrayApp(trayItem.modelData, entries);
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
