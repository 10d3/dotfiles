#!/usr/bin/env bash
# ── Apply a profile: palette + shape.json → Quickshell, Hyprland (.lua), Kitty, Ghostty, Waybar, Hyprlock ──
# Usage:
#   profile-apply.sh <profile> [wallpaper-path]
#   profile-apply.sh <profile> [wallpaper-path] [--shape-only] [--image-palette] [--dry-run]
#   profile-apply.sh --list
#
# A profile lives in wallust/profiles/<name>/:
#   profile.conf   PALETTE=<wallust-theme|image>   [WALLPAPER=<default path>]
#   shape.json     Single source of truth for radii, gaps, padding, fonts, bar, Hyprland, terminals, Hyprlock
#   README.md      Mathematical documentation for that profile
#   hypr.lua       Optional extra Hyprland Lua appended to generated shape.lua
#   overrides/<x>  Optional extra CSS injected into wallust template <x> (e.g. waybar.css)
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────
set -euo pipefail

WALLUST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${WALLUST_DIR}/.." && pwd)"
PROFILES="${WALLUST_DIR}/profiles"
TEMPLATES="${WALLUST_DIR}/templates"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallust"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

DRY_RUN=0
SHAPE_ONLY=0
IMAGE_PALETTE=0
NAME=""
WP_ARG=""

usage() {
    cat <<'EOF'
Usage:
  profile-apply.sh <profile> [wallpaper-path] [--shape-only] [--image-palette] [--dry-run]
  profile-apply.sh --list

Options:
  --list           List available profiles
  --shape-only     Apply shape.json to all targets without re-rendering wallust palette
  --image-palette  Derive palette from the wallpaper image even if profile.conf pins a theme
  --dry-run        Print generated outputs without modifying files or reloading apps
  -h, --help    Show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --list)
            for dir in "$PROFILES"/*/; do
                [[ -d "$dir" ]] || continue
                pname="$(basename "$dir")"
                if [[ -f "${dir}shape.json" ]] && command -v jq >/dev/null 2>&1; then
                    title="$(jq -r '.title // .name' "${dir}shape.json")"
                else
                    title="(legacy profile)"
                fi
                printf "%-12s %s\n" "$pname" "$title"
            done
            exit 0
            ;;
        --shape-only)
            SHAPE_ONLY=1
            shift
            ;;
        --image-palette)
            IMAGE_PALETTE=1
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ -z "$NAME" ]]; then
                NAME="$1"
            elif [[ -z "$WP_ARG" ]]; then
                WP_ARG="$1"
            else
                echo "Unexpected argument: $1" >&2
                usage >&2
                exit 2
            fi
            shift
            ;;
    esac
done

NAME="${NAME:-strata}"
PDIR="${PROFILES}/${NAME}"

if [[ ! -d "$PDIR" ]]; then
    echo "unknown profile '${NAME}' (no ${PDIR})" >&2
    exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required" >&2
    exit 1
fi

SHAPE_FILE="${PDIR}/shape.json"
if [[ ! -f "$SHAPE_FILE" ]]; then
    SHAPE_FILE="${PROFILES}/strata/shape.json"
fi
jq empty "$SHAPE_FILE"

PALETTE="image"
WALLPAPER=""
# shellcheck disable=SC1091
[[ -f "$PDIR/profile.conf" ]] && source "$PDIR/profile.conf"
[[ "$IMAGE_PALETTE" -eq 1 ]] && PALETTE="image"
IMG="${WP_ARG:-${WALLPAPER:-}}"
if [[ -z "$IMG" && -f "$CACHE/current-wallpaper" ]]; then
    IMG="$(cat "$CACHE/current-wallpaper" 2>/dev/null || true)"
fi

echo "→ Profile: ${NAME}  (palette: ${PALETTE}, shape: $(basename "$(dirname "$SHAPE_FILE")"))"

atomic_write() {
    local target="$1"
    local content="$2"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf -- '--- [dry-run] %s ---\n%s\n' "$target" "$content"
        return 0
    fi
    mkdir -p "$(dirname "$target")"
    local tmp
    tmp="$(mktemp "${target}.XXXXXX")"
    printf '%s\n' "$content" > "$tmp"
    mv -f "$tmp" "$target"
}

atomic_copy() {
    local src="$1"
    local target="$2"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf -- '--- [dry-run] copy %s -> %s ---\n' "$src" "$target"
        return 0
    fi
    mkdir -p "$(dirname "$target")"
    local tmp
    tmp="$(mktemp "${target}.XXXXXX")"
    cp "$src" "$tmp"
    mv -f "$tmp" "$target"
}

# Write to ~/.config/<app>/<file> when present and also to repo <app>/<file> if not symlinked to the same inode.
sync_target_file() {
    local app="$1"
    local rel="$2"
    local content="$3"
    local cfg_dir="${CONFIG_HOME}/${app}"
    local repo_dir="${REPO_ROOT}/${app}"
    local wrote=0

    if [[ -d "$cfg_dir" || -L "$cfg_dir" ]]; then
        atomic_write "${cfg_dir}/${rel}" "$content"
        wrote=1
    fi
    if [[ -d "$repo_dir" ]]; then
        if [[ "$wrote" -eq 0 ]] || [[ ! "${cfg_dir}/${rel}" -ef "${repo_dir}/${rel}" ]]; then
            atomic_write "${repo_dir}/${rel}" "$content"
        fi
    fi
}

val() {
    jq -r "$1" "$SHAPE_FILE"
}

# ── 1. Quickshell live shape JSON ─────────────────────────────────────────────
atomic_copy "$SHAPE_FILE" "${CACHE}/quickshell-shape.json"
atomic_write "${CACHE}/current-shape" "$NAME"
echo "  ✓ quickshell ← ${CACHE}/quickshell-shape.json"

# ── 2. Hyprland (.lua) via hypr/shape.lua ─────────────────────────────────────
# Clear any legacy inline markers in templates/hyprland.lua and live hyprland.lua
if [[ "$DRY_RUN" -eq 0 ]]; then
    for f in "${TEMPLATES}/hyprland.lua" "${CONFIG_HOME}/hypr/hyprland.lua" "${REPO_ROOT}/hypr/hyprland.lua"; do
        [[ -f "$f" ]] && sed -i '/--PROFILE-HYPR-BEGIN/,/--PROFILE-HYPR-END/d' "$f"
    done
fi

HYPR_LUA="$(python3 - "$SHAPE_FILE" "$NAME" "${PDIR}/hypr.lua" <<'PY'
import json, sys
from pathlib import Path

shape = json.loads(Path(sys.argv[1]).read_text())
name = sys.argv[2]
extra_path = Path(sys.argv[3])
h = shape.get("hypr", {})
blur = h.get("blur", {})

lines = [
    f"-- Generated by wallust/profile-apply.sh ({name}) from shape.json — do not edit by hand.",
    "hl.config({",
    "  general = {",
    f"    gaps_in     = {h.get('gapsIn', 5)},",
    f"    gaps_out    = {h.get('gapsOut', 5)},",
    f"    border_size = {h.get('borderSize', 1)},",
    "  },",
    "  decoration = {",
    f"    rounding       = {h.get('rounding', 12)},",
    f"    rounding_power = {h.get('roundingPower', 2)},",
    f"    dim_inactive   = {'true' if h.get('dimInactive', True) else 'false'},",
    f"    dim_strength   = {h.get('dimStrength', 0.08)},",
]
if blur:
    lines += [
        "    blur = {",
        f"      enabled  = {'true' if blur.get('enabled', True) else 'false'},",
        f"      size     = {blur.get('size', 8)},",
        f"      passes   = {blur.get('passes', 1)},",
        f"      vibrancy = {blur.get('vibrancy', 0.1696)},",
        "    },",
    ]
lines += [
    "  },",
    "})",
]
if extra_path.is_file():
    lines.append("")
    lines.append(f"-- Extra profile overrides from profiles/{name}/hypr.lua")
    lines.append(extra_path.read_text().rstrip())
print("\n".join(lines))
PY
)"
sync_target_file "hypr" "shape.lua" "$HYPR_LUA"
echo "  ✓ hypr/shape.lua ← shape.json"

# ── 3. Kitty (globinclude shape.conf) ─────────────────────────────────────────
KITTY_FONT="$(val '.kitty.fontSize')"
KITTY_PX="$(val '.kitty.padX')"
KITTY_PY="$(val '.kitty.padY')"
KITTY_MX="$(val '.kitty.marginX')"
KITTY_MY="$(val '.kitty.marginY')"
KITTY_CELL="$(val '.kitty.cellHeightPct')"

KITTY_CONF="# Generated by wallust/profile-apply.sh (${NAME})
font_size ${KITTY_FONT}
window_padding_width ${KITTY_PY} ${KITTY_PX}
window_margin_width ${KITTY_MY} ${KITTY_MX}"
if [[ "$KITTY_CELL" != "null" && "$KITTY_CELL" -gt 0 ]]; then
    KITTY_LINE_PCT=$((100 + KITTY_CELL))
    KITTY_CONF+="
modify_font cell_height ${KITTY_LINE_PCT}%"
else
    KITTY_CONF+="
modify_font cell_height 0"
fi
sync_target_file "kitty" "shape.conf" "$KITTY_CONF"
echo "  ✓ kitty/shape.conf ← shape.json"

# ── 4. Ghostty (config-file = ?shape.conf) ────────────────────────────────────
GHOSTTY_FONT="$(val '.ghostty.fontSize')"
GHOSTTY_PX="$(val '.ghostty.padX')"
GHOSTTY_PY="$(val '.ghostty.padY')"
GHOSTTY_CELL="$(val '.ghostty.cellHeightPct')"

GHOSTTY_CONF="# Generated by wallust/profile-apply.sh (${NAME})
font-size = ${GHOSTTY_FONT}
window-padding-x = ${GHOSTTY_PX}
window-padding-y = ${GHOSTTY_PY}
window-padding-balance = true"
if [[ "$GHOSTTY_CELL" != "null" && "$GHOSTTY_CELL" -gt 0 ]]; then
    GHOSTTY_CONF+="
adjust-cell-height = ${GHOSTTY_CELL}%"
else
    GHOSTTY_CONF+="
adjust-cell-height = 0%"
fi
sync_target_file "ghostty" "shape.conf" "$GHOSTTY_CONF"
echo "  ✓ ghostty/shape.conf ← shape.json"

# ── 5. Waybar CSS shape overlay ───────────────────────────────────────────────
WAYBAR_BLOCK="$(python3 - "$SHAPE_FILE" "$NAME" <<'PY'
import json, sys
from pathlib import Path

shape = json.loads(Path(sys.argv[1]).read_text())
name = sys.argv[2]
w = shape.get("waybar", {})
print("\n".join([
    "/*PROFILE-SHAPE-BEGIN*/",
    f"/* generated by profile-apply.sh ({name}) from shape.json */",
    "* {",
    f"  font-size: {w.get('fontSize', 13)}px;",
    "}",
    "window#waybar {",
    f"  border-radius: {w.get('windowRadius', 12)}px;",
    "}",
    "tooltip {",
    f"  border-radius: {w.get('tooltipRadius', 8)}px;",
    "}",
    "#workspaces {",
    f"  margin: {w.get('marginY', 4)}px;",
    f"  border-radius: {w.get('workspacesRadius', 16)}px;",
    "}",
    "#workspaces button {",
    f"  border-radius: {w.get('buttonRadius', 12)}px;",
    f"  margin: 0 {w.get('marginX', 2)}px;",
    "}",
    "#battery, #pulseaudio, #network, #clock, #user, #cpu, #power-profiles-daemon, #backlight {",
    f"  padding: 0 {w.get('modulePadX', 12)}px;",
    f"  margin: {w.get('marginY', 4)}px {w.get('marginX', 2)}px;",
    f"  border-radius: {w.get('moduleRadius', 10)}px;",
    "}",
    "#window {",
    f"  padding: 0 {w.get('windowPadX', 14)}px;",
    f"  margin: {w.get('marginY', 4)}px {shape.get('gap', {}).get('sm', 8)}px;",
    f"  border-radius: {w.get('moduleRadius', 10)}px;",
    f"  font-size: {w.get('windowFontSize', 12)}px;",
    "}",
    "/*PROFILE-SHAPE-END*/",
]))
PY
)"

if [[ "$DRY_RUN" -eq 1 ]]; then
    printf -- '--- [dry-run] waybar shape block ---\n%s\n' "$WAYBAR_BLOCK"
else
    for tmpl in "${TEMPLATES}"/*; do
        [[ -f "$tmpl" ]] || continue
        sed -i '/\/\*PROFILE-OVERLAY-BEGIN\*\//,/\/\*PROFILE-OVERLAY-END\*\//d' "$tmpl"
        sed -i '/\/\*PROFILE-SHAPE-BEGIN\*\//,/\/\*PROFILE-SHAPE-END\*\//d' "$tmpl"
    done

    WAYBAR_TPL="${TEMPLATES}/waybar.css"
    if [[ -f "$WAYBAR_TPL" ]]; then
        printf '%s\n' "$WAYBAR_BLOCK" >> "$WAYBAR_TPL"
    fi

    if [[ -d "$PDIR/overrides" ]]; then
        for frag in "$PDIR"/overrides/*; do
            [[ -f "$frag" ]] || continue
            tmpl="${TEMPLATES}/$(basename "$frag")"
            [[ -f "$tmpl" ]] || continue
            {
                echo "/*PROFILE-OVERLAY-BEGIN*/"
                cat "$frag"
                echo "/*PROFILE-OVERLAY-END*/"
            } >> "$tmpl"
            echo "  ✓ overlay $(basename "$frag")"
        done
    fi

    if [[ "$SHAPE_ONLY" -eq 1 ]]; then
        for wf in "${CONFIG_HOME}/waybar/style.css" "${REPO_ROOT}/waybar/style.css"; do
            [[ -f "$wf" ]] || continue
            sed -i '/\/\*PROFILE-SHAPE-BEGIN\*\//,/\/\*PROFILE-SHAPE-END\*\//d' "$wf"
            printf '%s\n' "$WAYBAR_BLOCK" >> "$wf"
        done
    fi
fi
echo "  ✓ waybar/style.css ← shape.json"

# ── 6. Hyprlock geometry (template + live) ────────────────────────────────────
update_hyprlock_file() {
    local target="$1"
    python3 - "$SHAPE_FILE" "$target" <<'PY'
import json, re, sys
from pathlib import Path

shape = json.loads(Path(sys.argv[1]).read_text())
hl = shape.get("hyprlock", {})
path = Path(sys.argv[2])
if not path.is_file():
    sys.exit(0)

text = path.read_text()

def replace_in_section(src: str, header_re: str, replacements: dict[str, str]) -> str:
    m = re.search(header_re, src, re.MULTILINE)
    if not m:
        return src
    brace_start = src.find("{", m.end())
    if brace_start == -1:
        return src
    depth = 0
    end = brace_start
    for i in range(brace_start, len(src)):
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
            if depth == 0:
                end = i
                break
    block = src[brace_start:end + 1]
    for key, val in replacements.items():
        pat = re.compile(rf"^(\s*{re.escape(key)}\s*=\s*)([^\n#]*)", re.MULTILINE)
        if pat.search(block):
            block = pat.sub(rf"\g<1>{val}", block, count=1)
    return src[:brace_start] + block + src[end + 1:]

text = replace_in_section(text, r"^image\s*", {
    "size": str(hl.get("imageSize", 250)),
    "border_size": str(hl.get("borderSize", 3)),
})
text = replace_in_section(text, r"^# TIME\n# =+\nlabel\s*", {
    "font_size": str(hl.get("clockSize", 86)),
})
text = replace_in_section(text, r"^# DATE\n# =+\nlabel\s*", {
    "font_size": str(hl.get("dateSize", 20)),
})
text = replace_in_section(text, r"^input-field\s*", {
    "size": f"{hl.get('inputWidth', 280)}, {hl.get('inputHeight', 48)}",
    "outline_thickness": str(hl.get("outlineThickness", 2)),
    "rounding": str(hl.get("rounding", -1)),
})
path.write_text(text)
PY
}

if [[ "$DRY_RUN" -eq 0 ]]; then
    update_hyprlock_file "${TEMPLATES}/hyprlock.conf"
    if [[ "$SHAPE_ONLY" -eq 1 ]]; then
        update_hyprlock_file "${CONFIG_HOME}/hypr/hyprlock.conf"
        update_hyprlock_file "${REPO_ROOT}/hypr/hyprlock.conf"
    fi
fi
echo "  ✓ hyprlock.conf ← shape.json"

# ── 7. Palette render + app reloads ───────────────────────────────────────────
if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "✓ [dry-run] profile '${NAME}' validated"
    exit 0
fi

if [[ "$SHAPE_ONLY" -eq 0 ]]; then
    case "$PALETTE" in
        image)
            if [[ -n "$IMG" && -f "$IMG" ]]; then
                "${WALLUST_DIR}/theme-from-image.sh" "$IMG" "${WALLUST_DIR}/themes/wallpaper.json"
                "${WALLUST_DIR}/apply.sh" wallpaper
            else
                FALLBACK_THEME="$(cat "$CACHE/current-theme" 2>/dev/null || echo "golden-hour")"
                echo "  ! no wallpaper image found — using active theme '${FALLBACK_THEME}'"
                "${WALLUST_DIR}/apply.sh" "$FALLBACK_THEME"
            fi
            ;;
        *)
            "${WALLUST_DIR}/apply.sh" "$PALETTE"
            ;;
    esac
else
    if pgrep -x Hyprland >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1 && echo "  ✓ hyprland reloaded" || true
    fi
    if pgrep -x waybar >/dev/null 2>&1; then
        pkill waybar && sleep 0.3 && waybar &
        echo "  ✓ waybar restarted"
    fi
fi

# Live-signal Kitty & Ghostty (padding/cell updates immediately; font size applies to new terminal windows)
pkill -USR1 -x kitty >/dev/null 2>&1 && echo "  ✓ kitty signaled (SIGUSR1)" || true
pkill -USR2 -x ghostty >/dev/null 2>&1 && echo "  ✓ ghostty signaled (SIGUSR2)" || true

# ── 8. Record state ───────────────────────────────────────────────────────────
mkdir -p "$CACHE"
echo "$NAME" > "${CACHE}/current-profile"
[[ -n "$IMG" ]] && echo "$IMG" > "${CACHE}/current-wallpaper"
echo "✓ profile '${NAME}' applied"
