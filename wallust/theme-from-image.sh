#!/usr/bin/env bash
# theme-from-image.sh <image> <out-theme.json>
# Derive a pywal-format wallust theme from an image, via an isolated probe render.
set -euo pipefail

img="$1"
out="$2"
[[ -f "$img" ]] || { echo "no such image: $img" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/templates"
cat > "$tmp/wallust.toml" <<EOF
[templates]
probe.template = "probe.tpl"
probe.target = "$tmp/out.txt"
EOF
{
    for i in $(seq 0 15); do echo "color${i}={{color${i}}}"; done
    echo 'background={{background}}'
    echo 'foreground={{foreground}}'
    echo 'cursor={{cursor}}'
} > "$tmp/templates/probe.tpl"

wallust run "$img" -d "$tmp" -q -s >/dev/null 2>&1
[[ -s "$tmp/out.txt" ]] || { echo "wallust could not derive a palette from $img" >&2; exit 1; }

python3 - "$tmp/out.txt" "$out" <<'PY'
import json
import sys

vals = {}
with open(sys.argv[1]) as fh:
    for line in fh:
        if "=" in line:
            k, v = line.strip().split("=", 1)
            vals[k.lstrip("- ")] = v.strip().lower()

theme = {
    "name": "Wallpaper",
    "special": {
        "background": vals.get("background", "#1e1e2e"),
        "foreground": vals.get("foreground", "#cdd6f4"),
        "cursor":     vals.get("cursor", "#f9af4f"),
    },
    "colors": {f"color{i}": vals.get(f"color{i}", "#000000") for i in range(16)},
}
with open(sys.argv[2], "w") as fh:
    json.dump(theme, fh, indent=2)
    fh.write("\n")
PY
echo "  ✓ palette from image → $out"
