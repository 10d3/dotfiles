import QtQuick
import Quickshell
import "../theme"
import "../services"

Text {
    text: Weather.shortText + "  ·  " + Weather.description
    font.family: Theme.fontFamily
    font.pixelSize: 20
    color: Theme.accentText
}
