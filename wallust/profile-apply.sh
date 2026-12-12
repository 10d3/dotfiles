#!/usr/bin/env bash
# ── Apply a profile: palette + style overlays + Hyprland settings ──────────
# Usage: profile-apply.sh <profile> [wallpaper-path]
#
# A profile lives in ~/.config/wallust/profiles/<name>/:
#   profile.conf   PALETTE=<wallust-theme|image>   [WALLPAPER=<default path>]
#   hypr.lua       Lua appended to hyprland.lua (hl.config{...}); applied by the
#                  render's `hyprctl reload` and persists across reloads because
#                  it lives in the config. (`hyprctl keyword` does NOT work on
#                  the Lua config parser — it errors "use eval".)
#   overrides/<x>  CSS injected into wallust template <x> (e.g. swaync.css)
#
# Both hypr.lua and overrides are injected into the TEMPLATES (between markers)
# so they survive every render and stay consistent with sync-templates.py.
# ──────────────────────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"
PROFILES="${WALLUST_DIR}/profiles"
TEMPLATES="${WALLUST_DIR}/templates"
CACHE="${HOME}/.cache/wallust"

NAME="${1:-auto}"
WP_ARG="${2:-}"
PDIR="${PROFILES}/${NAME}"

if [[ ! -d "$PDIR" ]]; then
    echo "unknown profile '${NAME}' (no ${PDIR})" >&2
    exit 1
fi

PALETTE="image"
WALLPAPER=""
# shellcheck disable=SC1091
[[ -f "$PDIR/profile.conf" ]] && source "$PDIR/profile.conf"
IMG="${WP_ARG:-${WALLPAPER:-}}"

echo "→ Profile: ${NAME}  (palette: ${PALETTE})"

# ── 1a. clear previous injections ─────────────────────────────────────────
for tmpl in "${TEMPLATES}"/*; do
    [[ -f "$tmpl" ]] || continue
    sed -i '/\/\*PROFILE-OVERLAY-BEGIN\*\//,/\/\*PROFILE-OVERLAY-END\*\//d' "$tmpl"
done
HYPR_TPL="${TEMPLATES}/hyprland.lua"
[[ -f "$HYPR_TPL" ]] && sed -i '/--PROFILE-HYPR-BEGIN/,/--PROFILE-HYPR-END/d' "$HYPR_TPL"

# ── 1b. inject this profile's Hyprland settings ───────────────────────────
if [[ -f "$PDIR/hypr.lua" && -f "$HYPR_TPL" ]]; then
    {
        echo "--PROFILE-HYPR-BEGIN"
        echo "-- injected by profile '${NAME}' — edit profiles/${NAME}/hypr.lua instead"
        cat "$PDIR/hypr.lua"
        echo "--PROFILE-HYPR-END"
    } >> "$HYPR_TPL"
    echo "  ✓ hypr settings ← profiles/${NAME}/hypr.lua"
fi

# ── 1c. inject this profile's CSS overlays ────────────────────────────────
if [[ -d "$PDIR/overrides" ]]; then
    for frag in "$PDIR"/overrides/*; do
        [[ -f "$frag" ]] || continue
        tmpl="${TEMPLATES}/$(basename "$frag")"
        if [[ ! -f "$tmpl" ]]; then
            echo "  ! no template for override '$(basename "$frag")' — skipped"
            continue
        fi
        {
            echo "/*PROFILE-OVERLAY-BEGIN*/"
            cat "$frag"
            echo "/*PROFILE-OVERLAY-END*/"
        } >> "$tmpl"
        echo "  ✓ overlay $(basename "$frag")"
    done
fi

# ── 2. palette (renders templates → targets, then reloads Hyprland) ───────
case "$PALETTE" in
    image)
        if [[ -z "$IMG" ]]; then
            echo "  ! profile '${NAME}' uses palette=image but no wallpaper was given" >&2
            exit 1
        fi
        "${WALLUST_DIR}/theme-from-image.sh" "$IMG" "${WALLUST_DIR}/themes/wallpaper.json"
        "${WALLUST_DIR}/apply.sh" wallpaper
        ;;
    *)
        "${WALLUST_DIR}/apply.sh" "$PALETTE"
        ;;
esac

# ── 3. record state ───────────────────────────────────────────────────────
mkdir -p "$CACHE"
echo "$NAME" > "$CACHE/current-profile"
[[ -n "$IMG" ]] && echo "$IMG" > "$CACHE/current-wallpaper"
echo "✓ profile '${NAME}' applied"
