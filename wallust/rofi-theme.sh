#!/usr/bin/env bash
# ── Rofi theme switcher ───────────────────────────────────
# Lists all available wallust themes (custom + built-in),
# lets you pick one via rofi, applies it instantly.
# ──────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"

# Build the theme list: custom themes first, then built-in favorites
{
    # Custom themes (from your themes/ directory)
    for f in "$WALLUST_DIR/themes"/*.json; do
        name=$(basename "$f" .json)
        echo "  $name (custom)"
    done

    # Curated popular built-in themes
    cat <<'EOF'
Catppuccin-Mocha
Catppuccin-Macchiato
Catppuccin-Frappé
Catppuccin-Latte
Rosé-Pine
Rosé-Pine-Moon
Rosé-Pine-Dawn
Tokyo-Night
Tokyo-Night-Storm
Tokyo-Night-Light
Nord
Dracula
Gruvbox-Dark
Gruvbox-Material-Dark
Everforest-Dark-Hard
Everforest-Dark-Medium
Everforest-Dark-Soft
Kanagawa-Wave
Kanagawa-Dragon
Kanagawa-Lotus
One-Dark
Oxocarbon-Dark
Solarized-Dark
Solarized-Light
GitHub-Dark
GitHub-Light
Monokai-Dark
Monokai-Pro
Monokai-Soda
Doom-One
Oceanic-Next
Ayu-Dark
Ayu-Mirage
Sonokai
Srcery
Palenight
Horizon-Dark
Iceberg
Snazzy
Breeze
EOF
} | rofi -dmenu -i -p "Theme" -theme-str '
    window { width: 420px; }
    listview { lines: 15; }
'

# Nothing selected
[[ -z "${REPLY:-}" ]] && exit 0

# Strip the icon prefix and "(custom)" suffix
THEME=$(echo "$REPLY" | sed 's/^  //' | sed 's/ (custom)$//')

echo "→ Switching to: $THEME"

# Delegate to apply.sh (handles custom + built-in themes)
"$WALLUST_DIR/apply.sh" "$THEME"
