# Profile: `strata` *(Saved Original Setup)*

This profile preserves your **exact original configuration** across Quickshell, Hyprland (`.lua`), Kitty, Ghostty, Waybar, and Hyprlock prior to applying `halo`.

- **Backup snapshots:**
  - `quickshell` originals: `/home/rley/dotfiles/quickshell/profiles/strata/snapshot/` (also kept as the default fallback values inside `quickshell/theme/Theme.qml`).
  - `hypr/hyprland.lua`, `hypr/hyprlock.conf`, `kitty/kitty.conf`, `ghostty/config.ghostty`, `waybar/style.css`: saved verbatim in [`snapshot/`](./snapshot/).

## Captured Baseline Parameters

| Target | Original Values |
|---|---|
| **Quickshell** | `radius`: `4 / 8 / 12 / 16 / 24` (`pill: 12`), `gap`: `2 / 4 / 8 / 12 / 16`, `pad`: `8 / 12 / 16`, `bar`: `48 px` (`rowHeight: 56`, `marginBottom: 4`, `marginX: 160`, `exclusiveZone: 60`, `slotWidth: 620`, `pillWidth: 520`, `launcherWidth: 970`) |
| **Hyprland (`hyprland.lua`)** | `gaps_in = 5`, `gaps_out = 5`, `border_size = 1`, `rounding = 12`, `rounding_power = 2`, `dim_inactive = true`, `dim_strength = 0.08` |
| **Kitty** | `font_size = 12.0`, `window_padding_width = 4`, `window_margin_width = 4`, `window_margin_height = 2` |
| **Ghostty** | `font-size = 11`, `window-padding-x = 12`, `window-padding-y = 6` |
| **Waybar** | `font-size: 13px` (`#window`: `12px`), `window#waybar`: `12px`, `tooltip`: `8px`, `#workspaces`: `16px` / `12px`, modules: `10px`, `padding: 0 12px` |
| **Hyprlock** | `image size = 250`, `border_size = 3`, `TIME font_size = 86`, `DATE font_size = 20`, `input-field size = 280, 48`, `outline_thickness = 2` |
