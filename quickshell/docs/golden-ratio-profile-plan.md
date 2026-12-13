# Golden Ratio Shape Profile Plan & Mathematical Spec

> **Goal:** Make a single per-profile `shape.json` drive **all** geometry, spacing, radii, typography, and motion across **Quickshell (QML)**, **Hyprland**, **Kitty**, **Ghostty**, **Waybar**, and **Hyprlock** via `profile-apply.sh` → `~/.cache/wallust/quickshell-shape.json` + rendered config files—starting with the **Golden Ratio** profile mathematically documented to near-zero drift.

---

## 1. Fire Names for the Profiles

Pick one cohesive naming line across your `profiles/<name>/` folders. Here are three **on-fire** sets tailored to the frosted-glass / pixel-Arch (`makebead`) / wallust setup:

### Option A — Solar / Light Theme *(Recommended)*
- **`solaris`** *(Golden Ratio — $\varphi = 1.618$)*: radiant, sun-proportioned geometry; pairs naturally with `wallust` wallpaper-reactive light.
- **`obsidian`** *(Sharp / Minimal)*: razor-crisp `0–4 px` corners, tight seams, zero softness.
- **`eclipse`** *(Compact / High-Density)*: low-profile bar, minimal outer gaps, max terminal viewport.
- **`aurora`** *(Airy / Pill)*: generous capsule curves, wide floating margins, soft frosted breathing room.

### Option B — Pure Fire / Forge Theme *(Matches `makebead` pixel craft)*
- **`pyre`** or **`ignis-phi`** *(Golden Ratio)*
- **`cinder`** *(Sharp / Brutalist)*
- **`ember`** *(Compact / Dense)*
- **`flare`** *(Airy / Expressive)*

### Option C — Mathematical / Classical
- **`aurea`** *(Golden Ratio — from *Sectio Aurea* / *Divina Proportione*)*
- **`recta`** *(Orthogonal / 0 px sharp)*
- **`strata`** *(Current 4 px multi-layer pill system)*
- **`halo`** *(Extra-rounded floating capsule)*

*(If you want an overarching name for the whole dotfile suite itself, **`aurea`**, **`solaris`**, or **`bead`** fit everything mapped in `graphify`.)*

---

## 2. Mathematical Specification for the Golden Ratio Profile (`solaris` / `aurea`)

### Core Constants
$$\varphi = \frac{1 + \sqrt{5}}{2} \approx 1.6180339887 \qquad \sqrt{\varphi} \approx 1.2720196495$$

To avoid blurry fractional pixels while preserving exact $\varphi$ ratios, every pixel dimension snaps to the **Fibonacci pixel lattice**, where consecutive terms satisfy $F_{n+1} / F_n \to \varphi$:
$$\{3,\; 5,\; 8,\; 13,\; 21,\; 34,\; 55,\; 89,\; 144,\; 233,\; 377,\; 610,\; 987\}$$

---

### A. Spacing & Padding ($\varphi$ Fibonacci Lattice)
| Token | Value (px) | Ratio to Previous | Error vs $\varphi$ | Where Used |
|---|---:|---:|---:|---|
| `gap.xs` | **3** | — | — | Micro inline spacing (dots, compact icon-text) |
| `gap.sm` | **5** | `5 / 3 = 1.667` | `3.0%` | Tight icon-label pairs, grid gutters |
| `gap.md` | **8** | `8 / 5 = 1.600` | `1.1%` | Standard element spacing (`barRow`, `NotificationPill`, cards) |
| `gap.lg` | **13** | `13 / 8 = 1.625` | `0.4%` | Section spacing (`ColumnLayout`, `LauncherPage`) |
| `pad.sm` | **8** | — | — | Tight button/badge horizontal padding |
| `pad.md` | **13** | `13 / 8 = 1.625` | `0.4%` | Card & bar inner padding (`StatusPill`, cards) |
| `pad.lg` | **21** | `21 / 13 = 1.615` | **`0.17%`** | Drawer & hero card padding (`NotificationPill`, weather card) |

---

### B. Border Radii & Concentric Corner Rule
A classic geometric bug is giving an outer panel and an inner card the same radius (creating uneven corner thickness). Where nested cards have padding $p$, the ideal inner radius is $r_{\text{inner}} \approx r_{\text{outer}} - p$:

| Token | Value (px) | Ratio to Previous | Error vs $\varphi$ | Concentric / Visual Role |
|---|---:|---:|---:|---|
| `radius.xs` | **5** | — | — | Battery inner gauge, badges, small chips |
| `radius.sm` | **8** | `8 / 5 = 1.600` | `1.1%` | `DeviceRow`, small buttons (`21 - 13 = 8` concentric match!) |
| `radius.md` | **13** | `13 / 8 = 1.625` | `0.4%` | Inner cards, launcher cells, power tiles (`21 - 8 = 13` concentric!) |
| `radius.lg` | **21** | `21 / 13 = 1.615` | **`0.17%`** | Primary cards & Hyprland window corners |
| `radius.xl` | **34** | `34 / 21 = 1.619` | **`0.06%`** | Expanded drawer shells (`NotificationPill`, `StatusPill`, `bottomBar`) |
| `radius.pill` | **27** *(or `height / 2`)* | — | — | True stadium capsule when `bar.height = 55` (`55 / 2 = 27.5`) |

> **Concentric Check:** Drawer outer `radius.xl = 34` with `pad.lg = 21` yields $34 - 21 = 13$ (`radius.md`), and card outer `radius.lg = 21` with `pad.md = 13` yields $21 - 13 = 8$ (`radius.sm`). Every nested layer aligns concentrically *and* stays on the Fibonacci lattice.

---

### C. Typography Scale (Half-Golden $\sqrt{\varphi} \approx 1.2720$)
Stepping by raw $\varphi$ (`1.618×`) at every UI level leaves no sizes between `13 px` and `21 px`. Using the **Half-Golden modular scale** $s_n = 10 \cdot (\sqrt{\varphi})^n$ means **every 2 steps equals exact $\varphi$** (`10 → 16 → 26 → 42 → 69` and `13 → 21 → 34 → 55`):

| Step $n$ | Formula $10(\sqrt{\varphi})^n$ | Snapped (px) | 2-Step Ratio | Token Role |
|---:|---:|---:|---:|---|
| `0` | `10.00` | **10** | — | `font.badge` (shortcut/count badges) |
| `1` | `12.72` | **13** | — | `font.caption` / `font.body` / `font.bar` (base readable UI + terminal) |
| `2` | `16.18` | **16** | `16 / 10 = 1.600` | `font.label` / `font.title` (card titles, tile labels, bar clock) |
| `3` | `20.58` | **21** | `21 / 13 = 1.615` | `font.heading` / `font.search` (section headers, search input, media title) |
| `4` | `26.18` | **26** | `26 / 16 = 1.625` | `font.greeting` (`"Good morning, Rley"`) |
| `5` | `33.30` | **34** | `34 / 21 = 1.619` | `font.clockSm` (`PalettePage` header clock, legacy clock) |
| `7` | `53.88` | **55** | `55 / 34 = 1.618` | `font.timer` (pomodoro / big timer) |
| `8` | `68.54` | **68** *(or 69)* | `68 / 42 = 1.619` | `font.display` (`StatusPage` weather temperature) |

---

### D. Bar, Drawers, Launcher & Lockscreen Geometry
| Component | Golden Value | Mathematical Justification |
|---|---:|---|
| **Bar height** (`bar.height`) | **55 px** | Fibonacci `55` (`34 px` inner content + `21 px` breathing; `55 / 34 = 1.618`) |
| **Bar bottom margin** (`bar.marginBottom`) | **8 px** | Fibonacci `8`; `exclusiveZone = 55 + 8 + 5 = 68` (or `55 + 13 = 68`) |
| **Bar outer side margins** (`bar.marginX`) | **144 px** | On `1920 px`: `1920 / φ⁴ ≈ 280 px` total → **`144 px`** per side (`1920 - 288 = 1632 px` usable bar) |
| **Collapsed `NotificationPill` width** | **520 px** *(or **610 px**)* | With `610 px` (`shell.qml` slot is currently `620 px`) → expanded Launcher **`987 px`** (`987 / 610 = 1.6180` exact!) |
| **`LauncherPage` grid** | **`945 × 584` (or `987` shell)** | `945 / 584 = 1.618`; e.g., **5 rows × `117 px`** (or 4 rows × `144 px` = `576 px`, `932 / 576 = 1.618`) |
| **`NotificationPill` / `StatusPill` max height** | **841 px** *(for `520 px` width)* | `520 × φ = 841.36` (golden portrait drawer) |
| **`QuickTile` height** | **89 px** | Fibonacci `89` (`240 × 89` tile, `55 px` icon/inner proportion `89 / 55 = 1.618`) |
| **`NowPlaying` lock card** | **`377 × 89` (or `377 × 144`)** | `377 / 233 = 1.618`; `55 × 55` album art inside `89 px` card (`89 / 55 = 1.618`) |
| **`LockSurface` clock** | **412 px** *(or **377 px**)* | On `1080 p`: `1080 / φ² = 412.5 px` clock height, or Fibonacci `377 px` |
| **`LockSurface` password pill** | **`233 × 55`**, `bottomMargin: 89` | `233 / 144 = 1.618`, `233 × 55` Fibonacci pair, `89` bottom margin (`144 / 89 = 1.618`) |
| **`lock-test.qml` preview** | **`960 × 540`** *(kept `16:9`)* | Matches `1920 × 1080` monitor aspect ratio at `0.5×` |

---

### E. Motion Timings ($\varphi$-Stepped ms)
| Token | Value (ms) | Ratio | Role |
|---|---:|---:|---|
| `anim.fast` | **110** | — | Hover, color fade |
| `anim.normal` | **180** | `180 / 110 = 1.636` (`1.1%` off $\varphi$) | Panel reveal, tile borders |
| `anim.slow` | **290** | `290 / 180 = 1.611` (`0.4%` off $\varphi$) | Spring/drawer expansion |
| `anim.lock` | **470** | `470 / 290 = 1.621` (`0.2%` off $\varphi$) | Lockscreen fade-in/out |

---

### F. Cross-App Mapping (Hyprland, Kitty, Ghostty, Waybar, Hyprlock)

1. **Hyprland (`general:gaps_in`, `general:gaps_out`, `decoration:rounding`)**
   - In Hyprland, `gaps_in` applies per window edge, so the **visible seam between two adjacent windows is $2 \times \text{gaps\_in}$**.
   - Setting `gapsIn = 8` (`16 px` visible seam) and `gapsOut = 26` gives **$26 / 16 = 1.625$** (`0.4%` off $\varphi$), or compact `gapsIn = 5` (`10 px` seam) and `gapsOut = 16` (**$16 / 10 = 1.600$**).
   - Recommended for `solaris`: **`gapsIn: 5, gapsOut: 16, rounding: 21`** (or **`gapsIn: 8, gapsOut: 26, rounding: 21`** for airier framing; `rounding: 21` matches `radius.lg` in QML!).
   - Also sync `general:border_size` (`1` or `2`) and `decoration:blur:size` / `passes` so `BackgroundEffect.blurRegion` behind pills matches window blur.

2. **Kitty (`kitty.conf` include or generated `shape.conf`)**
   - `window_padding_width 13 21` (13 px vertical, 21 px horizontal → $21 / 13 = 1.615$!)
   - `font_size 13` (matches `font.body = 13`; or `11.5`–`13.0` depending on DPI)
   - `adjust_line_height 127%` (uses $\sqrt{\varphi} \approx 1.272$ so terminal rows stay legible without overly tall gaps!)
   - Trigger live reload via `kill -SIGUSR1 $(pgrep -x kitty)` (existing windows update padding/colors; font size updates on newly launched windows per terminal limitation).

3. **Ghostty (`config` include `shape.conf`)**
   - `window-padding-x = 21`, `window-padding-y = 13` ($21 / 13 = 1.615$)
   - `window-padding-balance = true`
   - `font-size = 13`
   - `adjust-cell-height = 27%` ($\sqrt{\varphi} - 1 \approx 0.272$)
   - Trigger live reload via `kill -SIGUSR2 $(pgrep -x ghostty)` (or Ghostty's `reload_config` signal/keybind).

4. **Waybar (`style.css` / `config.jsonc` generated fragment, if kept in sync)**
   - Bar `height: 55`, `margin-bottom: 8`, `margin-left/right: 144`
   - `border-radius: 27px` (pills) / `21px` (drawers)
   - `padding: 8px 13px`, `font-size: 13px`
   - Reload via `kill -SIGUSR2 $(pgrep -x waybar)`.

5. **Hyprlock (`hyprlock.conf` generated fragment, if used alongside `lock.qml`)**
   - `input-field` `size = 233, 55`, `rounding = 21` (or `27`)
   - `label` clock `font_size = 144` (or `233` depending on font metrics), `position` anchored to golden vertical third (`-144` / `+144`).

---

## 3. Proposed `shape.json` Schema (v1)

Putting all derived values into one schema prevents any target app from inventing its own math:

```json
{
  "name": "solaris",
  "title": "Solaris (Golden Ratio)",
  "ratio": 1.6180339887,
  "radius": { "xs": 5, "sm": 8, "md": 13, "lg": 21, "xl": 34, "pill": 27 },
  "gap":    { "xs": 3, "sm": 5, "md": 8, "lg": 13 },
  "pad":    { "sm": 8, "md": 13, "lg": 21 },
  "font":   { "badge": 10, "caption": 13, "body": 13, "bar": 13, "label": 16, "title": 16, "heading": 21, "search": 21, "greeting": 26, "clockSm": 34, "timer": 55, "display": 68, "lockClock": 377 },
  "bar":    { "height": 55, "marginBottom": 8, "marginX": 144, "exclusiveZone": 68, "pillWidth": 610, "launcherWidth": 987, "launcherGridHeight": 576, "drawerMaxHeight": 841 },
  "lock":   { "cardWidth": 377, "cardHeight": 89, "inputWidth": 233, "inputHeight": 55, "inputBottomMargin": 89, "clockTopMargin": 144 },
  "anim":   { "fast": 110, "normal": 180, "slow": 290, "lock": 470 },
  "hypr":   { "rounding": 21, "gapsIn": 5, "gapsOut": 16, "borderSize": 1 },
  "term":   { "fontSize": 13, "padX": 21, "padY": 13, "cellHeightPct": 27 }
}
```

---

## 4. Implementation Plan (Zero Drift Across Targets)

### Phase 1 — Profile Docs & `shape.json` Store
1. Create `profiles/<name>/README.md` (exact ratio table + math proof for each profile) and `profiles/<name>/shape.json` starting with **`solaris`** (Golden Ratio) and **`strata`** (current 4 px grid preserved cleanly as a baseline profile so nothing is lost).

### Phase 2 — Quickshell Live Shape Engine (`~/.config/quickshell`)
1. **[Theme.qml](../theme/Theme.qml)**:
   - Add a second `FileView` + `150 ms` debounce `Timer` watching `Quickshell.env("HOME") + "/.cache/wallust/quickshell-shape.json"` (identical pattern to `paletteFile`), with full built-in fallbacks so QML always boots even if the cache file doesn't exist yet.
   - Expose all shape tokens (`radiusXs..radiusXl`, `radiusPill`, `gapXs..gapLg`, `padSm..padLg`, `pillHeight`, `barMarginBottom`, `barMarginX`, `exclusiveZone`, `pillWidth`, `launcherWidth`, `launcherGridHeight`, `drawerMaxHeight`, `font*`, `animFast..animLock`, `lock*`).
2. **Eliminate hardcoded shape constants in QML** so every component responds live when `shape.json` changes:
   - [shell.qml](../shell.qml): bind `margins.left/right/bottom`, `exclusiveZone`, `barRow`/`barMask` height, `notifSlot.preferredWidth` (`Theme.pillWidth`).
   - [Pill.qml](../theme/Pill.qml): replace hardcoded `46` / `24` with `Theme.pillHeight` / `Theme.pad * 2`.
   - [NotificationPill.qml](../modules/NotificationPill.qml) & [StatusPill.qml](../modules/StatusPill.qml): bind widths, max expanded heights, tab pill sizes, icon/badge sizes, and spacing to `Theme.*`.
   - [LockSurface.qml](../modules/LockSurface.qml) & [NowPlaying.qml](../modules/NowPlaying.qml): import `../theme` in `LockSurface.qml` and bind clock size/margins, password pill (`233 × 55`), card geometry, and animation durations to `Theme.*`.
   - [LauncherPage.qml](../pages/LauncherPage.qml), [PalettePage.qml](../pages/PalettePage.qml), [StatusPage.qml](../pages/StatusPage.qml), [NotificationsPage.qml](../pages/NotificationsPage.qml), [QuickTile.qml](../pages/QuickTile.qml), [DeviceRow.qml](../pages/DeviceRow.qml), [MediaButton.qml](../pages/MediaButton.qml), [PillSlider.qml](../pages/PillSlider.qml), [ArchButton.qml](../modules/ArchButton.qml), [Weather.qml](../modules/Weather.qml): replace remaining raw pixel numbers (`120`, `56`, `80`, `40`, `58`, `114`, `24`, `32`, `64`, etc.) with `Theme.*` tokens or proportional derivations.

### Phase 3 — `profile-apply.sh` & Multi-App Templates (`~/dotfiles`)
1. Build `profile-apply.sh <profile>` using `jq` (or Python) to validate `shape.json`, atomically write `~/.cache/wallust/quickshell-shape.json` (temp file + `mv` so `FileView` never sees a truncated partial read), and render:
   - **Hyprland**: write `~/.config/hypr/shape.conf` (`source = ~/.config/hypr/shape.conf` in `hyprland.conf`) **and** immediately run `hyprctl --batch "keyword general:gaps_in ... ; keyword general:gaps_out ... ; keyword decoration:rounding ..."` for instant zero-restart updates.
   - **Kitty**: render `~/.config/kitty/shape.conf` (`include shape.conf` in `kitty.conf`) and send `SIGUSR1` to running `kitty`.
   - **Ghostty**: render `~/.config/ghostty/shape.conf` (`config-file = shape.conf` in `config`) and send `SIGUSR2` to running `ghostty`.
   - **Waybar** / **Hyprlock**: render from template placeholders (`{{radius.lg}}`, `{{pad.md}}`, etc.) into generated config/style files and `SIGUSR2` Waybar.

---

## 5. Workspace Scope Note
- Currently only `/home/rley/.config/quickshell` (`-> /home/rley/dotfiles/quickshell`) is mounted in this workspace, so this plan lives under `quickshell/docs/`.
- **Phase 2 (QML + Quickshell docs)** can be implemented here directly; **Phase 1 & Phase 3** across `/home/rley/dotfiles` (`hypr`, `kitty`, `ghostty`, `waybar`, `profile-apply.sh`) require adding `/home/rley/dotfiles` as a workspace (or moving `docs/` to `/home/rley/dotfiles/docs/` from there).
