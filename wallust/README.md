# wallust theming

Centralised theming for the whole rice. Palette comes from **wallust**; templates
under `templates/` render to each app's real config (see `wallust.toml`).

## Core rule

**Each app config is its own source of truth. The wallust template is derived and
must follow the config — never the other way round.**

So: edit the config, then run `./sync-templates.py` to bring its template back in
line. `sync-templates.py` snapshots, rewrites the template from the live config
(colours → placeholders), then renders and diffs to prove the round-trip — it
restores and exits non-zero if anything wouldn't match.

## Scripts

| script | what it does |
| --- | --- |
| `apply.sh [theme]` | render a wallust theme everywhere + hot-reload apps (`--reload-only` skips rendering) |
| `sync-templates.py [theme]` | config → template sync, self-verifying |
| `picker-apply.sh <img>` | derive + apply the palette for a wallpaper (called by the qs wallpaper picker) |
| `profile-apply.sh <name> [img]` | apply a profile (palette + style + Hyprland) |
| `profile-switch.sh` | open the Quickshell profile picker (`quickshell ipc call profiles toggle`) |
| `theme-from-image.sh <img> <out.json>` | derive a wallust theme from an image |

## Profiles — a full look per wallpaper

A profile bundles everything that makes a "look", in `profiles/<name>/`:

    profile.conf   PALETTE=<wallust-theme|image>   [WALLPAPER=<default image>]
    shape.json     Single source of truth for radii, gaps, padding, typography, bar, Hyprland, terminals, Hyprlock
    README.md      Mathematical specification and ratio verification for the profile
    hypr.lua       Optional extra Hyprland Lua appended to generated hypr/shape.lua
    overrides/<x>  Optional extra CSS injected into wallust template <x> (e.g. waybar.css)

`profile-apply.sh` propagates `shape.json` across every target:
- **Quickshell**: atomically writes `~/.cache/wallust/quickshell-shape.json` (live-watched by `quickshell/theme/Theme.qml`)
- **Hyprland (Lua)**: writes `hypr/shape.lua` (loaded by `pcall(require, "shape")` at the end of `hyprland.lua`, reloaded via `hyprctl reload`)
- **Kitty & Ghostty**: writes `kitty/shape.conf` (`globinclude shape.conf`) and `ghostty/shape.conf` (`config-file = ?shape.conf`) and signals `SIGUSR1` / `SIGUSR2` (note: already-open terminals keep their old font size until reopened)
- **Waybar & Hyprlock**: injects the profile's CSS block into `templates/waybar.css` and updates `templates/hyprlock.conf` geometry

Shipped profiles: `strata` (saved 4px baseline), `halo` ($\varphi \approx 1.618$), `obsidian` ($\sqrt{2}$ matte), `mac` (8-pt squircles + Liquid Glass), `vesper` (3:2 + 5:4 studio), `aurora` (2:1 octave capsules).

Run `profile-apply.sh <name> --shape-only` to switch geometry without re-running `wallust`.

### Which wallpaper gets which profile

`wallpaper-profiles.conf` maps a wallpaper filename (globs allowed) to a profile,
first match wins:

    ayu-dark.png   = mac
    blood-moon.png = obsidian
    *              = current

The qs wallpaper picker (via `picker-apply.sh`) resolves this automatically when
you pick a wallpaper. To switch a
look without changing wallpaper: `profile-switch.sh` (SUPER+SHIFT+P).

### Hyprland note

This config uses Hyprland's **Lua parser**. `hyprctl keyword` does *not* work
(it errors: "keyword can't work with non-legacy parsers. Use eval"). Per-profile
Hyprland settings therefore go through `hypr.lua`, applied by a `hyprctl reload`.
