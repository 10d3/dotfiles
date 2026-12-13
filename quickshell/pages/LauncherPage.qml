import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../theme"

ColumnLayout {
    id: root
    spacing: Theme.gapMd

    signal closeRequested

    readonly property int barHeight: Theme.pillHeight + Theme.gap
    readonly property int barBottomGap: 0   // bar rests on the panel's inner padding (padLg via body margins)

    Component.onCompleted: root.forceFocus()
    onVisibleChanged: {
        if (visible) {
            search.text = "";
            grid.currentIndex = 0;
            root.forceFocus();
        }
    }

    function forceFocus() {
        Qt.callLater(search.forceActiveFocus);
    }

    function focusGrid() {
        grid.forceActiveFocus();
    }

    function iconSource(entry) {
        if (entry.icon && entry.icon.startsWith("/"))
            return "file://" + entry.icon;
        return Quickshell.iconPath(entry.icon || "", "application-x-executable");
    }

    function launchSelected() {
        if (grid.currentItem) {
            grid.currentItem.modelData.execute();
            root.closeRequested();
        }
    }

    readonly property var apps: {
        const q = search.text.trim().toLowerCase();
        return DesktopEntries.applications.values.filter(e => !e.noDisplay && e.name !== "" && (q === "" || e.name.toLowerCase().includes(q) || (e.genericName || "").toLowerCase().includes(q))).sort((a, b) => a.name.localeCompare(b.name));
    }

    TextField {
        id: search
        Layout.fillWidth: true
        Layout.preferredHeight: Theme.pillHeight + Theme.gapXs
        placeholderText: "Search apps"
        color: Theme.text
        placeholderTextColor: Theme.muted
        font.pixelSize: Theme.fontSearch
        font.family: Theme.fontFamily
        font.weight: Theme.weightMedium
        font.letterSpacing: Theme.trackingTight

        leftPadding: Theme.padLg + Theme.iconTile + Theme.gap
        rightPadding: Theme.padLg
        selectByMouse: true
        focus: true

        background: Rectangle {
            radius: Theme.radiusMd
            color: "transparent"
            border.width: 0
            border.color: search.activeFocus ? Theme.accentLine : Theme.border

            Text {
                anchors.left: parent.left
                anchors.leftMargin: Theme.padLg
                anchors.verticalCenter: parent.verticalCenter
                text: "\ue30c"
                font.family: "Phosphor-Fill"
                font.features: ({ "liga": 1 })
                font.pixelSize: Theme.iconTile
                color: search.activeFocus ? Theme.accentLine : Theme.muted
            }
        }

        Keys.onDownPressed: {
            grid.currentIndex = Math.max(0, Math.min(grid.currentIndex, grid.count - 1));
            grid.forceActiveFocus();
        }
        Keys.onReturnPressed: root.launchSelected()
        Keys.onEnterPressed: root.launchSelected()
        Keys.onEscapePressed: root.closeRequested()
        onTextChanged: grid.currentIndex = 0
    }

    // app grid with the bottom bar overlaid on top of it
    Item {
        id: gridArea
        Layout.fillWidth: true
        Layout.preferredHeight: Theme.launcherGridHeight + root.spacing + root.barHeight   // exact row multiple, no half-row sliver
        Layout.minimumHeight: Theme.launcherGridHeight + root.spacing + root.barHeight
        Layout.maximumHeight: Theme.launcherGridHeight + root.spacing + root.barHeight

        GridView {
            id: grid
            anchors.fill: parent
            anchors.bottomMargin: root.barHeight + root.barBottomGap + root.spacing
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: width / 6
            cellHeight: Theme.launcherCellHeight
            model: root.apps
            currentIndex: 0
            keyNavigationWraps: true

            Keys.onUpPressed: event => {
                const cols = Math.max(1, Math.round(grid.width / grid.cellWidth));
                if (grid.currentIndex >= cols)
                    grid.currentIndex -= cols;
                else
                    search.forceActiveFocus();   // top row -> back to search
                event.accepted = true;
            }
            Keys.onEscapePressed: root.closeRequested()
            Keys.onReturnPressed: root.launchSelected()
            Keys.onEnterPressed: root.launchSelected()

            delegate: Item {
                id: cell
                required property var modelData
                required property int index
                readonly property bool selected: cell.index === grid.currentIndex
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: Theme.gap / 2
                    radius: Theme.radiusMd
                    color: cell.selected ? Theme.elev2 : (hover.containsMouse ? Theme.hover : "transparent")
                    border.width: cell.selected ? 1 : 0
                    border.color: Theme.accentLine
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animFast
                        }
                    }

                    IconImage {
                        id: icon
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Theme.gap
                        implicitSize: Theme.launcherAppIcon
                        source: root.iconSource(modelData)
                    }

                    Text {
                        anchors.top: icon.bottom
                        anchors.topMargin: Math.max(2, Theme.gap - 2)
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 2 * Theme.gap
                        text: modelData.name
                        color: Theme.text
                        font.pixelSize: Theme.fontTitle
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                        font.letterSpacing: Theme.trackingTitle
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: {
                        if (grid.currentIndex !== cell.index) {
                            grid.currentIndex = cell.index;
                        }
                    }
                    onClicked: {
                        modelData.execute();
                        root.closeRequested();
                    }
                }
            }
        }

        // Bottom bar: one flat surface, no blur
        Item {
            id: bottomBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.barBottomGap
            height: root.barHeight

            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusXl
                color: Theme.elev1
                border.width: 0
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.padLg
                anchors.rightMargin: Theme.padLg
                anchors.topMargin: Theme.gap
                anchors.bottomMargin: Theme.gap
                spacing: Theme.gapLg

                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: Theme.gap

                    Image {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 24
                        Layout.alignment: Qt.AlignVCenter
                        source: "../assets/makebead.png"
                        sourceSize.width: 28
                        sourceSize.height: 24
                        smooth: false
                    }

                    Text {
                        text: "10d3"
                        color: Theme.text
                        font.pixelSize: Theme.fontTitle
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightMedium
                        font.letterSpacing: Theme.trackingTitle
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                RowLayout {
                    id: buttonRow
                    Layout.alignment: Qt.AlignVCenter
                    spacing: Theme.gap

                    MediaButton {
                        icon: "\ue308"
                        accentColor: Theme.accent
                        onActivated: Quickshell.execDetached(["hyprlock"])
                    }

                    MediaButton {
                        icon: "\ue58e"
                        accentColor: "#89b4fa" // Soft blue/lavender
                        onActivated: Quickshell.execDetached(["systemctl", "suspend"])
                    }

                    MediaButton {
                        icon: "\ue094"
                        accentColor: "#fab387" // Warm amber
                        onActivated: Quickshell.execDetached(["systemctl", "reboot"])
                    }

                    MediaButton {
                        icon: "\ue3da"
                        accentColor: "#f38ba8" // Soft red
                        onActivated: Quickshell.execDetached(["systemctl", "poweroff"])
                    }
                }
            }
        }
    }
}
