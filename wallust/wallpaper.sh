#!/usr/bin/env bash
# ── Wallpaper + palette flow ──────────────────────────────
# Pick a wallpaper, set it with hyprpaper, derive a wallust palette FROM the
# image, save that palette as a theme, then apply it everywhere.
#
# Deriving a real theme file (instead of `wallust run`) keeps a single palette
# source, so sync-templates.py stays correct.
# ──────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"
MONITOR="${WALLPAPER_MONITOR:-eDP-1}"
HYPRPAPER_CONF="${HOME}/.config/hypr/hyprpaper.conf"
THEME_OUT="${WALLUST_DIR}/themes/wallpaper.json"
THUMB_DIR="${HOME}/.cache/wallpaper-thumbs"
WALLPAPER_DIR="${WALLPAPER_DIR:-${HOME}/Pictures/wallpapers}"

# 1. gather images
mapfile -t imgs < <(find "${WALLPAPER_DIR}" -maxdepth 3 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
       -o -iname '*.webp' -o -iname '*.avif' \) 2>/dev/null | sort -u)

if [[ ${#imgs[@]} -eq 0 ]]; then
    echo "no wallpapers found in: ${WALLPAPER_DIR}" >&2
    echo "drop your wallpapers there, or run with WALLPAPER_DIR=/other/dir" >&2
    exit 1
fi

# 2. build the picker: one row per image, with a cached thumbnail as its icon
mkdir -p "$THUMB_DIR"
pic="$THUMB_DIR/list.txt"
: > "$pic"
declare -A LABEL2PATH=()
for img in "${imgs[@]}"; do
    label="$(basename "$img")"
    # disambiguate identical filenames from different folders
    if [[ -n "${LABEL2PATH[$label]:-}" ]]; then
        label="${label}  ·  $(basename "$(dirname "$img")")"
    fi
    LABEL2PATH["$label"]="$img"

    key="$(printf '%s' "$img" | sha1sum | cut -c1-16)"
    thumb="${THUMB_DIR}/${key}.jpg"
    if [[ ! -f "$thumb" || "$img" -nt "$thumb" ]]; then
        magick "$img" -auto-orient -thumbnail '480x270^' -gravity center \
               -extent 480x270 "$thumb" 2>/dev/null || continue
    fi
    printf '%s\0icon\x1f%s\n' "$label" "$thumb" >> "$pic"
done

sel="$(rofi -dmenu -i -p "Wallpaper" -show-icons -theme-str '
    window        { width: 1000px; }
    listview      { columns: 3; lines: 4; }
    element       { orientation: vertical; padding: 8px; }
    element-icon  { size: 240px; }
    element-text  { horizontal-align: 0.5; }
' < "$pic")" || true

rm -f "$pic"
[[ -z "${sel:-}" ]] && exit 0
img="${LABEL2PATH[$sel]:-}"
[[ -z "$img" ]] && exit 0
echo "→ Wallpaper: ${img}"

# 2. set it with hyprpaper, and persist the choice
#    (hyprpaper.conf is its own source of truth — wallust does not manage it)
hyprctl hyprpaper preload "${img}" >/dev/null 2>&1 || true
hyprctl hyprpaper wallpaper "${MONITOR},${img}" >/dev/null 2>&1 || true
if [[ -f "$HYPRPAPER_CONF" ]]; then
    sed -i -E "s|^([[:space:]]*path[[:space:]]*=).*|\1 ${img}|" "$HYPRPAPER_CONF"
fi

# 3. resolve the profile for this wallpaper (see wallpaper-profiles.conf)
PROFILE="auto"
PROFILE_MAP="${WALLUST_DIR}/wallpaper-profiles.conf"
if [[ -f "$PROFILE_MAP" ]]; then
    base="$(basename "$img")"
    while IFS= read -r line; do
        line="${line%%#*}"
        line="$(printf '%s' "$line" | xargs)"
        [[ -z "$line" || "$line" != *=* ]] && continue
        pat="$(printf '%s' "${line%%=*}" | xargs)"
        prof="$(printf '%s' "${line#*=}" | xargs)"
        # shellcheck disable=SC2254
        case "$base" in $pat) PROFILE="$prof"; break ;; esac
    done < "$PROFILE_MAP"
fi
echo "→ Profile: ${PROFILE}"

# 4. apply the profile (palette + style overlays + Hyprland settings)
"${WALLUST_DIR}/profile-apply.sh" "$PROFILE" "$img"
