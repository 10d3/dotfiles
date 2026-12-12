#!/usr/bin/env bash
# profile-switch.sh — pick a profile from a rofi menu and apply it.
# Applies the profile to the current wallpaper (kept in ~/.cache/wallust).
set -euo pipefail

WALLUST_DIR="${HOME}/.config/wallust"
PROFILES="${WALLUST_DIR}/profiles"
CACHE="${HOME}/.cache/wallust"

names="$(find "$PROFILES" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)"
[[ -z "$names" ]] && { echo "no profiles in ${PROFILES}" >&2; exit 1; }

cur="$(cat "$CACHE/current-profile" 2>/dev/null || true)"
sel="$(printf '%s\n' "$names" | rofi -dmenu -i -p "Profile" \
        -theme-str 'window { width: 420px; }' ${cur:+-a "$cur"})" || true
[[ -z "${sel:-}" ]] && exit 0

wp="$(cat "$CACHE/current-wallpaper" 2>/dev/null || true)"
exec "${WALLUST_DIR}/profile-apply.sh" "$sel" "$wp"
