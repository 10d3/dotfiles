#!/usr/bin/env bash
# ── Wallpaper → wallust palette ────────────────────────────
# Called by the qs wallpaper picker (via its extra-reload hook, which exports
# $WALL = the chosen image). Resolves the profile for that wallpaper and applies
# it: keep the active shape profile by default (with palette derived from $WALL),
# unless wallpaper-profiles.conf explicitly assigns another profile.
# ──────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/wallust"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallust"
PROFILES="${WALLUST_DIR}/profiles"
img="${WALL:-}"

[[ -z "$img" || ! -f "$img" ]] && exit 0

apply_keeping_shape() {
    local active
    active="$(cat "${CACHE}/current-shape" 2>/dev/null || cat "${CACHE}/current-profile" 2>/dev/null || true)"
    [[ -z "$active" || ! -d "${PROFILES}/${active}" ]] && active="strata"
    exec "${WALLUST_DIR}/profile-apply.sh" "$active" "$img" --image-palette
}

# Resolve the profile rule for this wallpaper (see wallpaper-profiles.conf), first match wins.
PROFILE="current"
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

# Generate the lock screen's subject cutout in the background (rembg is slow).
setsid "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/lock-cutout.sh" "$img" >/dev/null 2>&1 &

if [[ "$PROFILE" == "current" || "$PROFILE" == "keep" ]]; then
    apply_keeping_shape
fi

if [[ ! -d "${PROFILES}/${PROFILE}" ]]; then
    echo "picker-apply: unknown profile '${PROFILE}', keeping active shape" >&2
    apply_keeping_shape
fi

exec "${WALLUST_DIR}/profile-apply.sh" "$PROFILE" "$img"
