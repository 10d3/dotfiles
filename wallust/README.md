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
| `profile-switch.sh` | rofi menu to switch profile |
| `theme-from-image.sh <img> <out.json>` | derive a wallust theme from an image |

## Profiles — a full look per wallpaper

A profile bundles everything that makes a "look", in `profiles/<name>/`:

    profile.conf   PALETTE=<wallust-theme|image>   [WALLPAPER=<default image>]
    hypr.lua       Lua appended to hyprland.lua (hl.config{...}) — rounding, gaps, blur
    overrides/<x>  CSS injected into wallust template <x> (e.g. waybar.css)

`hypr.lua` and `overrides/` are injected into the **templates** between markers, so
they survive every render and stay consistent with `sync-templates.py`. Applying a
profile first clears the previous injections, so switching never stacks them.

Shipped profiles: `auto` (palette from the image), `golden`, `mac`, `minimal`.

### Which wallpaper gets which profile

`wallpaper-profiles.conf` maps a wallpaper filename (globs allowed) to a profile,
first match wins:

    ayu-dark.png   = mac
    blood-moon.png = minimal
    *              = auto

The qs wallpaper picker (via `picker-apply.sh`) resolves this automatically when
you pick a wallpaper. To switch a
look without changing wallpaper: `profile-switch.sh` (SUPER+SHIFT+P).

### Hyprland note

This config uses Hyprland's **Lua parser**. `hyprctl keyword` does *not* work
(it errors: "keyword can't work with non-legacy parsers. Use eval"). Per-profile
Hyprland settings therefore go through `hypr.lua`, applied by a `hyprctl reload`.
