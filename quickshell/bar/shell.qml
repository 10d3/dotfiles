import Quickshell
import QtQuick
import "."

ShellRoot {
    id: rootShell
    property bool controlCenterOpen: false

    Variants {
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
        }
    }
}
