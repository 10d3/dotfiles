import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../theme"
import "../services"
import "../pages"

Item {
    id: root
    property bool open: false
    property string page: "palette" // "palette" | "notifications" | "launcher" | "profiles"
    signal clicked
    signal closeRequested

    width: root.open && root.page === "launcher" ? Theme.launcherWidth : Theme.pillWidth
    readonly property int maxExpandedHeight: Theme.drawerMaxHeight
    // Room for the page tabs, when they are showing.
    readonly property int chromeHeight: tabBar.visible ? tabBar.height + Theme.gap : 0
    readonly property int expandedHeight: Math.min(maxExpandedHeight, Theme.padLg * 2 + chromeHeight + body.implicitHeight)
    height: open ? expandedHeight : Theme.pillHeight
    clip: true

    // Expose focusContent() so shell.qml can explicitly hand focus into the loaded page
    function focusContent() {
        if (!root.open)
            return;
        body.forceActiveFocus();
        if (body.item && body.item.forceFocus) {
            body.item.forceFocus();
        }
    }

    onOpenChanged: {
        if (open) {
            Qt.callLater(root.focusContent);
        }
    }

    onPageChanged: {
        if (open) {
            Qt.callLater(root.focusContent);
        }
    }

    // One surface for both states: the pill itself grows upward.
    Rectangle {
        anchors.fill: parent
        radius: root.open ? Theme.radiusXl : Math.min(height / 2, Theme.radiusPill)
        color: Theme.backgroundTranslucent
        border.width: 1
        border.color: Theme.border
    }

    // Swallow clicks in the expanded body; the bottom row toggles.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // Page switcher — flip between notifications and quick settings without closing.
    RowLayout {
        id: tabBar
        visible: root.open && root.page !== "launcher" && root.page !== "profiles"
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Theme.padLg
        anchors.leftMargin: Theme.padLg
        anchors.rightMargin: Theme.padLg
        height: Math.max(28, Theme.fontCaption + Theme.padLg + 3)
        spacing: Theme.gap

        Rectangle {
            id: notifTab
            readonly property bool on: root.page === "notifications"
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: notifTabRow.implicitWidth + Theme.padLg + Theme.gap
            implicitHeight: tabBar.height
            radius: Math.min(height / 2, Theme.radiusPill)
            color: on ? Theme.accentSoft : notifTabHover.containsMouse ? Theme.hover : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            RowLayout {
                id: notifTabRow
                anchors.centerIn: parent
                spacing: Theme.gapXs

                Text {
                    text: "Notifications"
                    color: notifTab.on ? Theme.accent : Theme.subtext
                    font.pixelSize: Theme.fontCaption
                    font.family: Theme.fontFamily
                    font.weight: notifTab.on ? Theme.weightDemiBold : Theme.weightMedium
                }

                Rectangle {
                    visible: Notifications.count > 0
                    implicitWidth: Math.max(16, tabCount.implicitWidth + Theme.gap)
                    implicitHeight: Theme.fontBadge + 6
                    radius: height / 2
                    color: notifTab.on ? Theme.accent : Theme.elev2

                    Text {
                        id: tabCount
                        anchors.centerIn: parent
                        text: Notifications.count
                        color: notifTab.on ? Theme.accentText : Theme.subtext
                        font.pixelSize: Theme.fontBadge
                        font.family: Theme.fontFamily
                        font.weight: Theme.weightDemiBold
                    }
                }
            }

            MouseArea {
                id: notifTabHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.page = "notifications"
            }
        }

        Rectangle {
            id: quickTab
            readonly property bool on: root.page === "palette"
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: quickTabText.implicitWidth + Theme.padLg + Theme.gap
            implicitHeight: tabBar.height
            radius: Math.min(height / 2, Theme.radiusPill)
            color: on ? Theme.accentSoft : quickTabHover.containsMouse ? Theme.hover : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Text {
                id: quickTabText
                anchors.centerIn: parent
                text: "Quick settings"
                color: quickTab.on ? Theme.accent : Theme.subtext
                font.pixelSize: Theme.fontCaption
                font.family: Theme.fontFamily
                font.weight: quickTab.on ? Theme.weightDemiBold : Theme.weightMedium
            }

            MouseArea {
                id: quickTabHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.page = "palette"
            }
        }

        Item { Layout.fillWidth: true }

        // Notification controls live in the chrome so the page stays pure content.
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            visible: root.page === "notifications"
            implicitWidth: tabBar.height - 2
            implicitHeight: tabBar.height - 2
            radius: Math.min(height / 2, Theme.radiusPill)
            color: Notifications.dnd ? Theme.accentSoft : dndHover.containsMouse ? Theme.hover : Theme.elev2
            border.width: 1
            border.color: Notifications.dnd ? Theme.accentLine : Theme.border
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Text {
                anchors.centerIn: parent
                text: "notifications_off"
                color: Notifications.dnd ? Theme.accent : Theme.subtext
                font.family: "Material Symbols Rounded"
                font.features: ({ "liga": 1 })
                font.variableAxes: ({ "FILL": 1 })
                font.pixelSize: Theme.iconBar
            }

            MouseArea {
                id: dndHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifications.dnd = !Notifications.dnd
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            visible: root.page === "notifications" && Notifications.count > 0
            implicitWidth: clearText.implicitWidth + Theme.padLg + Theme.gapXs
            implicitHeight: tabBar.height - 2
            radius: Math.min(height / 2, Theme.radiusPill)
            color: clearHover.containsMouse ? Theme.hover : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Text {
                id: clearText
                anchors.centerIn: parent
                text: "Clear all"
                color: Theme.subtext
                font.pixelSize: Theme.fontCaption
                font.family: Theme.fontFamily
                font.weight: Theme.weightMedium
            }

            MouseArea {
                id: clearHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifications.clearAll()
            }
        }
    }

    Loader {
        id: body
        visible: root.open
        active: root.open // Unload when closed so it always mounts fresh & clean on open
        focus: true
        anchors.top: tabBar.visible ? tabBar.bottom : parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: root.open ? parent.bottom : summaryRow.top
        anchors.topMargin: tabBar.visible ? Theme.gap : Theme.padLg
        anchors.leftMargin: Theme.padLg
        anchors.rightMargin: Theme.padLg
        anchors.bottomMargin: Theme.padLg
        clip: true

        sourceComponent: root.page === "notifications" ? notificationsPage : root.page === "launcher" ? launcherPage : root.page === "profiles" ? profilesPage : palettePage

        onLoaded: {
            if (visible) {
                Qt.callLater(root.focusContent);
            }
        }
        onVisibleChanged: {
            if (visible) {
                Qt.callLater(root.focusContent);
            }
        }
    }

    Connections {
        target: body.item
        ignoreUnknownSignals: true
        function onCloseRequested() {
            root.closeRequested();
        }
    }

    Component {
        id: palettePage
        PalettePage {}
    }

    Component {
        id: notificationsPage
        NotificationsPage {}
    }

    Component {
        id: launcherPage
        LauncherPage {}
    }

    Component {
        id: profilesPage
        ProfilesPage {}
    }

    RowLayout {
        id: summaryRow
        visible: !root.open
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.pad
        anchors.bottomMargin: Theme.barMarginBottom
        height: Math.max(24, Theme.pillHeight - Theme.barMarginBottom * 2)
        spacing: Theme.gap

        Text {
            visible: !Notifications.latest
            text: "✦"
            color: Theme.accent
            font.pixelSize: Theme.fontSubtitle
            font.family: Theme.fontFamily
        }

        IconImage {
            visible: Notifications.latest
            implicitSize: Math.max(24, Theme.pillHeight - Theme.padLg)
            source: Notifications.latest ? Quickshell.iconPath(Notifications.latest.appIcon, "dialog-information") : ""
        }

        Text {
            visible: Notifications.latest
            text: Notifications.latest ? Notifications.latest.appName : ""
            color: Theme.barText
            font.pixelSize: Theme.fontBar
            font.family: Theme.fontFamily
            font.weight: Theme.weightMedium
            elide: Text.ElideRight
            Layout.maximumWidth: 90
        }

        Text {
            visible: Notifications.latest
            Layout.fillWidth: true
            text: Notifications.latest ? Notifications.latest.summary : ""
            color: Theme.softText
            font.pixelSize: Theme.fontBody
            font.family: Theme.fontFamily
            elide: Text.ElideRight
        }

        Text {
            visible: !Notifications.latest
            text: "No new notifications"
            color: Theme.barText
            font.pixelSize: Theme.fontBar
            font.family: Theme.fontFamily
            font.weight: Theme.weightMedium
        }
    }

    MouseArea {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.pillHeight
        visible: !root.open
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
