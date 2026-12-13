# Profile: `vesper` *(Harmonic `3:2` Perfect Fifth + `5:4` Major Third)*

`vesper` is built on **rational musical harmony**: **Perfect Fifths (`3:2 = 1.500`)** govern containers, cards, terminal padding, Hyprland seams, and animations, while **Major Thirds (`5:4 = 1.250`)** set terminal line rhythm and **`9.5 · (3/2)^(n/3)`** anchors typography for `2560x1440` `eDP-1` (`Xft.dpi: 120`).

---

## 1. Radius, Padding & Concentric Harmony ($r_{\text{inner}} = r_{\text{outer}} - p$)

| Token | Value (px) | Ratio / Proof | Concentric Match |
|---|---:|---|---|
| `radius.xs` | **3** | `9 (md) - 6 (pad.sm) = 3` | Hairline chips, gauges |
| `radius.sm` | **6** | `2 × 3` | `DeviceRow`, small buttons |
| `radius.md` | **9** | `9 / 6 = 1.500` (**`3:2`**) | Inner cards (`27 - 18 = 9`, `15 - 6 = 9`) |
| `radius.lg` | **15** | `15 / 9 = 1.667` | Outer cards & `hypr.rounding = 15` |
| `radius.xl` | **27** | `27 / 18 = 1.500` (**`3:2`**) | Expanded drawers (`9 + 18 = 27`) |
| `radius.pill` | **24** | `48 / 2 = 24` | Bar capsules (`bar.height = 48`) |
| `pad` | **6 / 12 / 18** | `18 / 12 = 1.500`, `12 / 6 = 2.000` | Terminal & card padding |
| `gap` | **2 / 3 / 4 / 6 / 9** | `6 / 4 = 1.500`, `9 / 6 = 1.500` | Inline & section spacing |

---

## 2. Cube-Root Fifth Typography ($9.5 \cdot (3/2)^{n/3}$, every 3 steps = `3:2`)

- **`10`** (`badge`) → **`11`** (`caption`, `ghostty`, `waybar.windowFontSize`) → **`12`** (`body`, `bar`, `kitty`, `waybar`) → **`14`** (`label`, `title`, `heading`) → **`16`** (`subtitle`, `hyprlock.dateSize`) → **`19`** (`search`, `section`) → **`21`** (`mediaTitle`, `21 / 14 = 1.500`) → **`24`** (`greeting`, `24 / 16 = 1.500`) → **`32`** (`clockSm`) → **`36`** (`clock`, `36 / 24 = 1.500`) → **`48`** (`timer`, `48 / 32 = 1.500`) → **`63`** (`display`, `63 / 42 = 1.500`) → **`72`** (`hyprlock.clockSize`, `72 / 48 = 1.500`) → **`360`** (`lockClock`, `360 / 240 = 1.500`).

---

## 3. Exact `3:2` (`1.5000`) Shell, Launcher & Card Proportions

- **Bar & Launcher:**
  - `bar.height = 48`, `bar.marginBottom = 8`, `bar.rowHeight = 64` (`48 + 2 × 8`), `bar.exclusiveZone = 60`, `bar.marginX = 160`.
  - `bar.launcherWidth / bar.slotWidth`: **`846 / 564 = 1.5000`** (exact `3:2`).
  - `bar.drawerMaxHeight / bar.pillWidth`: **`780 / 520 = 1.5000`** (exact `3:2`).
  - `LauncherPage` inner grid `(846 - 2 × 18) = 810` × `540` (`5 rows × 108 px`): **`810 / 540 = 1.5000`** (exact `3:2`).
  - App icon `72 px` in `108 px` cell: **`108 / 72 = 1.5000`** (exact `3:2`).
- **Cards, Buttons & Lockscreen:**
  - `MediaButton`: **`48 / 32 = 1.5000`**; `QuickTile`: **`81 / 54 = 1.5000`**; `PowerTile / DeviceRow`: **`54 / 36 = 1.5000`**.
  - `NowPlaying`: `360 × 84` (`cardArt = 56`, **`84 / 56 = 1.5000`**); password pill `240 × 48` (`bottomMargin = 72`, **`72 / 48 = 1.5000`**).
- **Motion (`anim`):** `100 → 150 → 225 ms` (`1.500×`), `lockFadeOut: 300`, `lockFadeIn: 450` (`450 / 300 = 1.500`).

---

## 4. Cross-App Synchronization

| App | Driven Keys | Ratio Proof |
|---|---|---|
| **Quickshell (`quickshell-shape.json`)** | `qml.blur = false`, `qml.surfaceAlpha = 1.0` | Solid matte surfaces (liquid glass stays exclusive to `mac`) |
| **Hyprland (`hypr/shape.lua`)** | `gaps_in = 4` (`8 px` seam), `gaps_out = 12`, `rounding = 15`, `rounding_power = 2.5`, `blur = { enabled = true, size = 3, passes = 1, vibrancy = 0.125 }` | `12 / 8 = 1.500` exact `3:2`; subtle 1-pass studio blur for translucent terminals |
| **Kitty (`kitty/shape.conf`)** | `font_size 12`, `window_padding_width 12 18`, `window_margin_width 4 6`, `modify_font cell_height 125%` | `18 / 12 = 1.500`, `6 / 4 = 1.500`, `125% = 5:4` Major Third |
| **Ghostty (`ghostty/shape.conf`)** | `font-size = 11`, `window-padding-x = 18`, `window-padding-y = 12`, `adjust-cell-height = 25%` | `18 / 12 = 1.500`, `+25% = 5:4` Major Third |
| **Waybar (`waybar/style.css` overlay)** | `font-size: 12px` (`#window: 11px`), radii `15px` / `9px`, `padding: 0 12px` / `18px`, `margin: 4px 3px` | `18 / 12 = 1.500`, `15 / 9 = 1.667` |
| **Hyprlock (`hypr/hyprlock.conf`)** | `image = 216`, `clock = 72`, `date = 16`, `input = 240 × 48`, `rounding = 24` | `216 / 144 = 1.500`, `72 / 48 = 1.500` |
