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
    property string page: "palette" // "palette" | "notifications" | "launcher"
    signal clicked
    signal closeRequested

    width: root.open && root.page === "launcher" ? 970 : 520
    readonly property int maxExpandedHeight: 940
    readonly property int expandedHeight: Math.min(maxExpandedHeight, Theme.padLg * 2 + body.implicitHeight)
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
        radius: root.open ? Theme.radiusXl : height / 2
        color: Theme.surface
    }

    // Swallow clicks in the expanded body; the bottom row toggles.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    Loader {
        id: body
        visible: root.open
        active: root.open // Unload when closed so it always mounts fresh & clean on open
        focus: true
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: root.open ? parent.bottom : summaryRow.top
        anchors.margins: Theme.padLg
        clip: true

        sourceComponent: root.page === "notifications" ? notificationsPage : root.page === "launcher" ? launcherPage : palettePage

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

    RowLayout {
        id: summaryRow
        visible: !root.open
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.pad
        anchors.rightMargin: Theme.pad
        anchors.bottomMargin: 4
        height: 40
        spacing: Theme.gap

        Text {
            visible: !Notifications.latest
            text: "✦"
            color: Theme.accent
            font.pixelSize: 16
            font.family: Theme.fontFamily
        }

        IconImage {
            visible: Notifications.latest
            implicitSize: 32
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
