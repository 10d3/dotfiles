#!/usr/bin/env bash
# ── Wallpaper → wallust palette ────────────────────────────
# Called by the qs wallpaper picker (via its extra-reload hook, which exports
# $WALL = the chosen image). Resolves the profile for that wallpaper and applies
# it: derive a wallust palette FROM the image, then re-render every themed app.
# ──────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"
img="${WALL:-}"

[[ -z "$img" || ! -f "$img" ]] && exit 0

# Resolve the profile for this wallpaper (see wallpaper-profiles.conf), first match wins.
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

# generate the lock screen's subject cutout in the background (rembg is slow)
setsid "${HOME}/.config/quickshell/lock-cutout.sh" "$img" >/dev/null 2>&1 &

exec "${WALLUST_DIR}/profile-apply.sh" "$PROFILE" "$img"
