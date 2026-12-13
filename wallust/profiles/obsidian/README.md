# Profile: `obsidian` *(DIN $\sqrt{2} \approx 1.41421356$ — Sharp & Matte)*

`obsidian` uses the **DIN / ISO 216 Silver-Paper Ratio** ($\sigma = \sqrt{2} \approx 1.41421$, *Yamato-hi*) where every two steps double exactly ($\sigma^2 = 2.000$). Designed for crisp chamfered corners, zero blur overhead, tight seams, and maximum density on `2560x1440` `eDP-1` (`Xft.dpi: 120`).

---

## 1. Radius & Octave-$\sqrt{2}$ Spacing Lattice

| Token | Value (px) | Step Ratio | 2-Step Ratio ($\times 2$) | Usage |
|---|---:|---:|---:|---|
| `radius.xs` / `gap.xxs` | **2** | — | — | Inner gauges, hairline splits |
| `radius.sm` / `gap.xs` | **3** | `3 / 2 = 1.500` | — | `DeviceRow`, small buttons, Waybar tooltips |
| `radius.md` / `gap.sm` | **4** | `4 / 3 = 1.333` | `4 / 2 = 2.000` | Inner cards, `hypr.rounding = 4`, Waybar bar & modules |
| `radius.lg` / `gap.md` | **6** | `6 / 4 = 1.500` | `6 / 3 = 2.000` | Outer cards, `radius.pill = 6` chamfered pills, `pad.sm` |
| `radius.xl` / `gap.lg` | **8** | `8 / 6 = 1.333` | `8 / 4 = 2.000` | Expanded drawer corners (`pad.md = 8`) |
| `pad.lg` | **12** | `12 / 8 = 1.500` | `12 / 6 = 2.000` | Drawer & hero card inner padding |

> **Concentric & Chamfer Check:** Outer drawer `radius.xl = 8` paired with `pad.md = 8` or `gap.sm = 4` keeps inner `radius.md = 4` razor-aligned, while `radius.pill = 6` turns every bar pill and `MediaButton` into a crisp chamfered rectangle instead of a round capsule.

---

## 2. Sixth-Octave Typography ($9 \cdot 2^{n/6}$, every 3 steps = $\sqrt{2}$)

Every **3 steps** multiplies by $\sqrt{2} \approx 1.4142$, and every **6 steps** doubles (`2.000×`):

| Step $n$ | Exact $9 \cdot 2^{n/6}$ | Snapped (px) | 3-Step Ratio ($\sqrt{2}$) | Tokens |
|---:|---:|---:|---:|---|
| `0` | `9.00` | **9** | — | `font.badge` |
| `1` | `10.10` | **10** | — | `font.caption` |
| `2` | `11.34` | **11** | — | `font.body`, `font.bar`, `kitty`, `ghostty`, `waybar` |
| `3` | `12.73` | **13** | `13 / 9 = 1.444` | `font.label`, `font.title` |
| `4` | `14.29` | **14** | `14 / 10 = 1.400` | `font.heading` |
| `5` | `16.04` | **16** | `16 / 11 = 1.455` | `font.subtitle`, `font.search`, `hyprlock.dateSize` |
| `6` | `18.00` | **18** | `18 / 13 = 1.385` | `font.section`, `font.mediaTitle` (`2 × 9`) |
| `8` | `22.68` | **23** | `23 / 16 = 1.438` | `font.greeting` |
| `10` | `28.57` | **29** | `29 / 20 = 1.450` | `font.clockSm` |
| `11` | `32.07` | **32** | `32 / 23 = 1.391` | `font.clock` (`2 × 16`) |
| `14` | `45.35` | **45** | `45 / 32 = 1.406` | `font.timer` |
| `16` | `57.15` | **57** | `57 / 40 = 1.425` | `font.display` |
| lock | `512 / √2` | **362** | `362 / 256 = 1.414` | `font.lockClock` |

---

## 3. Shell, Launcher, Lockscreen & Motion ($\sqrt{2}$ / Pell Proofs)

- **Bar & Drawers:**
  - `bar.height = 40`, `bar.marginBottom = 4`, `bar.rowHeight = 48`, `bar.exclusiveZone = 48`, `bar.marginX = 128` (`2⁷`).
  - `bar.slotWidth = 594` → `bar.launcherWidth = 840`: **`840 / 594 = 1.4141`** (`0.01%` off $\sqrt{2}$).
  - `bar.pillWidth = 512` → `bar.drawerMaxHeight = 724`: **`724 / 512 = 1.4141`** (`0.01%` off $\sqrt{2}$).
  - `LauncherPage` inner grid `(840 - 2 × 12) = 816` × `576` (`6 rows × 96 px`): **`816 / 576 = 1.4167`** (`0.17%` off $\sqrt{2}$); app icon `68 px` in `96 px` cell: **`96 / 68 = 1.4118`** (`0.17%` off $\sqrt{2}$).
- **Cards & Lockscreen:**
  - `NowPlaying`: `340 × 68` (`50 × √2` × `48 × √2`, `68 / 48 = 1.4167`, `340 / 240 = 1.4167`), `cardArt = 48`.
  - Password input: `240 × 40`, `bottomMargin = 64` (`64 / 45 = 1.422`).
  - `MediaButton`: secondary `32 px`, primary `45 px` (`45 / 32 = 1.406`).
  - `QuickTile`: `68 px` height, `45 px` icon (`68 / 48 = 1.417`).
- **Motion (`anim`):** `85 → 120 → 170 → 240 → 340 ms` (`1.412×`, `1.417×`, `1.412×`, `1.417×` — snappy zero-float transitions).

---

## 4. Multi-App Synchronization

| App | Driven Keys | Ratio Proof |
|---|---|---|
| **Quickshell (`quickshell-shape.json`)** | `qml.blur = false`, `qml.surfaceAlpha = 1.0` | Solid opaque matte surfaces (no liquid glass; `mac` owns frosted glass) |
| **Hyprland (`hypr/shape.lua`)** | `gaps_in = 2` (`4 px` seam), `gaps_out = 6`, `border_size = 2`, `rounding = 4`, `dim_strength = 0.12`, `blur.enabled = false` | `6 / 4 = 1.500`; crisp matte borders with zero GPU blur |
| **Kitty (`kitty/shape.conf`)** | `font_size 11`, `window_padding_width 8 11`, `window_margin_width 2 3`, `modify_font cell_height 119%` | `11 / 8 = 1.375`, `3 / 2 = 1.500`, `119% = 2¹/⁴` |
| **Ghostty (`ghostty/shape.conf`)** | `font-size = 11`, `window-padding-x = 11`, `window-padding-y = 8`, `adjust-cell-height = 19%` | `11 / 8 = 1.375`, `+19% = 2¹/⁴ - 1` |
| **Waybar (`waybar/style.css` overlay)** | `font-size: 11px`, radii `4px` / `3px` / `6px`, `padding: 0 8px` / `11px`, `margin: 3px 2px` | `11 / 8 = 1.375`, `6 / 4 = 1.500`, `3 / 2 = 1.500` |
| **Hyprlock (`hypr/hyprlock.conf`)** | `image size = 226`, `border_size = 2`, `clock = 72`, `date = 16`, `input = 240 × 40`, `rounding = 4` | `226 / 160 = 1.413`, `72 / 51 = 1.412` |
