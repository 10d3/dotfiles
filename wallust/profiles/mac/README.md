# Profile: `mac` *(Liquid Glass, Concentric 8-pt Grid & Squircles)*

`mac` owns the **Liquid Glass** look across Quickshell and Hyprland, governed by Apple's **4-pt / 8-pt concentric grid**, **`16:10` (`1.600`) display ratios**, and Hyprland's continuous **`rounding_power = 4.0` squircle** superellipse (`|x/a|⁴ + |y/b|⁴ = 1`) on `2560x1440` `eDP-1` (`Xft.dpi: 120`).

> **Palette note:** `profile.conf` uses `PALETTE=golden-hour`. Pass `--shape-only` (`~/.config/wallust/profile-apply.sh mac --shape-only`) to keep your current wallpaper palette while switching to the `mac` liquid-glass geometry.

---

## 1. Strict Concentric Nesting ($r_{\text{inner}} = r_{\text{outer}} - p$)

| Token | Value (px) | Concentric Proof | Role |
|---|---:|---|---|
| `radius.xs` | **4** | `12 (md) - 8 (pad.sm) = 4` | Small gauges, chips |
| `radius.sm` | **8** | `16 (lg) - 8 (pad.sm) = 8` | `DeviceRow`, small buttons |
| `radius.md` | **12** | `28 (xl) - 16 (pad.lg) = 12` | Inner cards, Waybar modules, tooltips |
| `radius.lg` | **16** | matches `hypr.rounding = 16` | Primary cards, tiled windows |
| `radius.xl` | **28** | `12 (md) + 16 (pad.lg) = 28` | Expanded drawers (`NotificationPill`, `StatusPill`) |
| `radius.pill` | **26** | `52 / 2 = 26` | Full stadium bar pills (`bar.height = 52`) |

---

## 2. `16:10` (`1.600`) Shell, Launcher & Card Proportions

- **Bar & Drawers:**
  - `bar.height = 52`, `bar.marginBottom = 8`, `bar.rowHeight = 68` (`52 + 2 × 8`), `bar.exclusiveZone = 68`, `bar.marginX = 160`.
  - `bar.launcherWidth / bar.slotWidth`: `960 / 600 = 1.6000` (exact `16:10`).
  - `bar.drawerMaxHeight / bar.pillWidth`: `832 / 520 = 1.6000` (exact `16:10`).
  - `LauncherPage` inner grid `(960 - 2 × 16) = 928` × `580` (`5 rows × 116 px`, `76 px` icons): **`928 / 580 = 1.6000`** (exact `16:10`).
- **Cards & Lockscreen:**
  - `PalettePage` media card: `112 px` height with `pad.md = 12` and `mediaCardArt = 88` (`112 - 2 × 12 = 88`).
  - `NowPlaying`: `400 × 88`, `cardArt = 64` (`88 - 2 × 12 = 64`).
  - Password input: `260 × 48` (`bottomMargin: 80`).
- **Motion (`anim`):** `120 → 200 → 280 → 360 ms` (`+80 ms` linear spring cadence, `lockFadeIn: 600`, `lockFadeOut: 480`).

---

## 3. Typography (4-pt / Desktop HIG Hierarchy)
- `10` (`badge`) → `11` (`caption`, `ghostty`) → `12` (`body`, `bar`, `kitty`, `waybar`) → `13` (`label`) → `14` (`title`) → `15` (`heading`) → `16` (`subtitle`) → `18` (`search`, `hyprlock.dateSize`) → `20` (`section`) → `22` (`mediaTitle`) → `24` (`greeting`) → `32` (`clockSm`) → `38` (`clock`) → `50` (`timer`) → `64` (`display`) → `84` (`hyprlock.clockSize`) → `400` (`lockClock`).

---

## 4. Liquid Glass & Cross-App Sync

| App | Driven Keys | Effect |
|---|---|---|
| **Quickshell (`quickshell-shape.json`)** | `qml.blur = true`, `qml.surfaceAlpha = 0.72` | Enables `BackgroundEffect.blurRegion` + translucent pill/drawer glass |
| **Hyprland (`hypr/shape.lua`)** | `gaps_in = 6` (`12 px` seam), `gaps_out = 12`, `rounding = 16`, `rounding_power = 4.0`, `blur = { enabled = true, size = 6, passes = 2, vibrancy = 0.25 }`, plus soft shadow in `mac/hypr.lua` | Continuous squircle corners, `1:1` seam-to-outer gap, frosted vibrancy |
| **Kitty (`kitty/shape.conf`)** | `font_size 12`, `window_padding_width 12 16`, `window_margin_width 4 4`, `modify_font cell_height 112%` | `16:12` (`4:3`) padding matching `pad.lg × pad.md` |
| **Ghostty (`ghostty/shape.conf`)** | `font-size = 11`, `window-padding-x = 16`, `window-padding-y = 12`, `adjust-cell-height = 12%` | Same `16:12` terminal breathing room |
| **Waybar (`waybar/style.css` overlay)** | `font-size: 12px`, radii `16px` / `12px`, `padding: 0 12px` / `16px`, `margin: 4px 4px` | Concentric pills |
| **Hyprlock (`hypr/hyprlock.conf`)** | `image = 240`, `clock = 84`, `date = 18`, `input = 260 × 48`, `rounding = 24` | Full pill input field |
