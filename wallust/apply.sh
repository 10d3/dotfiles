#!/usr/bin/env bash
# ── wallust apply script ──────────────────────────────────
# Usage: ~/.config/wallust/apply.sh [theme-name]
#        ~/.config/wallust/apply.sh --reload-only
#
#   theme-name defaults to "golden-hour" if not given.
#   --reload-only skips rendering and just signals apps to reload — used by the
#   wallpaper flow (which renders via `wallust run` itself).
#
# This regenerates ALL themed configs from templates and hot-reloads apps.
# ──────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"

MODE="apply"
if [[ "${1:-}" == "--reload-only" ]]; then
    MODE="reload"
    shift
fi
THEME="${1:-golden-hour}"
THEME_FILE="${WALLUST_DIR}/themes/${THEME}.json"

if [[ "$MODE" == "apply" ]]; then
    echo "→ Applying theme: ${THEME}"

    # Record the active palette source so sync-templates.py knows what is live.
    mkdir -p "${HOME}/.cache/wallust"
    echo "${THEME}" > "${HOME}/.cache/wallust/current-theme"

    # 0. Safety net — snapshot every template target before overwriting it, so a
    #    bad template can never silently destroy a hand-tuned config.
    BK_DIR="${HOME}/.cache/wallust/backups/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BK_DIR"
    for t in "${HOME}/.config/waybar/style.css" \
             "${HOME}/.config/hypr/hyprland.lua" \
             "${HOME}/.config/kitty/kitty.conf" \
             "${HOME}/.config/swaync/style.css" \
             "${HOME}/.config/hypr/hyprlock.conf" \
             "${HOME}/.config/ghostty/config.ghostty" \
             "${HOME}/.config/htop/htoprc"; do
        [[ -f "$t" ]] && cp -f "$t" "${BK_DIR}/$(echo "$t" | tr '/' '_')"
    done
    echo "  ✓ snapshot → ${BK_DIR}"

    # 1. Run wallust to render all templates
    if command -v wallust &>/dev/null; then
        if [[ -f "$THEME_FILE" ]]; then
            wallust cs -f pywal "$THEME_FILE" -q -s
        else
            wallust cs "$THEME" -q -s
        fi
        echo "  ✓ wallust rendered templates"
    else
        echo "  ⚠ wallust not installed — skipping template render"
        echo "    Install: yay -S wallust"
    fi
else
    echo "→ Reload only (render skipped)"
fi

# 2. Signal running apps to hot-reload
echo "→ Reloading applications..."

# Waybar — only restart if it is ALREADY running.
# This setup's bar is quickshell, so spawning waybar here would create a
# second, duplicated bar. Never auto-start it.
if pgrep -x waybar &>/dev/null; then
    pkill waybar && sleep 0.3 && waybar &
    echo "  ✓ waybar restarted"
else
    echo "  - waybar not running (bar = quickshell) — skipped"
fi

# SwayNC (notification daemon)
if pgrep -x swaync &>/dev/null; then
    swaync-client --reload-css 2>/dev/null && echo "  ✓ swaync CSS reloaded" || \
    pkill -USR1 swaync 2>/dev/null && echo "  ✓ swaync reloaded" || \
    echo "  - swaync signal failed (restart manually)"
else
    echo "  - swaync not running"
fi

# Hyprland
if pgrep -x Hyprland &>/dev/null; then
    hyprctl reload 2>/dev/null && echo "  ✓ hyprland config reloaded" || \
    echo "  ⚠ hyprland: border colors need session restart for full effect"
else
    echo "  - hyprland not running"
fi

# Kitty / Ghostty / htop / hyprlock — new instances pick up colors
pgrep -x kitty   &>/dev/null && echo "  - kitty: new windows pick up theme; running ones keep old colors"
pgrep -x ghostty &>/dev/null && echo "  - ghostty: new windows pick up theme; running ones need restart"
echo "  - htop: new instances pick up theme via terminal palette; config regenerated"
echo "  - hyprlock: picks up wallust colors on next lock"

echo ""
if [[ "$MODE" == "apply" ]]; then
    echo "Done! Theme '${THEME}' applied."
    echo "To create a new theme, copy and edit: ${WALLUST_DIR}/themes/golden-hour.json"
else
    echo "Done! Apps reloaded."
fi
