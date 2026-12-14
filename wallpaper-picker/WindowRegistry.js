.pragma library

const INV_REF_WIDTH = 1.0 / 1920.0;
const SCALE_EXPONENT = 0.85;
const MIN_SCALE = 0.35;

let _cachedWidth = -1;
let _cachedScale = 1.0;

function getScale(mw) {
    if (!(mw > 0)) return 1.0;
    if (mw === _cachedWidth) return _cachedScale;

    const scaled = Math.pow(mw * INV_REF_WIDTH, SCALE_EXPONENT);
    const result = mw <= 1920 ? Math.max(MIN_SCALE, scaled) : scaled;
    _cachedWidth = mw;
    _cachedScale = result;
    return result;
}

function s(val, scale) {
    return Math.round(val * scale);
}

// Static specification descriptors — computed lazily for only the requested widget
// instead of allocating and scaling every widget entry per lookup.
const LAYOUT_SPECS = {
    battery:   { w: 480,  h: 760, xMode: "right",  xOff: 500, yMode: "top",    yOff: 70, comp: "battery/BatteryPopup.qml" },
    volume:    { w: 480,  h: 760, xMode: "right",  xOff: 500, yMode: "top",    yOff: 70, comp: "volume/VolumePopup.qml" },
    calendar:  { w: 1450, h: 750, xMode: "center", xOff: 0,   yMode: "top",    yOff: 70, comp: "calendar/CalendarPopup.qml" },
    music:     { w: 700,  h: 620, xMode: "left",   xOff: 12,  yMode: "top",    yOff: 70, comp: "music/MusicPopup.qml" },
    network:   { w: 900,  h: 700, xMode: "right",  xOff: 920, yMode: "top",    yOff: 70, comp: "network/NetworkPopup.qml" },
    stewart:   { w: 800,  h: 600, xMode: "center", xOff: 0,   yMode: "center", yOff: 0,  comp: "stewart/stewart.qml" },
    monitors:  { w: 850,  h: 580, xMode: "center", xOff: 0,   yMode: "center", yOff: 0,  comp: "monitors/MonitorPopup.qml" },
    focustime: { w: 900,  h: 720, xMode: "center", xOff: 0,   yMode: "center", yOff: 0,  comp: "focustime/FocusTimePopup.qml" },
    guide:     { w: 1200, h: 750, xMode: "center", xOff: 0,   yMode: "center", yOff: 0,  comp: "guide/GuidePopup.qml" },
    wallpaper: { w: 0,    h: 650, xMode: "full",   xOff: 0,   yMode: "center", yOff: 0,  comp: "wallpaper/WallpaperPicker.qml" }
};

// Centralized layout calculator for widget geometry and monitor offsets.
function getLayout(name, mx, my, mw, mh) {
    if (name === "hidden") {
        const rx = -5000 - mx;
        const ry = -5000 - my;
        return { w: 1, h: 1, rx: rx, ry: ry, x: mx + rx, y: my + ry, comp: "" };
    }

    const spec = LAYOUT_SPECS[name];
    if (!spec) return null;

    const scale = getScale(mw);
    const w = spec.xMode === "full" ? mw : Math.round(spec.w * scale);
    const h = Math.round(spec.h * scale);

    let rx;
    if (spec.xMode === "full")        rx = 0;
    else if (spec.xMode === "left")   rx = Math.round(spec.xOff * scale);
    else if (spec.xMode === "right")  rx = mw - Math.round(spec.xOff * scale);
    else                              rx = Math.floor((mw * 0.5) - (w * 0.5));

    const ry = spec.yMode === "top"
        ? Math.round(spec.yOff * scale)
        : Math.floor((mh * 0.5) - (h * 0.5));

    return { w: w, h: h, rx: rx, ry: ry, x: mx + rx, y: my + ry, comp: spec.comp };
}
