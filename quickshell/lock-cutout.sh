#!/usr/bin/env bash
# ── Lock screen cutout ─────────────────────────────────────
# The lock draws the wallpaper, then the same image with its background
# removed on top, so the clock sits behind the subject (depth effect).
# This makes that cutout for a wallpaper using rembg (a real segmenter -
# colour-keying fails when the subject and background share a hue).
# Usage: lock-cutout.sh <image>   (no argument: the current awww wallpaper)
# ──────────────────────────────────────────────────────────
set -euo pipefail

CACHE="${HOME}/.cache/lockscreen"
mkdir -p "$CACHE"

img="${1:-}"
if [[ -z "$img" ]]; then
    img="$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -1)"
fi
[[ -z "$img" || ! -f "$img" ]] && exit 0

hash="$(sha256sum "$img" | cut -c1-16)"
out="${CACHE}/fg-${hash}.png"

if [[ ! -f "$out" ]]; then
    uvx --from "rembg[cpu,cli]" rembg i "$img" "$out" >/dev/null 2>&1 || exit 1
fi

# a small, heavily blurred copy for the background - the sharp subject in front
# of it is what sells the depth effect
blur="${CACHE}/bg-${hash}.jpg"
if [[ ! -f "$blur" ]]; then
    magick "$img" -resize 20% -blur 0x8 "$blur"
fi

# drop files for wallpapers we're no longer using
find "$CACHE" -maxdepth 1 -name 'fg-*.png' ! -name "fg-${hash}.png" -delete 2>/dev/null || true
find "$CACHE" -maxdepth 1 -name 'bg-*.jpg' ! -name "bg-${hash}.jpg" -delete 2>/dev/null || true

# the lock reads this to know what to draw
printf '{"wallpaper":"%s","blurred":"%s","cutout":"%s"}\n' "$img" "$blur" "$out" > "${CACHE}/current.json"
