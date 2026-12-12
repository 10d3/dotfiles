pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int tempC: 0
    property int highC: 0
    property int lowC: 0
    property string condition: ""
    property string area: ""
    property string glyph: "cloud"
    property string iconText: "☁"
    property bool ready: false
    property var hours: []

    readonly property string shortText: ready ? iconText + " " + tempC + "°" : "☁ --°"
    readonly property string description: ready ? condition : "Weather unavailable"

    function refresh() {
        if (proc.running)
            return;
        proc.running = true;
    }

    function iconFor(code, night) {
        if (code === 113)
            return night ? { glyph: "bedtime", text: "☾" } : { glyph: "sunny", text: "☀" };
        if (code === 116)
            return night ? { glyph: "partly_cloudy_night", text: "☁" } : { glyph: "partly_cloudy_day", text: "⛅" };
        if ([119, 122].includes(code))
            return { glyph: night ? "nights_stay" : "cloud", text: "☁" };
        if ([176, 263, 266, 293, 296, 299, 302, 305, 308, 353, 356, 359].includes(code))
            return { glyph: "rainy", text: "☂" };
        if ([200, 386, 389].includes(code))
            return { glyph: "thunderstorm", text: "⚡" };
        if ([227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(code))
            return { glyph: "weather_snowy", text: "❄" };
        if ([143, 248, 260].includes(code))
            return { glyph: "foggy", text: "░" };
        return { glyph: night ? "nights_stay" : "cloud", text: "☁" };
    }

    function parseClock(value, day) {
        const match = value.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i);
        if (!match)
            return null;
        let hour = Number(match[1]) % 12;
        if (match[3].toUpperCase() === "PM")
            hour += 12;
        return new Date(day + "T" + String(hour).padStart(2, "0") + ":" + match[2] + ":00");
    }

    Timer {
        interval: 1800000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: proc
        command: ["curl", "-fsS", "--max-time", "8", "https://wttr.in/?format=j1"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    const current = data.current_condition[0];
                    const today = data.weather[0];
                    const astronomy = today.astronomy[0];
                    const now = new Date();
                    const sunrise = root.parseClock(astronomy.sunrise, today.date);
                    const sunset = root.parseClock(astronomy.sunset, today.date);
                    const night = sunset !== null && (now >= sunset || now < sunrise);
                    const icon = root.iconFor(Number(current.weatherCode), night);

                    root.tempC = Number(current.temp_C);
                    root.condition = current.weatherDesc[0].value;
                    root.highC = Number(today.maxtempC);
                    root.lowC = Number(today.mintempC);
                    root.area = data.nearest_area[0].areaName[0].value;
                    root.glyph = icon.glyph;
                    root.iconText = icon.text;

                    const slots = [];
                    for (const day of data.weather) {
                        for (const slot of day.hourly) {
                            const digits = String(slot.time).padStart(4, "0");
                            const at = new Date(day.date + "T" + digits.slice(0, 2) + ":" + digits.slice(2) + ":00");
                            if (at.getTime() < now.getTime() - 1800000)
                                continue;
                            slots.push({ at: at, temp: Number(slot.tempC), code: Number(slot.weatherCode) });
                        }
                    }

                    root.hours = slots.slice(0, 6).map(slot => {
                        const slotNight = sunset !== null && (slot.at >= sunset || slot.at < sunrise);
                        const slotIcon = root.iconFor(slot.code, slotNight);
                        let label = Qt.formatTime(slot.at, "hAP");
                        let glyph = slotIcon.glyph;
                        if (sunset !== null && sunset >= slot.at && sunset < new Date(slot.at.getTime() + 3 * 3600000)) {
                            label = (sunset.getHours() % 12 || 12) + ":" + String(sunset.getMinutes()).padStart(2, "0");
                            glyph = "wb_twilight";
                        }
                        return { label: label, temp: slot.temp, glyph: glyph };
                    });

                    root.ready = true;
                } catch (e) {
                    // keep the last good reading
                }
            }
        }
    }
}
