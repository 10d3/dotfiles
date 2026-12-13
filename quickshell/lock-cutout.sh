#!/usr/bin/env bash
# build the lock screen's subject cutout for a wallpaper (via rembg, since
# colour-keying falls apart when the subject and background share a hue).
# the lock draws the wallpaper, then the cutout on top, so the clock ends up
# behind the subject.
#
# usage: lock-cutout.sh <image>   (no argument: the current awww wallpaper)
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

# drop files for wallpapers we're no longer using
find "$CACHE" -maxdepth 1 -name 'fg-*.png' ! -name "fg-${hash}.png" -delete 2>/dev/null || true

# the lock reads this to know what to draw
printf '{"wallpaper":"%s","cutout":"%s"}\n' "$img" "$out" > "${CACHE}/current.json"
