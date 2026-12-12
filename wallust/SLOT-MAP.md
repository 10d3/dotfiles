# Wallust 16-Color Slot Reference
# 
# When creating a new theme (~/.config/wallust/themes/<name>.json),
# fill in these 16 slots. The templates will pick them up automatically.
#
# Format: slot → semantic-name → where-it's-used
# ─────────────────────────────────────────────────────────

color0       crust       #11111b   waybar: workspace bg, active text
                                    hyprland: inactive window border
                                    kitty:  active tab fg

color1       red         #f38ba8   waybar: power-profile.performance, battery.critical
                                    swaync: critical notifications

color2       green       #a6e3a1   waybar: power-profile.power-saver

color3       yellow      #f9af4f   PRIMARY ACCENT — used everywhere
                                    waybar: active workspace, clock, hover bg
                                    hyprland: active window border
                                    kitty: background_color, active tab bg
                                    swaync: accent, title, buttons

color4       blue        #89b4fa   swaync: low-priority notifications

color5       mauve       #cba6f7   waybar: unused (available)
                                    kitty: background_color, active tab bg

color6       surface0    #313244   waybar: all module backgrounds, window, hover
                                    kitty: inactive tab bg

color7       text        #cdd6f4   waybar: all text, foreground
                                    kitty: inactive tab fg
                                    swaync: body text

color8       surface1    #45475a   waybar: tooltip border, focused workspace

color9       red         #f38ba8   (same as color1 — bright variant)

color10      green       #a6e3a1   (same as color2 — bright variant)

color11      yellow-dark #e5983c   waybar: darker accent tone

color12      blue        #89b4fa   (same as color4 — bright variant)

color13      pink        #f5c2e7   waybar: available accent

color14      lavender    #b4befe   waybar: workspace hover

color15      subtext0    #a6adc8   waybar: workspace inactive text
                                    swaync: secondary text

background   base        #1e1e2e   waybar: tooltip bg, styles deriving from base
                                    swaync: hover bg

foreground   text        #cdd6f4   fallback text color

# ─────────────────────────────────────────────────────────
# How to create a new theme:
#
#   1. Copy: cp themes/golden-hour.json themes/catppuccin-mocha.json
#   2. Edit: change the hex values
#   3. Apply: wallust theme themes/catppuccin-mocha.json
#              ./apply.sh catppuccin-mocha
#
# The wallust.toml config auto-generates these files from templates:
#   ~/.config/waybar/style.css   ← templates/waybar.css
#   ~/.config/hypr/hyprland.lua  ← templates/hyprland.lua
#   ~/.config/kitty/kitty.conf   ← templates/kitty.conf
#   ~/.config/swaync/style.css   ← templates/swaync.css
