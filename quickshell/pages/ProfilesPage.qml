pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../services"

ColumnLayout {
    id: root
    spacing: Theme.gap

    signal closeRequested

    readonly property var filteredProfiles: {
        const all = Profiles.profiles || [];
        const q = search.text.trim().toLowerCase();
        if (q === "")
            return all;
        return all.filter(p => {
            const hay = (p.name + " " + p.shortTitle + " " + p.subtitle + " " + p.description).toLowerCase();
            return hay.includes(q);
        });
    }

    readonly property int rowHeight: Math.max(78, Math.max(20, Theme.fontMediaTitle) + Theme.fontSubtitle + Theme.pad * 2 + Theme.gapXs)
    readonly property int listCap: Math.max(280, Theme.drawerMaxHeight - Theme.padLg * 2 - Theme.pillHeight - Theme.gap * 2 - 16)
    readonly property int listHeight: filteredProfiles.length > 0
        ? Math.min(listCap, filteredProfiles.length * rowHeight + Math.max(0, filteredProfiles.length - 1) * Theme.gapXs)
        : 140

    implicitWidth: Theme.pillWidth - Theme.padLg * 2

    Component.onCompleted: root.forceFocus()
    onVisibleChanged: {
        if (visible) {
            search.text = "";
            root.forceFocus();
        }
    }

    function forceFocus(): void {
        Profiles.refresh();
        Qt.callLater(() => {
            root.selectActive();
            search.forceActiveFocus();
        });
    }

    function selectActive(): void {
        const items = root.filteredProfiles;
        if (!items || items.length === 0) {
            list.currentIndex = -1;
            return;
        }
        const cur = Profiles.activeShape || Profiles.activeProfile;
        for (let i = 0; i < items.length; ++i) {
            if (items[i].name === cur) {
                list.currentIndex = i;
                list.positionViewAtIndex(i, ListView.Contain);
                return;
            }
        }
        list.currentIndex = 0;
    }

    function move(delta: int): void {
        const n = root.filteredProfiles.length;
        if (n <= 0)
            return;
        list.currentIndex = (list.currentIndex + delta + n) % n;
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    function applySelected(): void {
        const items = root.filteredProfiles;
        if (!items || items.length === 0)
            return;
        const idx = list.currentIndex >= 0 && list.currentIndex < items.length ? list.currentIndex : 0;
        Profiles.apply(items[idx].name);
    }

    onFilteredProfilesChanged: {
        if (filteredProfiles.length === 0) {
            list.currentIndex = -1;
        } else if (list.currentIndex < 0 || list.currentIndex >= filteredProfiles.length) {
            list.currentIndex = 0;
        }
    }

    // Borderless command input row aligned vertically with the list items below
    RowLayout {
        id: searchRow
        Layout.fillWidth: true
        Layout.leftMargin: Theme.pad
        Layout.rightMargin: Theme.pad
        Layout.preferredHeight: Math.max(52, Theme.pillHeight)
        spacing: Theme.gapMd

        Item {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            Layout.alignment: Qt.AlignVCenter

            Text {
                anchors.centerIn: parent
                text: "search"
                font.family: "Material Symbols Rounded"
                font.features: ({ "liga": 1 })
                font.pixelSize: Math.max(24, Theme.fontMediaTitle + 2)
                color: search.activeFocus ? Theme.accent : Theme.muted
            }
        }

        TextField {
            id: search
            Layout.fillWidth: true
            Layout.fillHeight: true
            placeholderText: "Profiles"
            placeholderTextColor: Theme.muted
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Math.max(20, Theme.fontMediaTitle)
            font.weight: Theme.weightMedium
            font.letterSpacing: Theme.trackingTight
            leftPadding: 0
            rightPadding: 0
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            background: Rectangle {
                color: "transparent"
                border.width: 0
            }

            Keys.onUpPressed: root.move(-1)
            Keys.onDownPressed: root.move(1)
            Keys.onReturnPressed: root.applySelected()
            Keys.onEnterPressed: root.applySelected()
            Keys.onEscapePressed: root.closeRequested()
            Keys.onTabPressed: event => {
                Profiles.shapeOnly = !Profiles.shapeOnly;
                event.accepted = true;
            }
        }

        Rectangle {
            id: paletteChip
            readonly property bool on: !Profiles.shapeOnly
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: paletteChipRow.implicitWidth + Theme.pad * 1.4
            implicitHeight: Math.max(34, paletteChipRow.implicitHeight + Theme.padSm)
            radius: Math.min(height / 2, Theme.radiusPill)
            color: on ? Theme.accentSoft : chipMouse.containsMouse ? Theme.hover : "transparent"
            border.width: 1
            border.color: on ? Theme.accentLine : Theme.border

            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

            RowLayout {
                id: paletteChipRow
                anchors.centerIn: parent
                spacing: Theme.gapXs

                Text {
                    text: "palette"
                    font.family: "Material Symbols Rounded"
                    font.features: ({ "liga": 1 })
                    font.variableAxes: ({ "FILL": paletteChip.on ? 1 : 0 })
                    font.pixelSize: Theme.fontSubtitle
                    color: paletteChip.on ? Theme.accent : Theme.muted
                }

                Text {
                    text: "Palette"
                    font.family: Theme.fontFamily
                    font.pixelSize: Math.max(14, Theme.fontTitle)
                    font.weight: Theme.weightMedium
                    color: paletteChip.on ? Theme.accent : Theme.subtext
                }
            }

            MouseArea {
                id: chipMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Profiles.shapeOnly = !Profiles.shapeOnly;
                    search.forceActiveFocus();
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: Theme.pad
        Layout.rightMargin: Theme.pad
        Layout.preferredHeight: 1
        color: Theme.separator
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.listHeight

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            spacing: Theme.gapXs
            model: root.filteredProfiles
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index

                readonly property bool selected: row.index === list.currentIndex
                readonly property bool active: modelData.name === (Profiles.activeShape || Profiles.activeProfile)
                readonly property bool applying: modelData.name === Profiles.applyingName
                readonly property int swatchRadius: Math.min(18, Math.max(3, Math.round((modelData.rounding || 8) * 0.7)))

                width: list.width
                height: root.rowHeight
                radius: Theme.radiusMd
                color: row.selected ? Theme.elev2 : rowMouse.containsMouse ? Theme.hover : "transparent"
                border.width: row.selected ? 1 : 0
                border.color: Theme.accentLine
                opacity: row.applying ? 0.65 : 1.0

                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.pad
                    anchors.rightMargin: Theme.pad
                    spacing: Theme.gapMd

                    // Single shape & surface specimen matching this profile's rounding and finish
                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        Layout.alignment: Qt.AlignVCenter
                        radius: row.swatchRadius
                        color: row.modelData.qmlBlur
                            ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.14)
                            : row.active ? Theme.accentSoft : Theme.elev3
                        border.width: 1
                        border.color: row.active ? Theme.accent : (row.modelData.qmlBlur ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.30) : Theme.border)
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: Theme.gapXxs

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.shortTitle || row.modelData.name
                            color: row.active ? Theme.accent : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Math.max(20, Theme.fontMediaTitle)
                            font.weight: row.active ? Theme.weightDemiBold : Theme.weightMedium
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: !Profiles.shapeOnly && row.modelData.palette !== "image"
                                ? row.modelData.subtitle + " · " + row.modelData.palette
                                : row.modelData.subtitle
                            color: Theme.softText
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSubtitle
                            font.weight: Theme.weightRegular
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        visible: row.applying || row.active
                        text: row.applying ? "more_horiz" : "check"
                        font.family: "Material Symbols Rounded"
                        font.features: ({ "liga": 1 })
                        font.pixelSize: Math.max(24, Theme.fontMediaTitle + 2)
                        color: row.applying ? Theme.subtext : Theme.accent
                    }
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: {
                        if (list.currentIndex !== row.index)
                            list.currentIndex = row.index;
                    }
                    onClicked: {
                        list.currentIndex = row.index;
                        Profiles.apply(row.modelData.name);
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: root.filteredProfiles.length === 0
            text: Profiles.profiles.length === 0 ? "Loading…" : "No matching profiles"
            color: Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSubtitle
        }
    }

    Text {
        visible: Profiles.lastError !== ""
        Layout.fillWidth: true
        Layout.leftMargin: Theme.pad
        Layout.rightMargin: Theme.pad
        text: Profiles.lastError
        color: Theme.danger
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontTitle
        elide: Text.ElideRight
    }
}
