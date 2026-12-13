# Profile: `halo` *(Golden Ratio — $\varphi = 1.6180339887$)*

`halo` aligns every Quickshell surface, Hyprland (`.lua`) gap/radius, Kitty & Ghostty terminal padding/line-height, Waybar CSS geometry, and Hyprlock dimensions to the **Golden Ratio** ($\varphi = \frac{1+\sqrt{5}}{2} \approx 1.61803$) snapped onto an integer **Fibonacci pixel lattice**:
$$\{2,\; 3,\; 5,\; 8,\; 13,\; 21,\; 34,\; 55,\; 89,\; 144,\; 233,\; 377,\; 610,\; 987\}$$

Calibrated for your `2560x1440` `eDP-1` display (`Xft.dpi: 120`, scale `1`).

---

## 1. Radius & Concentric Nesting (`r_inner = r_outer - pad`)
| Token | Value (px) | Step Ratio | Error vs $\varphi$ | Concentric Match |
|---|---:|---:|---:|---|
| `radius.xs` | **5** | — | — | `13 - 8 = 5` |
| `radius.sm` | **8** | `8 / 5 = 1.600` | `1.1%` | `21 - 13 = 8` (`DeviceRow`, badges) |
| `radius.md` | **13** | `13 / 8 = 1.625` | `0.4%` | `34 - 21 = 13` (inner cards, power tiles, Waybar pills) |
| `radius.lg` | **21** | `21 / 13 = 1.615` | **`0.17%`** | Primary cards & `hypr.rounding = 21` |
| `radius.xl` | **34** | `34 / 21 = 1.619` | **`0.06%`** | Expanded drawers (`NotificationPill`, `StatusPill`, launcher footer) |
| `radius.pill` | **27** | — | — | `floor(55 / 2)` capsule |

---

## 2. Spacing & Padding Lattice
| Token | Value (px) | Step Ratio | Error vs $\varphi$ | Usage |
|---|---:|---:|---:|---|
| `gap.xxs` | **2** | — | — | Tight title/subtitle pairs |
| `gap.xs` | **3** | `3 / 2 = 1.500` | `7.3%` | Micro icon-value pairs, Kitty vertical margin |
| `gap.sm` | **5** | `5 / 3 = 1.667` | `3.0%` | `Theme.gap`, Hyprland `gaps_in = 5` (`10 px` seam), Kitty horizontal margin |
| `gap.md` | **8** | `8 / 5 = 1.600` | `1.1%` | `Theme.gapMd`, `bar.marginBottom` |
| `gap.lg` | **13** | `13 / 8 = 1.625` | `0.4%` | `Theme.gapLg`, `pad.md = 13`, terminal vertical pad |
| `pad.lg` | **21** | `21 / 13 = 1.615` | **`0.17%`** | Drawer padding, terminal horizontal pad (`21 / 13 = 1.615`) |

---

## 3. Cube-Root Golden Typography ($\varphi^{1/3} \approx 1.1740$)
Because `eDP-1` (`2560x1440`) runs with `Xft.dpi: 120` (`text-scaling-factor 1.25`), the `s₀ = 10 · (√φ)ⁿ` scale pushed UI and terminal text too large (`13–16 px` body/labels). Switching to the **Cube-Root Golden Scale** $s_n = 9 \cdot \varphi^{n/3}$ preserves **exact $\varphi = 1.618$ jumps every 3 steps** while keeping sizes crisp:

| Step $n$ | Exact $9\varphi^{n/3}$ | Snapped (px) | 3-Step Ratio ($\varphi$) | Tokens |
|---:|---:|---:|---:|---|
| `0` | `9.00` | **9** | — | `font.badge` |
| `1` | `10.57` | **11** | — | `font.caption`, `ghostty.fontSize`, `waybar.windowFontSize` |
| `2` | `12.40` | **12** | — | `font.body`, `font.bar`, `kitty.fontSize`, `waybar.fontSize` |
| `3` | `14.56` | **15** | `15 / 9 = 1.667` | `font.label`, `font.title`, `font.heading` |
| `4` | `17.10` | **17** | `17 / 11 = 1.545` | `font.subtitle`, `font.search`, `hyprlock.dateSize` |
| `5` | `20.07` | **20** | `20 / 12 = 1.667` | `font.section`, `font.mediaTitle` |
| `6` | `23.56` | **24** | `24 / 15 = 1.600` | `font.greeting` |
| `8` | `32.47` | **32** | `32 / 20 = 1.600` | `font.clockSm` |
| `9` | `38.12` | **38** | `38 / 24 = 1.583` | `font.clock` |
| `11` | `52.54` | **53** | `53 / 32 = 1.656` | `font.timer` |
| `12` | `61.69` | **62** | `62 / 38 = 1.632` | `font.display` |
| lock | `78` / `377` | **78** / **377** | `78 / 48 = 1.625`, `377 / 233 = 1.618` | `hyprlock.clockSize` / `font.lockClock` |

---

## 4. Cross-App Synchronization
| App | Driven Keys | Ratio Proof |
|---|---|---|
| **Quickshell (`~/.cache/wallust/quickshell-shape.json`)** | Live `FileView` in `theme/Theme.qml` (`qml.blur = false`, `surfaceAlpha = 1.0`) | `987 / 610 = 1.6180`, `841 / 520 = 1.6173`, `945 / 585 = 1.6154`, `117 / 72 = 1.6250`, `377 × 89` (`55` art); solid matte surfaces |
| **Hyprland (`hypr/shape.lua`)** | `gaps_in = 5` (`10 px` seam), `gaps_out = 16`, `rounding = 21`, `blur = { enabled = true, size = 3, passes = 2, vibrancy = 0.146 }` | `16 / 10 = 1.600`; `vibrancy = 1/φ⁴`; `rounding = 21` matches QML `radius.lg` |
| **Kitty (`kitty/shape.conf`)** | `font_size 12`, `window_padding_width 13 21`, `window_margin_width 3 5`, `modify_font cell_height 127%` | `21 / 13 = 1.615`, `5 / 3 = 1.667`, `127% = √φ` |
| **Ghostty (`ghostty/shape.conf`)** | `font-size = 11`, `window-padding-x = 21`, `window-padding-y = 13`, `adjust-cell-height = 27%` | `21 / 13 = 1.615`, `+27% = √φ - 1` |
| **Waybar (`waybar/style.css` overlay)** | `font-size: 12px` (`#window: 11px`), radii `21px` / `13px`, `padding: 0 13px` / `21px`, `margin: 5px 3px` | `21 / 13 = 1.615`, `5 / 3 = 1.667` |
| **Hyprlock (`hypr/hyprlock.conf`)** | `image size = 233`, `clock = 78`, `date = 17`, `input = 233 × 55`, `rounding = 21` | `233 / 144 = 1.618`, `78 / 48 = 1.625` |
