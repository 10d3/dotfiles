# Profile: `aurora` *(Octave `2:1` Airy Capsules)*

`aurora` creates spacious floating islands anchored to **2:1 Octave doubling** (`4, 8, 16, 32, 64, 128, 256...`), full `28 px` stadium pills, wide `24 px` outer Hyprland framing, and generous terminal breathing room on `2560x1440` `eDP-1` (`Xft.dpi: 120`), while keeping QML surfaces solid matte (`qml.blur: false`, `surfaceAlpha: 1.0`).

---

## 1. Radius, Padding & Concentric Octave Lattice

| Token | Value (px) | Ratio / Proof | Role |
|---|---:|---|---|
| `radius.xs` | **4** | `2²` | Gauges, chips |
| `radius.sm` | **8** | `2 × 4` | `DeviceRow`, inner nested cards (`24 - 16 = 8`, `32 - 24 = 8`) |
| `radius.md` | **16** | `2 × 8` | Cards, Waybar buttons/tooltips (`24 - 8 = 16`) |
| `radius.lg` | **24** | `16 + 8` | Primary cards & `hypr.rounding = 24` |
| `radius.xl` | **32** | `2 × 16` | Expanded drawers |
| `radius.pill` | **28** | `56 / 2 = 28` | Full semi-circle stadium pills (`bar.height = 56`) |
| `pad` | **8 / 16 / 24** | `16 / 8 = 2.000`, `24` (`3 × 8`) | Terminal & hero card padding |
| `gap` | **2 / 4 / 8 / 12 / 16** | `4/2 = 2.0`, `8/4 = 2.0`, `16/8 = 2.0` | Airy spacing hierarchy |

---

## 2. Fifth-Octave Typography ($9 \cdot 2^{n/5}$, every 5 steps = `2.000×`)

- **`9`** (`badge`) → **`10`** (`caption`) → **`12`** (`body`, `bar`, `kitty`, `waybar`) → **`14`** (`label`, `title`) → **`16`** (`heading`, `subtitle`) → **`18`** (`search`, `section`, `hyprlock.dateSize` = `2 × 9`) → **`21`** (`mediaTitle`) → **`24`** (`greeting` = `2 × 12`) → **`32`** (`clockSm` = `2 × 16`) → **`36`** (`clock` = `2 × 18`) → **`48`** (`timer` = `2 × 24`) → **`64`** (`display` = `2 × 32`) → **`72`** (`hyprlock.clockSize` = `2 × 36`) → **`384`** (`lockClock` = `6 × 64`).

---

## 3. Exact `2:1` (`2.0000`) Shell, Launcher & Card Proportions

- **Bar & Launcher:**
  - `bar.height = 56`, `bar.marginBottom = 8`, `bar.rowHeight = 72` (`56 + 2 × 8`), `bar.exclusiveZone = 72`, `bar.marginX = 128` (`2⁷`).
  - `bar.launcherWidth / bar.slotWidth`: **`1008 / 504 = 2.0000`**.
  - `bar.drawerMaxHeight / bar.pillWidth`: **`920 / 460 = 2.0000`**.
  - `LauncherPage` inner grid `(1008 - 2 × 24) = 960` × `480` (`4 rows × 120 px`): **`960 / 480 = 2.0000`**.
  - App icon `60 px` in `120 px` cell: **`120 / 60 = 2.0000`**.
- **Cards, Buttons & Lockscreen:**
  - `MediaButton`: **`48 / 24 = 2.0000`**; `QuickTile`: **`96 / 48 = 2.0000`**.
  - `NowPlaying`: `416 × 96`, `cardArt = 64` (`96 - 2 × 16 = 64`).
  - Lock input: `256 × 56`, `bottomMargin = 96`, `clockTopMargin = 160`.
- **Motion (`anim`):** `120 → 240 → 360 → 480 ms` (`240 / 120 = 2.0`, `480 / 240 = 2.0`), `lockFadeIn: 600` / `lockFadeOut: 300` (`2.0`).

---

## 4. Cross-App Synchronization

| App | Driven Keys | Ratio Proof |
|---|---|---|
| **Quickshell (`quickshell-shape.json`)** | `qml.blur = false`, `qml.surfaceAlpha = 1.0` | Solid matte surfaces (liquid glass stays exclusive to `mac`) |
| **Hyprland (`hypr/shape.lua`)** | `gaps_in = 6` (`12 px` seam), `gaps_out = 24`, `rounding = 24`, `rounding_power = 2.0`, `blur = { enabled = true, size = 4, passes = 1, vibrancy = 0.125 }` | **`24 / 12 = 2.0000`** exact `2:1` outer frame vs inner seam |
| **Kitty (`kitty/shape.conf`)** | `font_size 12`, `window_padding_width 16 24`, `window_margin_width 4 8`, `modify_font cell_height 120%` | `marginX / marginY = 8 / 4 = 2.0000`, `24 × 16` airy padding |
| **Ghostty (`ghostty/shape.conf`)** | `font-size = 11`, `window-padding-x = 24`, `window-padding-y = 16`, `adjust-cell-height = 20%` | Same `24 × 16` floating cushion |
| **Waybar (`waybar/style.css` overlay)** | `font-size: 12px`, radii `24px` / `16px`, `padding: 0 16px` / `24px`, `margin: 6px 4px` | Full rounded pills |
| **Hyprlock (`hypr/hyprlock.conf`)** | `image = 256`, `clock = 72`, `date = 18`, `input = 256 × 56`, `rounding = 28` | `256 = 2⁸`, `rounding = 56 / 2 = 28` stadium pill |
